package com.campus.life.entity;

import lombok.Data;
import lombok.EqualsAndHashCode;

/**
 * 课程实体基类
 * 学生课表（student_course）与教师授课课表（teacher_course）字段并不完全一致：
 * 学生课表多 teacher / credit，教师课表多 class_name。故仅抽取公共字段，
 * 具体课程由 StudentCourse / TeacherCourse 两个独立实体承载。
 */
@Data
@EqualsAndHashCode(callSuper = true)
public abstract class Course extends BaseEntity {

    /** 用户ID（学生课表为学生ID，教师课表为教师ID） */
    private Long userId;

    /** 课程名称 */
    private String name;

    /** 教室 */
    private String classroom;

    /** 星期几：1-7 */
    private Integer dayOfWeek;

    /** 开始节次：1-12 */
    private Integer startSection;

    /** 结束节次：1-12 */
    private Integer endSection;

    /** 起始周 */
    private Integer weekStart;

    /** 结束周 */
    private Integer weekEnd;

    /** 课程卡片颜色 */
    private String color;

    /** 备注 */
    private String remark;
}
