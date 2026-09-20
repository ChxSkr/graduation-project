package com.campus.life.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import lombok.EqualsAndHashCode;

/**
 * 学生活动报名实体（student_activity_registration 表）
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("student_activity_registration")
public class StudentActivityRegistration extends ActivityRegistration {
}
