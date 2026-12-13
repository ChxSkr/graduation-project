package com.campus.life.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import lombok.EqualsAndHashCode;

/**
 * AI 助手会话实体
 * 学生 / 教师各自拥有独立会话（按 user_type + user_id 隔离）
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("chat_conversation")
public class ChatConversation extends BaseEntity {

    /** 用户类型：STUDENT/TEACHER */
    private String userType;

    /** 用户ID（student.id / teacher.id） */
    private Long userId;

    /** 会话标题 */
    private String title;

    /** 是否置顶 0-否 1-是 */
    private Integer pinned;
}
