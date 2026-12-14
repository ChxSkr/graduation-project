package com.campus.life.ai;

import cn.hutool.http.HttpRequest;
import cn.hutool.http.HttpResponse;
import com.campus.life.common.BusinessException;
import com.campus.life.common.ResultCode;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.node.ArrayNode;
import com.fasterxml.jackson.databind.node.ObjectNode;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Component;

import java.util.Iterator;

/**
 * 智谱 GLM 客户端（OpenAI 兼容协议 /chat/completions）
 * <p>
 * 职责单一：把「消息列表 + 工具定义」发给大模型，返回模型输出的一条消息
 * （可能含 content，也可能含 tool_calls）。工具调用的循环编排由 AiChatService 负责。
 */
@Slf4j
@Component
@RequiredArgsConstructor
public class GlmClient {

    private final GlmProperties properties;
    private final ObjectMapper objectMapper = new ObjectMapper();

    /**
     * 发起一次对话补全请求
     *
     * @param messages 对话消息数组（OpenAI 格式：system/user/assistant/tool）
     * @param tools    工具定义数组（JSON Schema），可为 null 表示不启用工具
     * @return 模型输出的 message 节点：{role, content?, tool_calls?}
     */
    public JsonNode chatCompletion(ArrayNode messages, ArrayNode tools) {
        if (properties.getApiKey() == null || properties.getApiKey().isBlank()) {
            throw new BusinessException(ResultCode.AI_NOT_CONFIGURED);
        }

        ObjectNode body = objectMapper.createObjectNode();
        body.put("model", properties.getModel());
        body.set("messages", messages);
        // 温度调低：校园数据问答需要准确性，不要发散
        body.put("temperature", 0.4);
        if (tools != null && !tools.isEmpty()) {
            body.set("tools", tools);
        }

        String url = properties.getBaseUrl() + "/chat/completions";
        try (HttpResponse response = HttpRequest.post(url)
                .header("Authorization", "Bearer " + properties.getApiKey())
                .header("Content-Type", "application/json")
                .body(body.toString())
                .timeout(properties.getTimeoutSeconds() * 1000)
                .execute()) {

            String responseBody = response.body();
            if (!response.isOk()) {
                log.error("GLM API 调用失败: httpStatus={}, body={}", response.getStatus(), responseBody);
                throw new BusinessException(ResultCode.AI_SERVICE_ERROR);
            }

            JsonNode root = objectMapper.readTree(responseBody);
            if (root.has("error")) {
                String msg = root.path("error").path("message").asText("未知错误");
                log.error("GLM API 返回错误: {}", msg);
                throw new BusinessException(ResultCode.AI_SERVICE_ERROR);
            }

            JsonNode choices = root.path("choices");
            if (!choices.isArray() || choices.isEmpty()) {
                log.error("GLM API 响应缺少 choices: {}", responseBody);
                throw new BusinessException(ResultCode.AI_SERVICE_ERROR);
            }
            return choices.get(0).path("message");
        } catch (BusinessException e) {
            throw e;
        } catch (Exception e) {
            log.error("GLM API 调用异常", e);
            throw new BusinessException(ResultCode.AI_SERVICE_ERROR);
        }
    }

    /**
     * 把 OpenAI 格式的消息节点转为「仅保留文本内容」的便捷读取
     */
    public static String getContent(JsonNode messageNode) {
        JsonNode content = messageNode.path("content");
        return content.isTextual() ? content.asText() : "";
    }

    /**
     * 读取模型输出的 tool_calls 数组，返回 [工具名, 参数JSON字符串] 对的迭代
     */
    public static Iterator<JsonNode> getToolCalls(JsonNode messageNode) {
        return messageNode.path("tool_calls").iterator();
    }

    public static String getToolCallId(JsonNode toolCallNode) {
        return toolCallNode.path("id").asText();
    }

    public static String getToolCallName(JsonNode toolCallNode) {
        return toolCallNode.path("function").path("name").asText();
    }

    public static String getToolCallArguments(JsonNode toolCallNode) {
        JsonNode args = toolCallNode.path("function").path("arguments");
        return args.isTextual() ? args.asText() : args.toString();
    }
}
