package com.campus.life.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import lombok.EqualsAndHashCode;

/**
 * 学生失物招领实体（student_lost_found 表）
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("student_lost_found")
public class StudentLostFound extends LostFound {
}
