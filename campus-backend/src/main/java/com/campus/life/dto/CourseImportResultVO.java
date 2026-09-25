package com.campus.life.dto;

import lombok.Data;

import java.util.ArrayList;
import java.util.List;

/**
 * 课表导入结果
 */
@Data
public class CourseImportResultVO {

    /** 命中的学生数 */
    private int studentCount;

    /** 命中的教师数 */
    private int teacherCount;

    /** 请求中的课程条数 */
    private int courseCount;

    /** 写入的学生课表记录数 */
    private int studentCourseCount;

    /** 写入的教师课表记录数 */
    private int teacherCourseCount;

    /** 汇总说明（教师缺失、重名等） */
    private List<String> messages = new ArrayList<>();
}
