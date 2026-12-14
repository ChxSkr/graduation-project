package com.campus.life.entity;

import lombok.Data;
import lombok.EqualsAndHashCode;

/**
 * 消息实体基类
 * student / teacher 两套消息表字段一致，由子类指定具体表名
 */
@Data
@EqualsAndHashCode(callSuper = true)
public abstract class Message extends BaseEntity {

    /** 发送者ID */
    private Long senderId;

    /** 发送者类型：SYSTEM/STUDENT/TEACHER */
    private String senderType;

    /** 接收者ID */
    private Long receiverId;

    /** 消息类型：system-系统/notification-通知/comment-评论/message-私信 */
    private String type;

    /** 消息标题 */
    private String title;

    /** 消息内容 */
    private String content;

    /** 是否已读 */
    private Boolean isRead;

    /** 关联业务ID */
    private Long relatedId;

    /** 关联业务类型 */
    private String relatedType;
}
