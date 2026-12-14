package com.campus.life.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import lombok.EqualsAndHashCode;

/**
 * 学生消息实体（student_message 表）
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("student_message")
public class StudentMessage extends Message {
}
