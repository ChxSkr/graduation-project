package com.campus.life.dto;

import lombok.Data;

import java.time.LocalDateTime;

/**
 * AI 会话响应 VO
 */
@Data
public class AiConversationVO {

    private Long id;

    /** 会话标题（默认取首条用户消息截断） */
    private String title;

    /** 是否置顶 */
    private Boolean pinned;

    private LocalDateTime createTime;

    private LocalDateTime updateTime;
}
