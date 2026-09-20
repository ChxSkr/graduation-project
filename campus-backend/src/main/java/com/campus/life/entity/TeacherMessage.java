package com.campus.life.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import lombok.EqualsAndHashCode;

/**
 * 教师消息实体（teacher_message 表）
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("teacher_message")
public class TeacherMessage extends Message {
}
