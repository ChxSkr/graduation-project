package com.campus.life.controller;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.campus.life.common.Result;
import com.campus.life.dto.ResetPasswordRequest;
import com.campus.life.dto.UserInfoVO;
import com.campus.life.dto.UserImportRequest;
import com.campus.life.dto.UserImportResultVO;
import com.campus.life.dto.UserStatsVO;
import com.campus.life.dto.UpdateStatusRequest;
import com.campus.life.service.SysUserService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

/**
 * 管理员 Controller（用户管理）
 * 路径前缀：/admin —— 需登录且为管理员角色（Service 层校验）
 * 说明：账号由管理员统一导入开通，用户首次登录须修改初始密码
 */
@RestController
@RequestMapping("/admin")
@RequiredArgsConstructor
public class AdminController {

    private final SysUserService userService;

    /**
     * 批量导入用户
     * POST /api/admin/users/import
     */
    @PostMapping("/users/import")
    public Result<UserImportResultVO> importUsers(@Valid @RequestBody UserImportRequest request) {
        return Result.success(userService.importUsers(request), "导入完成");
    }

    /**
     * 重置用户密码（重置后用户首次登录需修改密码）
     * PUT /api/admin/users/{id}/password
     */
    @PutMapping("/users/{id}/password")
    public Result<Void> resetPassword(@PathVariable Long id,
                                      @Valid @RequestBody ResetPasswordRequest request) {
        userService.resetPassword(id, request);
        return Result.success(null, "密码重置成功");
    }

    /**
     * 分页查询用户列表（支持按学号/姓名搜索）
     * GET /api/admin/users?current=1&size=10&keyword=xxx
     */
    @GetMapping("/users")
    public Result<IPage<UserInfoVO>> pageUsers(@RequestParam(defaultValue = "1") long current,
                                               @RequestParam(defaultValue = "10") long size,
                                               @RequestParam(required = false) String keyword) {
        return Result.success(userService.pageUsers(current, size, keyword));
    }

    /**
     * 启用/禁用账号
     * PUT /api/admin/users/{id}/status
     */
    @PutMapping("/users/{id}/status")
    public Result<Void> updateStatus(@PathVariable Long id,
                                     @Valid @RequestBody UpdateStatusRequest request) {
        userService.updateStatus(id, request.getStatus());
        return Result.success(null, request.getStatus() == 1 ? "账号已启用" : "账号已禁用");
    }

    /**
     * 用户统计（仪表盘）
     * GET /api/admin/users/stats
     */
    @GetMapping("/users/stats")
    public Result<UserStatsVO> getUserStats() {
        return Result.success(userService.getUserStats());
    }
}
