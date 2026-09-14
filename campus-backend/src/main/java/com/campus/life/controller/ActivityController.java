package com.campus.life.controller;

import com.campus.life.common.Result;
import com.campus.life.dto.ActivityCreateRequest;
import com.campus.life.dto.ActivityRegisterRequest;
import com.campus.life.dto.ActivityVO;
import com.campus.life.service.ActivityService;
import com.campus.life.utils.UserContext;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * 活动控制器
 * 路径前缀：/activities
 * 提供校园活动的创建、查询、报名、取消报名等功能
 */
@RestController
@RequestMapping("/activities")
@RequiredArgsConstructor
public class ActivityController {

    private final ActivityService activityService;

    /**
     * 创建活动
     * POST /api/activities
     */
    @PostMapping
    public Result<ActivityVO> createActivity(@Valid @RequestBody ActivityCreateRequest request) {
        Long userId = UserContext.getUserId();
        return Result.success(activityService.createActivity(userId, request), "创建活动成功");
    }

    /**
     * 查询活动列表
     * GET /api/activities?status=registration
     */
    @GetMapping
    public Result<List<ActivityVO>> getActivityList(@RequestParam(required = false) String status) {
        return Result.success(activityService.getActivityList(status));
    }

    /**
     * 报名活动
     * POST /api/activities/{id}/register
     */
    @PostMapping("/{id}/register")
    public Result<ActivityVO> registerActivity(@PathVariable Long id) {
        Long userId = UserContext.getUserId();
        ActivityRegisterRequest request = new ActivityRegisterRequest();
        request.setActivityId(id);
        return Result.success(activityService.registerActivity(userId, request), "报名成功");
    }

    /**
     * 取消报名
     * DELETE /api/activities/{id}/register
     */
    @DeleteMapping("/{id}/register")
    public Result<Void> cancelRegistration(@PathVariable Long id) {
        Long userId = UserContext.getUserId();
        activityService.cancelRegistration(userId, id);
        return Result.success(null, "取消报名成功");
    }
}