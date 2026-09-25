package com.campus.life.controller;

import com.campus.life.common.Result;
import com.campus.life.dto.ClassMemberVO;
import com.campus.life.dto.ClassVO;
import com.campus.life.service.ClassService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

/**
 * 班级 Controller（学生端 / 教师端）
 * 路径前缀：/class —— 需登录（JwtInterceptor 保证）
 *
 * 学生：GET /api/class/my（本班信息）、GET /api/class/my/students（同班同学，联系方式脱敏）
 * 教师：GET /api/class/teacher/mine（所授班级列表）
 * 班级名单：GET /api/class/{id}/students —— 学生限本班（脱敏）、教师限所授班级、管理员不受限
 *
 * 班级的增删改与分班由管理员在 /admin/class 下操作（见 AdminClassController）。
 */
@RestController
@RequestMapping("/class")
@RequiredArgsConstructor
public class ClassController {

    private final ClassService classService;

    /**
     * 学生查看所在班级信息（含班级人数）
     * GET /api/class/my
     */
    @GetMapping("/my")
    public Result<ClassVO> getMyClass() {
        return Result.success(classService.getMyClass());
    }

    /**
     * 学生查看同班同学
     * GET /api/class/my/students
     * 手机号、邮箱已脱敏；返回结果中 isSelf=true 的为本人
     */
    @GetMapping("/my/students")
    public Result<List<ClassMemberVO>> listMyClassmates() {
        return Result.success(classService.listMyClassmates());
    }

    /**
     * 教师查看自己所教的班级列表
     * GET /api/class/teacher/mine
     */
    @GetMapping("/teacher/mine")
    public Result<List<ClassVO>> listMyTeachingClasses() {
        return Result.success(classService.listMyTeachingClasses());
    }

    /**
     * 班级学生名单
     * GET /api/class/{id}/students
     */
    @GetMapping("/{id}/students")
    public Result<List<ClassMemberVO>> listClassStudents(@PathVariable Long id) {
        return Result.success(classService.listClassStudents(id));
    }
}
