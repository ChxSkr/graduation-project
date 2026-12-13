package com.campus.life.dto;

import lombok.Data;

import java.time.LocalDateTime;
import java.util.List;

/**
 * AI 消息响应 VO
 */
@Data
public class AiMessageVO {

    private Long id;

    private Long conversationId;

    /** 角色：user / assistant */
    private String role;

    /** 消息文本内容 */
    private String content;

    /** 本条 assistant 回复实际调用的工具名（前端展示「已查询课表」等标签，user 消息为空） */
    private List<String> toolNames;

    private LocalDateTime createTime;
}
