package com.campus.life.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

/**
 * 消息响应VO
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class MessageVO {

    private Long id;

    private LocalDateTime createTime;

    private LocalDateTime updateTime;

    /** 发送者ID */
    private Long senderId;

    /** 接收者ID */
    private Long receiverId;

    /** 消息类型：system/notification/comment/message */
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

    /** 发送者姓名 */
    private String senderName;
}