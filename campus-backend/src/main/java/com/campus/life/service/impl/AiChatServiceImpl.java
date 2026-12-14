package com.campus.life.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.campus.life.ai.AiToolRegistry;
import com.campus.life.ai.GlmClient;
import com.campus.life.ai.GlmProperties;
import com.campus.life.common.BusinessException;
import com.campus.life.common.ResultCode;
import com.campus.life.common.UserType;
import com.campus.life.dto.AiChatRequest;
import com.campus.life.dto.AiChatResponse;
import com.campus.life.dto.AiConversationVO;
import com.campus.life.dto.AiMessageVO;
import com.campus.life.entity.ChatConversation;
import com.campus.life.entity.ChatMessage;
import com.campus.life.mapper.ChatConversationMapper;
import com.campus.life.mapper.ChatMessageMapper;
import com.campus.life.service.AiChatService;
import com.campus.life.utils.UserContext;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.node.ArrayNode;
import com.fasterxml.jackson.databind.node.ObjectNode;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Set;

/**
 * AI 校园助手服务实现
 * <p>
 * 核心流程（chat 方法）：
 * 1. 组装 system 提示词 + 近 N 条历史消息 + 本轮用户消息；
 * 2. 调用 GLM；若模型返回 tool_calls，则执行本地只读工具并把结果以 role=tool 回传，再次调用 GLM；
 * 3. 循环直至模型产出最终文本或达到最大轮数；
 * 4. 用户消息与最终回复落库，供多轮上下文与前端历史展示使用。
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class AiChatServiceImpl implements AiChatService {

    private static final String SYSTEM_PROMPT = """
            你是「校园智慧生活」App 的 AI 校园助手，服务对象是高校学生和教师。

            你可以调用平台提供的查询工具获取用户的真实校园数据（课表、校园卡、失物招领、活动、图书、座位、站内消息）。
            回答要求：
            1. 涉及个人课表、余额、消息数量等数据时，必须调用工具查询，禁止编造数据；
            2. 用简体中文回答，语气友好简洁，数据用列表清晰呈现；
            3. 给出回答后主动附上 1-2 条实用的行动建议（例如：余额不足时建议尽快充值、有空座位时建议尽早预约），
               行动建议只引导用户去 App 对应功能页操作，不要声称自己能替用户执行充值、报名、预约等写操作；
            4. 工具查询结果为空时如实告知，不要猜测；
            5. 与校园生活无关的问题，简单说明你只能协助校园相关事务；
            6. 系统时间以服务器返回的查询结果中的日期为准。
            """;

    private final GlmClient glmClient;
    private final GlmProperties glmProperties;
    private final AiToolRegistry toolRegistry;
    private final ChatConversationMapper conversationMapper;
    private final ChatMessageMapper messageMapper;
    private final ObjectMapper objectMapper = new ObjectMapper();

    @Override
    @Transactional
    public AiChatResponse chat(AiChatRequest request) {
        Long userId = requireChatUser();
        String userType = UserContext.getUserType();

        // 1. 获取或创建会话
        ChatConversation conversation = resolveConversation(request.getConversationId(), userId);
        boolean firstMessage = countMessages(conversation.getId()) == 0;

        // 2. 组装消息序列：system + 历史（截取最近 N 条）+ 本轮用户消息
        ArrayNode messages = objectMapper.createArrayNode();
        messages.add(textMessage("system", SYSTEM_PROMPT));
        for (ChatMessage history : loadRecentHistory(conversation.getId())) {
            messages.add(textMessage(history.getRole(), history.getContent()));
        }
        messages.add(textMessage("user", request.getMessage()));

        // 3. 工具调用循环
        ArrayNode tools = toolRegistry.buildToolDefinitions();
        Set<String> usedTools = new LinkedHashSet<>();
        String reply = null;
        for (int round = 0; round < glmProperties.getMaxToolRounds(); round++) {
            JsonNode message = glmClient.chatCompletion(messages, tools);
            JsonNode toolCalls = message.path("tool_calls");
            if (toolCalls.isArray() && !toolCalls.isEmpty()) {
                // 记录模型发起的 assistant 消息（含 tool_calls），并逐个执行工具
                messages.add(message);
                for (JsonNode toolCall : toolCalls) {
                    String toolName = GlmClient.getToolCallName(toolCall);
                    String toolArgs = GlmClient.getToolCallArguments(toolCall);
                    usedTools.add(toolName);
                    String result = executeToolSafely(toolName, toolArgs);
                    ObjectNode toolMessage = messages.addObject();
                    toolMessage.put("role", "tool");
                    toolMessage.put("tool_call_id", GlmClient.getToolCallId(toolCall));
                    toolMessage.put("content", result);
                }
                continue;
            }
            // 无 tool_calls：拿到最终文本回复
            reply = GlmClient.getContent(message);
            break;
        }
        if (reply == null || reply.isBlank()) {
            // 达到最大轮数仍未产出文本，兜底提示
            reply = "抱歉，这个问题我暂时没能整理出完整回答，请换个说法再试一次。";
        }

        // 4. 消息落库 + 会话标题维护
        saveMessage(conversation.getId(), "user", request.getMessage(), null);
        saveMessage(conversation.getId(), "assistant", reply, String.join(",", usedTools));
        if (firstMessage) {
            conversation.setTitle(buildTitle(request.getMessage()));
            conversationMapper.updateById(conversation);
        }

        AiChatResponse response = new AiChatResponse();
        response.setConversationId(conversation.getId());
        response.setReply(reply);
        response.setToolNames(new ArrayList<>(usedTools));
        return response;
    }

    @Override
    public List<AiConversationVO> listConversations() {
        Long userId = requireChatUser();
        List<ChatConversation> list = conversationMapper.selectList(new LambdaQueryWrapper<ChatConversation>()
                .eq(ChatConversation::getUserId, userId)
                .orderByDesc(ChatConversation::getPinned, ChatConversation::getUpdateTime));
        List<AiConversationVO> result = new ArrayList<>(list.size());
        for (ChatConversation c : list) {
            AiConversationVO vo = new AiConversationVO();
            vo.setId(c.getId());
            vo.setTitle(c.getTitle());
            vo.setPinned(c.getPinned() != null && c.getPinned() == 1);
            vo.setCreateTime(c.getCreateTime());
            vo.setUpdateTime(c.getUpdateTime());
            result.add(vo);
        }
        return result;
    }

    @Override
    public void pinConversation(Long conversationId, boolean pinned) {
        ChatConversation conversation = requireOwnedConversation(conversationId);
        conversation.setPinned(pinned ? 1 : 0);
        conversationMapper.updateById(conversation);
    }

    @Override
    public List<AiMessageVO> listMessages(Long conversationId) {
        ChatConversation conversation = requireOwnedConversation(conversationId);
        List<ChatMessage> list = messageMapper.selectList(new LambdaQueryWrapper<ChatMessage>()
                .eq(ChatMessage::getConversationId, conversation.getId())
                .orderByAsc(ChatMessage::getId));
        List<AiMessageVO> result = new ArrayList<>(list.size());
        for (ChatMessage m : list) {
            result.add(toMessageVO(m));
        }
        return result;
    }

    @Override
    @Transactional
    public void deleteConversation(Long conversationId) {
        ChatConversation conversation = requireOwnedConversation(conversationId);
        // @TableLogic 使 delete 以 UPDATE deleted=1 实现，会话与消息级联逻辑删除
        conversationMapper.deleteById(conversation.getId());
        messageMapper.delete(new LambdaQueryWrapper<ChatMessage>()
                .eq(ChatMessage::getConversationId, conversation.getId()));
    }

    // ==================== 私有方法 ====================

    /**
     * AI 助手仅面向学生 / 教师开放（管理员走管理后台，无 App 会话场景；
     * 且工具查询按身份双表派发，ADMIN 落入 student 分支存在数据错位风险）
     */
    private Long requireChatUser() {
        UserType userType = UserContext.getUserTypeEnum();
        if (userType != UserType.STUDENT && userType != UserType.TEACHER) {
            throw new BusinessException(ResultCode.FORBIDDEN, "AI 助手仅面向学生与教师开放");
        }
        return UserContext.getUserId();
    }

    private ChatConversation resolveConversation(Long conversationId, Long userId) {
        if (conversationId == null) {
            ChatConversation conversation = new ChatConversation();
            conversation.setUserType(UserContext.getUserType());
            conversation.setUserId(userId);
            conversation.setTitle("新对话");
            conversationMapper.insert(conversation);
            return conversation;
        }
        return requireOwnedConversation(conversationId);
    }

    /**
     * 校验会话存在且属于当前用户（ userType + userId 双重校验，防止越权访问他人会话）
     */
    private ChatConversation requireOwnedConversation(Long conversationId) {
        Long userId = requireChatUser();
        ChatConversation conversation = conversationMapper.selectById(conversationId);
        if (conversation == null
                || !conversation.getUserId().equals(userId)
                || !UserContext.getUserType().equals(conversation.getUserType())) {
            throw new BusinessException(ResultCode.AI_CONVERSATION_NOT_EXIST);
        }
        return conversation;
    }

    private List<ChatMessage> loadRecentHistory(Long conversationId) {
        List<ChatMessage> all = messageMapper.selectList(new LambdaQueryWrapper<ChatMessage>()
                .eq(ChatMessage::getConversationId, conversationId)
                .orderByAsc(ChatMessage::getId));
        int max = glmProperties.getMaxHistoryMessages();
        if (all.size() <= max) {
            return all;
        }
        return all.subList(all.size() - max, all.size());
    }

    private long countMessages(Long conversationId) {
        return messageMapper.selectCount(new LambdaQueryWrapper<ChatMessage>()
                .eq(ChatMessage::getConversationId, conversationId));
    }

    private void saveMessage(Long conversationId, String role, String content, String toolNames) {
        ChatMessage message = new ChatMessage();
        message.setConversationId(conversationId);
        message.setRole(role);
        message.setContent(content);
        message.setToolNames(toolNames);
        messageMapper.insert(message);
    }

    /**
     * 会话标题：取首条用户消息，超长截断
     */
    private String buildTitle(String firstMessage) {
        String title = firstMessage.replaceAll("\\s+", " ").trim();
        return title.length() <= 20 ? title : title.substring(0, 20) + "…";
    }

    /**
     * 工具执行的兜底包装：任何工具异常都转为错误 JSON 回传模型，
     * 由模型向用户解释，而不是把异常直接抛给前端
     */
    private String executeToolSafely(String toolName, String argsJson) {
        try {
            JsonNode args = objectMapper.readTree(argsJson == null || argsJson.isBlank() ? "{}" : argsJson);
            return toolRegistry.invoke(toolName, args);
        } catch (BusinessException e) {
            log.warn("AI tool '{}' business error: {}", toolName, e.getMessage());
            return "{\"error\":\"" + e.getMessage() + "\"}";
        } catch (Exception e) {
            log.error("AI tool '{}' execution failed", toolName, e);
            return "{\"error\":\"工具执行失败，请告知用户稍后重试\"}";
        }
    }

    private AiMessageVO toMessageVO(ChatMessage m) {
        AiMessageVO vo = new AiMessageVO();
        vo.setId(m.getId());
        vo.setConversationId(m.getConversationId());
        vo.setRole(m.getRole());
        vo.setContent(m.getContent());
        if (m.getToolNames() != null && !m.getToolNames().isBlank()) {
            vo.setToolNames(List.of(m.getToolNames().split(",")));
        }
        vo.setCreateTime(m.getCreateTime());
        return vo;
    }

    private ObjectNode textMessage(String role, String content) {
        ObjectNode node = objectMapper.createObjectNode();
        node.put("role", role);
        node.put("content", content);
        return node;
    }
}
