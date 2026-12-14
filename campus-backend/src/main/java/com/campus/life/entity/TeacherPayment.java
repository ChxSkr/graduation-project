package com.campus.life.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import lombok.EqualsAndHashCode;

/**
 * 教师缴费记录实体（teacher_payment 表）
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("teacher_payment")
public class TeacherPayment extends Payment {
}
