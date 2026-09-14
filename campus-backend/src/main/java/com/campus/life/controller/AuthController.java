package com.campus.life.controller;

import com.campus.life.common.Result;
import com.campus.life.dto.LoginRequest;
import com.campus.life.dto.LoginResponse;
import com.campus.life.service.SysUserService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

/**
 * 认证 Controller（登录）
 * 路径前缀：/auth —— 已在拦截器中放行
 * 说明：账号由管理员统一导入开通，不再提供自助注册
 */
@RestController
@RequestMapping("/auth")
@RequiredArgsConstructor
public class AuthController {

    private final SysUserService userService;

    /**
     * 登录
     * POST /api/auth/login
     * 若返回 mustChangePassword=true，客户端须引导用户先修改初始密码
     */
    @PostMapping("/login")
    public Result<LoginResponse> login(@Valid @RequestBody LoginRequest request) {
        return Result.success(userService.login(request));
    }
}
