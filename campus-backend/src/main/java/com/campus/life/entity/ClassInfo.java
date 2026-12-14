package com.campus.life.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import lombok.EqualsAndHashCode;

/**
 * 班级实体（class_info 表）
 * 班级是独立实体：学生通过 student.class_id 归属班级，教师通过
 * teacher_course.class_id 关联所授班级。
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("class_info")
public class ClassInfo extends BaseEntity {

    /** 班级名称，如 2021级软件工程1班 */
    private String className;

    /** 年级，如 2021级 */
    private String grade;

    /** 专业 */
    private String major;

    /** 所属学院 */
    private String college;

    /** 辅导员姓名（兼容历史数据） */
    private String counselor;

    /** 辅导员教师ID（teacher.id） */
    private Long counselorId;

    /** 备注 */
    private String remark;
}
