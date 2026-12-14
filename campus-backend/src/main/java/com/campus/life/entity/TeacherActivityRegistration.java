package com.campus.life.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import lombok.EqualsAndHashCode;

/**
 * 教师活动报名实体（teacher_activity_registration 表）
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("teacher_activity_registration")
public class TeacherActivityRegistration extends ActivityRegistration {
}
