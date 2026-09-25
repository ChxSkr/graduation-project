package com.campus.life.service;

import com.campus.life.dto.CourseImportRequest;
import com.campus.life.dto.CourseImportResultVO;
import com.campus.life.entity.Course;

import java.util.List;

/**
 * 管理员课表服务：按班级批量导入课表、查看班级课表
 */
public interface AdminCourseService {

    /**
     * 按「年级 + 专业」导入课表，为该班级学生及授课教师生成课表
     */
    CourseImportResultVO importCourses(CourseImportRequest request);

    /**
     * 查看指定班级的课表（去重后按课程维度展示）
     */
    List<Course> listClassCourses(String grade, String major);
}
