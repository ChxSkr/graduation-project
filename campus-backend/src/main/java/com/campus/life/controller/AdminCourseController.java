package com.campus.life.controller;

import com.campus.life.annotation.AdminOperation;
import com.campus.life.common.Result;
import com.campus.life.dto.CourseChangeReviewRequest;
import com.campus.life.dto.CourseChangeVO;
import com.campus.life.dto.CourseImportRequest;
import com.campus.life.dto.CourseImportResultVO;
import com.campus.life.entity.Course;
import com.campus.life.service.AdminCourseService;
import com.campus.life.service.CourseChangeService;
import com.campus.life.service.AdminGuard;
import com.campus.life.utils.UserContext;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * 管理员课表 Controller
 * 路径前缀：/admin/course —— 需登录且为管理员角色（AdminGuard 校验）
 * 职责：按班级导入课表、查看班级课表、审批教师的调课申请
 */
@RestController
@RequestMapping("/admin/course")
@RequiredArgsConstructor
public class AdminCourseController {

    private final AdminGuard adminGuard;
    private final AdminCourseService adminCourseService;
    private final CourseChangeService courseChangeService;

    /**
     * 按班级导入课表
     * POST /api/admin/course/import
     */
    @PostMapping("/import")
    @AdminOperation(module = "课表管理", desc = "按班级导入课表")
    public Result<CourseImportResultVO> importCourses(@Valid @RequestBody CourseImportRequest request) {
        adminGuard.check();
        return Result.success(adminCourseService.importCourses(request), "导入完成");
    }

    /**
     * 查看班级课表
     * GET /api/admin/course/list?grade=2021级&major=软件工程
     */
    @GetMapping("/list")
    public Result<List<Course>> listClassCourses(@RequestParam String grade,
                                                 @RequestParam String major) {
        adminGuard.check();
        return Result.success(adminCourseService.listClassCourses(grade, major));
    }

    /**
     * 调课申请列表
     * GET /api/admin/course/change/list?status=pending
     */
    @GetMapping("/change/list")
    public Result<List<CourseChangeVO>> listChanges(@RequestParam(required = false) String status) {
        adminGuard.check();
        return Result.success(courseChangeService.listAll(status));
    }

    /**
     * 审批调课申请
     * PUT /api/admin/course/change/{id}/review
     */
    @PutMapping("/change/{id}/review")
    @AdminOperation(module = "课表管理", desc = "审批调课申请")
    public Result<Void> reviewChange(@PathVariable Long id,
                                     @Valid @RequestBody CourseChangeReviewRequest request) {
        adminGuard.check();
        courseChangeService.review(UserContext.getUserId(), id, request.getApproved(), request.getRemark());
        return Result.success(null, "审批完成");
    }
}
