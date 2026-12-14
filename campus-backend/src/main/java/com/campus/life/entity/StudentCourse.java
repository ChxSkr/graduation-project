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

    /** 对应授课课表ID（teacher_course.id），用于请假精确同步授课教师 */
    private Long courseRefId;

    /** 授课教师 */
    private String teacher;

    /** 学分 */
    private BigDecimal credit;
}
