package com.campus.life.dto;

import lombok.Data;

import java.util.List;

/**
 * AI 对话响应
 */
@Data
public class AiChatResponse {

    /** 会话ID（新建会话时回传，前端后续请求携带） */
    private Long conversationId;

    /** AI 最终回复文本 */
    private String reply;

    /** 本轮回复实际调用的工具名列表（可为前端展示「已查询课表」等标签） */
    private List<String> toolNames;
}
