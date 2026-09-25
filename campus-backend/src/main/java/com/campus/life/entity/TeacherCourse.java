package com.campus.life.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import lombok.EqualsAndHashCode;

/**
 * 教师授课课表实体（teacher_course 表）
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("teacher_course")
public class TeacherCourse extends Course {

    /** 授课班级 */
    private String className;

    /** 授课班级ID（class_info.id；历史数据可能为空，此时以 className 文本匹配兜底） */
    private Long classId;
}
