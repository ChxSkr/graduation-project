package com.campus.life.service;

import com.campus.life.entity.Course;

import java.util.List;

/**
 * 课程服务接口
 * 学生课表与教师授课课表已拆为 student_course / teacher_course，内部按当前用户类型派发。
 * 课表由管理员统一导入（AdminCourseService），教师调整时间/地点走调课申请（CourseChangeService），
 * 因此本接口只提供查询能力。
 */
public interface CourseService {

    /**
     * 获取当前用户的所有课程
     */
    List<Course> listCurrentUserCourses();

    /**
     * 获取当前用户某周某天的课程
     */
    List<Course> listCoursesByDay(Integer dayOfWeek, Integer week);

    /**
     * 获取当前用户某周的所有课程
     */
    List<Course> listCoursesByWeek(Integer week);

    /**
     * 获取课程详情
     */
    Course getCourseDetail(Long id);
}
