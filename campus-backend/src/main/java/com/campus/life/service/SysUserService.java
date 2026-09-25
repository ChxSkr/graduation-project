package com.campus.life.service;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.campus.life.dto.AdminUserUpdateRequest;
import com.campus.life.dto.BatchStatusRequest;
import com.campus.life.dto.BusinessStatsVO;
import com.campus.life.dto.ChangePasswordRequest;
import com.campus.life.dto.LoginRequest;
import com.campus.life.dto.LoginResponse;
import com.campus.life.dto.ResetPasswordRequest;
import com.campus.life.dto.UpdateUserRequest;
import com.campus.life.dto.UserImportRequest;
import com.campus.life.dto.UserImportResultVO;
import com.campus.life.dto.UserInfoVO;
import com.campus.life.dto.UserStatsVO;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;

/**
 * 用户服务接口
 * 身份数据已按 student / teacher / admin 三表隔离，具体读写委托 IdentityService 按类型派发
 */
public interface SysUserService {

    /**
     * 登录
     */
    LoginResponse login(LoginRequest request);

    /**
     * 获取当前登录用户信息
     */
    UserInfoVO getCurrentUserInfo();

    /**
     * 修改当前用户信息
     */
    UserInfoVO updateCurrentUserInfo(UpdateUserRequest request);

    /**
     * 上传并更新当前用户头像（上传成功即落库，同时清理旧头像文件）
     */
    UserInfoVO updateAvatar(MultipartFile file);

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
     * userType 为空时按主键在三张身份表中定位
     */
    void resetPassword(Long userId, String userType, ResetPasswordRequest request);

    /**
     * 管理员分页查询用户列表（userType 为空时跨三表合并）
     *
     * @param status  状态筛选：0-禁用 1-正常；为空表示不筛选
     * @param college 学院筛选，仅对学生的 college 字段生效；为空表示不筛选
     * @param major   专业筛选，仅对学生的 major 字段生效；为空表示不筛选
     */
    IPage<UserInfoVO> pageUsers(long current, long size, String keyword, String userType, Integer status,
                                String college, String major);

    /**
     * 管理员查询用户详情
     * userType 为空时按主键在三张身份表中定位
     */
    UserInfoVO getUserDetail(Long userId, String userType);

    /**
     * 管理员编辑用户资料（账号与密码不在本接口范围内）
     */
    UserInfoVO updateUser(Long userId, String userType, AdminUserUpdateRequest request);

    /**
     * 管理员删除用户（逻辑删除，不能删管理员与自己）
     */
    void deleteUser(Long userId, String userType);

    /**
     * 管理员批量启用/禁用账号（要求同属一张身份表）
     */
    void batchUpdateStatus(BatchStatusRequest request);

    /**
     * 按条件导出用户全量列表（不分页）；筛选口径与 pageUsers 一致
     */
    List<UserInfoVO> listUsersForExport(String keyword, String userType, Integer status, String college, String major);

    /**
     * 管理员启用/禁用账号
     * userType 为空时按主键在三张身份表中定位
     */
    void updateStatus(Long userId, String userType, Integer status);

    /**
     * 用户统计（管理后台仪表盘）
     */
    UserStatsVO getUserStats();

    /**
     * 业务数据统计（管理后台业务看板）
     */
    BusinessStatsVO getBusinessStats();
}
