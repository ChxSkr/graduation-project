package com.campus.life.controller;

import com.campus.life.annotation.AdminOperation;
import com.campus.life.common.Result;
import com.campus.life.dto.ClubCreationReviewRequest;
import com.campus.life.dto.ClubCreationVO;
import com.campus.life.dto.ClubVO;
import com.campus.life.service.AdminGuard;
import com.campus.life.service.ClubCreationService;
import com.campus.life.service.ClubService;
import com.campus.life.utils.UserContext;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * 管理员社团 Controller
 * 路径前缀：/admin/club —— 需登录且为管理员角色（AdminGuard 校验）
 * 职责：审批学生提交的社团创建申请；通过后成立社团并自动生成社长成员行
 */
@RestController
@RequestMapping("/admin/club")
@RequiredArgsConstructor
public class AdminClubController {

    private final AdminGuard adminGuard;
    private final ClubCreationService clubCreationService;
    private final ClubService clubService;

    /**
     * 社团列表（查看当前已有社团，含停用社团）
     * GET /api/admin/club/list?keyword=&status=
     */
    @GetMapping("/list")
    public Result<List<ClubVO>> listClubs(@RequestParam(required = false) String keyword,
                                          @RequestParam(required = false) Integer status) {
        adminGuard.check();
        return Result.success(clubService.listAllForAdmin(keyword, status));
    }

    /**
     * 社团创建申请列表
     * GET /api/admin/club/creation/list?status=pending
     */
    @GetMapping("/creation/list")
    public Result<List<ClubCreationVO>> listCreations(@RequestParam(required = false) String status) {
        adminGuard.check();
        return Result.success(clubCreationService.listAll(status));
    }

    /**
     * 审批社团创建申请
     * PUT /api/admin/club/creation/{id}/review
     */
    @PutMapping("/creation/{id}/review")
    @AdminOperation(module = "社团管理", desc = "审批社团创建申请")
    public Result<Void> reviewCreation(@PathVariable Long id,
                                       @Valid @RequestBody ClubCreationReviewRequest request) {
        adminGuard.check();
        clubCreationService.review(UserContext.getUserId(), id, request.getApproved(), request.getRemark());
        return Result.success(null, "审核完成");
    }
}
