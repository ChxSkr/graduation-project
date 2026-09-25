package com.campus.life.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import lombok.EqualsAndHashCode;

/**
 * 学生实体（student 表）
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("student")
public class Student extends IdentityBase {

    /** 学号 */
    private String studentId;

    /** 学院 */
    private String college;

    /** 专业 */
    private String major;

    /** 年级 */
    private String grade;

    /** 所属班级ID（class_info.id，为空表示尚未分班） */
    private Long classId;
}
