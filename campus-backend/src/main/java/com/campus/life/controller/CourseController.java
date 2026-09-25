package com.campus.life.controller;

import com.campus.life.common.Result;
import com.campus.life.entity.Course;
import com.campus.life.service.CourseService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * 课程表 Controller
 * 路径前缀：/course
 * 说明：课表由管理员按班级统一导入（见 AdminCourseController），学生只读、教师如需调整
 * 上课时间/地点须提交调课申请（见 CourseChangeController）；因此本控制器仅提供查询接口。
 */
@RestController
@RequestMapping("/course")
@RequiredArgsConstructor
public class CourseController {

    private final CourseService courseService;

    /**
     * 获取当前用户所有课程
     * GET /api/course/list
     */
    @GetMapping("/list")
    public Result<List<Course>> list() {
        return Result.success(courseService.listCurrentUserCourses());
    }

    /**
     * 获取某周某天的课程
     * GET /api/course/listByDay?dayOfWeek=1&week=5
     */
    @GetMapping("/listByDay")
    public Result<List<Course>> listByDay(@RequestParam Integer dayOfWeek,
                                          @RequestParam(required = false, defaultValue = "1") Integer week) {
        return Result.success(courseService.listCoursesByDay(dayOfWeek, week));
    }

    /**
     * 获取某周所有课程
     * GET /api/course/listByWeek?week=5
     */
    @GetMapping("/listByWeek")
    public Result<List<Course>> listByWeek(@RequestParam(required = false, defaultValue = "1") Integer week) {
        return Result.success(courseService.listCoursesByWeek(week));
    }

    /**
     * 获取课程详情
     * GET /api/course/{id}
     */
    @GetMapping("/{id}")
    public Result<Course> detail(@PathVariable Long id) {
        return Result.success(courseService.getCourseDetail(id));
    }
}
