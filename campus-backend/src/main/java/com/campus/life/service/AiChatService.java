package com.campus.life.service;

import com.campus.life.dto.AiChatRequest;
import com.campus.life.dto.AiChatResponse;
import com.campus.life.dto.AiConversationVO;
import com.campus.life.dto.AiMessageVO;

import java.util.List;

/**
 * AI 校园助手服务接口
 * 学生 / 教师在移动端通过自然语言查询个人课表、校园卡、失物招领等真实数据。
 * 内部基于智谱 GLM Function Calling 实现，工具调用循环对本层调用方透明。
 */
public interface AiChatService {

    /**
     * 发送一条消息并获取 AI 回复（含工具调用循环）
     * request.conversationId 为空时自动创建会话
     */
    AiChatResponse chat(AiChatRequest request);

    /**
     * 当前登录用户的会话列表（置顶在前，其余按更新时间倒序）
     */
    List<AiConversationVO> listConversations();

    /**
     * 置顶 / 取消置顶会话
     */
    void pinConversation(Long conversationId, boolean pinned);

    /**
     * 某会话的消息历史（按时间正序）
     */
    List<AiMessageVO> listMessages(Long conversationId);

    /**
     * 删除会话（逻辑删除，级联删除会话内消息）
     */
    void deleteConversation(Long conversationId);
}
