package com.campus.life.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import lombok.Data;

/**
 * AI 助手发消息请求
 */
@Data
public class AiChatRequest {

    /** 会话ID：为空表示新建会话 */
    private Long conversationId;

    /** 用户消息 */
    @NotBlank(message = "消息内容不能为空")
    @Size(max = 1000, message = "消息内容不能超过 1000 字")
    private String message;
}
