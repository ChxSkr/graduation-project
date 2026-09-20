package com.campus.life.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.math.BigDecimal;

/**
 * 学生课表实体（student_course 表）
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("student_course")
public class StudentCourse extends Course {

    /** 授课教师 */
    private String teacher;

    /** 学分 */
    private BigDecimal credit;
}
