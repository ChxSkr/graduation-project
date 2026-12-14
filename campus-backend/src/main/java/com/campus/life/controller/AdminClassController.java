package com.campus.life.controller;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.campus.life.annotation.AdminOperation;
import com.campus.life.common.Result;
import com.campus.life.dto.ClassAssignRequest;
import com.campus.life.dto.ClassMemberVO;
import com.campus.life.dto.ClassSaveRequest;
import com.campus.life.dto.ClassVO;
import com.campus.life.service.AdminGuard;
import com.campus.life.service.ClassService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * 管理员班级 Controller
 * 路径前缀：/admin/class —— 需登录且为管理员角色（AdminGuard 校验）
 * 职责：班级的增删改查、班级学生名单、学生分班与移出。
 */
@RestController
@RequestMapping("/admin/class")
@RequiredArgsConstructor
public class AdminClassController {

    private final AdminGuard adminGuard;
    private final ClassService classService;

    /**
     * 分页查询班级
     * GET /api/admin/class?current=1&size=10&keyword=软件&grade=2021级&major=软件工程
     */
    @GetMapping
    public Result<IPage<ClassVO>> pageClasses(@RequestParam(defaultValue = "1") long current,
                                             @RequestParam(defaultValue = "10") long size,
                                             @RequestParam(required = false) String keyword,
                                             @RequestParam(required = false) String grade,
                                             @RequestParam(required = false) String major) {
        adminGuard.check();
        return Result.success(classService.pageClasses(current, size, keyword, grade, major));
    }

    /**
     * 全部班级（不分页，供下拉选择）
     * GET /api/admin/class/all
     */
    @GetMapping("/all")
    public Result<List<ClassVO>> listAllClasses() {
        adminGuard.check();
        return Result.success(classService.listAllClasses());
    }

    /**
     * 班级详情
     * GET /api/admin/class/{id}
     */
    @GetMapping("/{id}")
    public Result<ClassVO> getClassDetail(@PathVariable Long id) {
        adminGuard.check();
        return Result.success(classService.getClassDetail(id));
    }

    /**
     * 新增班级
     * POST /api/admin/class
     */
    @PostMapping
    @AdminOperation(module = "班级管理", desc = "新增班级")
    public Result<ClassVO> createClass(@Valid @RequestBody ClassSaveRequest request) {
        adminGuard.check();
        return Result.success(classService.createClass(request), "班级已创建");
    }

    /**
     * 编辑班级
     * PUT /api/admin/class/{id}
     */
    @PutMapping("/{id}")
    @AdminOperation(module = "班级管理", desc = "编辑班级")
    public Result<ClassVO> updateClass(@PathVariable Long id,
                                       @Valid @RequestBody ClassSaveRequest request) {
        adminGuard.check();
        return Result.success(classService.updateClass(id, request), "班级已更新");
    }

    /**
     * 删除班级（逻辑删除；班内仍有学生时拒绝）
     * DELETE /api/admin/class/{id}
     */
    @DeleteMapping("/{id}")
    @AdminOperation(module = "班级管理", desc = "删除班级")
    public Result<Void> deleteClass(@PathVariable Long id) {
        adminGuard.check();
        classService.deleteClass(id);
        return Result.success(null, "班级已删除");
    }

    /**
     * 班级学生名单（完整联系方式）
     * GET /api/admin/class/{id}/students
     */
    @GetMapping("/{id}/students")
    public Result<List<ClassMemberVO>> listClassStudents(@PathVariable Long id) {
        adminGuard.check();
        return Result.success(classService.listClassStudents(id));
    }

    /**
     * 可分班学生候选（同年级同专业，且未分班或已在本班）
     * GET /api/admin/class/{id}/candidates?keyword=张
     */
    @GetMapping("/{id}/candidates")
    public Result<List<ClassMemberVO>> listAssignCandidates(@PathVariable Long id,
                                                           @RequestParam(required = false) String keyword) {
        adminGuard.check();
        return Result.success(classService.listAssignCandidates(id, keyword));
    }

    /**
     * 批量将学生分入本班
     * POST /api/admin/class/{id}/students
     */
    @PostMapping("/{id}/students")
    @AdminOperation(module = "班级管理", desc = "学生分班")
    public Result<Integer> assignStudents(@PathVariable Long id,
                                          @Valid @RequestBody ClassAssignRequest request) {
        adminGuard.check();
        int updated = classService.assignStudents(id, request.getStudentIds());
        return Result.success(updated, "已分班 " + updated + " 名学生");
    }

    /**
     * 将学生移出本班
     * DELETE /api/admin/class/{id}/students/{studentId}
     */
    @DeleteMapping("/{id}/students/{studentId}")
    @AdminOperation(module = "班级管理", desc = "学生移出班级")
    public Result<Void> removeStudent(@PathVariable Long id, @PathVariable Long studentId) {
        adminGuard.check();
        classService.removeStudent(id, studentId);
        return Result.success(null, "学生已移出班级");
    }
}
