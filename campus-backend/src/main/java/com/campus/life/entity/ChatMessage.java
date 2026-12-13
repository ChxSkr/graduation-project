package com.campus.life.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import lombok.EqualsAndHashCode;

/**
 * AI 助手消息实体
 * 仅持久化用户消息与 AI 最终回复；工具调用中间过程不落库
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("chat_message")
public class ChatMessage extends BaseEntity {

    /** 所属会话ID（chat_conversation.id） */
    private Long conversationId;

    /** 角色：user / assistant */
    private String role;

    /** 消息文本内容 */
    private String content;

    /** 本轮回复实际调用的工具名，逗号分隔（user 消息为空） */
    private String toolNames;
}
