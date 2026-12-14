package com.campus.life.controller;

import com.campus.life.common.Result;
import com.campus.life.dto.LeaveApplyRequest;
import com.campus.life.dto.LeaveReviewRequest;
import com.campus.life.dto.LeaveVO;
import com.campus.life.service.LeaveService;
import com.campus.life.utils.UserContext;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * 请假控制器
 * 路径前缀：/leave
 */
@RestController
@RequestMapping("/leave")
@RequiredArgsConstructor
public class LeaveController {

    private final LeaveService leaveService;

    /**
     * 请假申请
     * POST /api/leave/apply
     */
    @PostMapping("/apply")
    public Result<LeaveVO> applyLeave(@Valid @RequestBody LeaveApplyRequest request) {
        Long userId = UserContext.getUserId();
        return Result.success(leaveService.applyLeave(userId, request), "申请成功");
    }

    /**
     * 查询我的请假记录
     * GET /api/leave/my
     */
    @GetMapping("/my")
    public Result<List<LeaveVO>> getMyLeaves() {
        Long userId = UserContext.getUserId();
        return Result.success(leaveService.getMyLeaves(userId));
    }

    /**
     * 审批请假（辅导员）
     * PUT /api/leave/{id}/review
     */
    @PutMapping("/{id}/review")
    public Result<Void> reviewLeave(@PathVariable Long id,
                                    @Valid @RequestBody LeaveReviewRequest request) {
        Long counselorId = UserContext.getUserId();
        leaveService.reviewLeave(counselorId, id, request.getApproved(), request.getRemark());
        return Result.success(null, "审批完成");
    }

    /**
     * 辅导员端请假列表（可筛状态）
     * GET /api/leave/counselor/list?status=pending
     */
    @GetMapping("/counselor/list")
    public Result<List<LeaveVO>> listCounselorLeaves(@RequestParam(required = false) String status) {
        return Result.success(leaveService.listCounselorLeaves(UserContext.getUserId(), status));
    }

    /**
     * 课程教师端同步副本（只读，可筛状态）
     * GET /api/leave/teacher/list?status=pending
     */
    @GetMapping("/teacher/list")
    public Result<List<LeaveVO>> listLeaves(@RequestParam(required = false) String status) {
        return Result.success(leaveService.listCourseTeacherLeaves(UserContext.getUserId(), status));
    }
}