package com.campus.life.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import lombok.EqualsAndHashCode;

/**
 * 学生缴费记录实体（student_payment 表）
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("student_payment")
public class StudentPayment extends Payment {
}
