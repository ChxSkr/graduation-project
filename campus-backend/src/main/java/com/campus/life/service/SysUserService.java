package com.campus.life.service;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.service.IService;
import com.campus.life.dto.*;
import com.campus.life.entity.SysUser;

/**
 * 用户服务接口
 */
public interface SysUserService extends IService<SysUser> {

    /**
     * 登录
     */
    LoginResponse login(LoginRequest request);

    /**
     * 获取当前登录用户信息
     */
    UserInfoVO getCurrentUserInfo();

    /**
     * 根据ID获取用户信息
     */
    SysUser getById(Long userId);

    /**
     * 修改当前用户信息
     */
    UserInfoVO updateCurrentUserInfo(UpdateUserRequest request);

    /**
     * 修改密码（成功后清除首次登录改密标记）
     */
    void changePassword(ChangePasswordRequest request);

    /**
     * 管理员批量导入用户（初始密码统一由管理员下发，导入后需首次登录修改密码）
     */
    UserImportResultVO importUsers(UserImportRequest request);

    /**
     * 管理员重置用户密码（重置后用户首次登录需修改密码）
     */
    void resetPassword(Long userId, ResetPasswordRequest request);

    /**
     * 管理员分页查询用户列表
     */
    IPage<UserInfoVO> pageUsers(long current, long size, String keyword);

    /**
     * 管理员启用/禁用账号
     */
    void updateStatus(Long userId, Integer status);

    /**
     * 用户统计（管理后台仪表盘）
     */
    UserStatsVO getUserStats();
}
