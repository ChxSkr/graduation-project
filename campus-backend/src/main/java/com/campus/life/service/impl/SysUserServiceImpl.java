package com.campus.life.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.campus.life.common.BusinessException;
import com.campus.life.common.ResultCode;
import com.campus.life.dto.*;
import com.campus.life.entity.SysUser;
import com.campus.life.mapper.SysUserMapper;
import com.campus.life.service.CampusCardService;
import com.campus.life.service.SysUserService;
import com.campus.life.utils.JwtUtils;
import com.campus.life.utils.UserContext;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.BeanUtils;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

/**
 * 用户服务实现
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class SysUserServiceImpl extends ServiceImpl<SysUserMapper, SysUser> implements SysUserService {

    private final JwtUtils jwtUtils;
    private final PasswordEncoder passwordEncoder;
    private final CampusCardService campusCardService;

    @Override
    public LoginResponse login(LoginRequest request) {
        SysUser user = findByStudentId(request.getStudentId());
        if (user == null) {
            throw new BusinessException(ResultCode.USER_NOT_EXIST);
        }
        if (!passwordEncoder.matches(request.getPassword(), user.getPassword())) {
            throw new BusinessException(ResultCode.PASSWORD_ERROR);
        }
        if (user.getStatus() != null && user.getStatus() == 0) {
            throw new BusinessException(ResultCode.USER_DISABLED);
        }

        String token = jwtUtils.generateToken(user.getId(), user.getStudentId(), user.getName());
        log.info("用户登录成功 | userId={} | studentId={}", user.getId(), user.getStudentId());

        boolean mustChangePwd = user.getMustChangePwd() != null && user.getMustChangePwd() == 1;
        return LoginResponse.of(token, jwtUtils.getPrefix(), jwtUtils.getExpiration() / 1000,
                UserInfoVO.of(user), mustChangePwd);
    }

    @Override
    public UserInfoVO getCurrentUserInfo() {
        Long userId = UserContext.getUserId();
        if (userId == null) {
            throw new BusinessException(ResultCode.UNAUTHORIZED);
        }
        return UserInfoVO.of(getById(userId));
    }

    @Override
    public SysUser getById(Long userId) {
        SysUser user = super.getById(userId);
        if (user == null) {
            throw new BusinessException(ResultCode.USER_NOT_EXIST);
        }
        return user;
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public UserInfoVO updateCurrentUserInfo(UpdateUserRequest request) {
        Long userId = UserContext.getUserId();
        SysUser user = getById(userId);
        if (request.getName() != null && !request.getName().trim().isEmpty()) {
            user.setName(request.getName().trim());
        }
        if (request.getCollege() != null && !request.getCollege().trim().isEmpty()) {
            user.setCollege(request.getCollege().trim());
        }
        if (request.getMajor() != null && !request.getMajor().trim().isEmpty()) {
            user.setMajor(request.getMajor().trim());
        }
        if (request.getGrade() != null && !request.getGrade().trim().isEmpty()) {
            user.setGrade(request.getGrade().trim());
        }
        if (request.getAvatar() != null && !request.getAvatar().trim().isEmpty()) {
            user.setAvatar(request.getAvatar().trim());
        }
        if (request.getPhone() != null && !request.getPhone().trim().isEmpty()) {
            user.setPhone(request.getPhone().trim());
        }
        if (request.getEmail() != null && !request.getEmail().trim().isEmpty()) {
            user.setEmail(request.getEmail().trim());
        }
        updateById(user);
        return UserInfoVO.of(user);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void changePassword(ChangePasswordRequest request) {
        Long userId = UserContext.getUserId();
        SysUser user = getById(userId);
        if (!passwordEncoder.matches(request.getOldPassword(), user.getPassword())) {
            throw new BusinessException(ResultCode.PASSWORD_ERROR, "原密码不正确");
        }
        user.setPassword(passwordEncoder.encode(request.getNewPassword()));
        // 改密成功后清除首次登录改密标记
        user.setMustChangePwd(0);
        updateById(user);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public UserImportResultVO importUsers(UserImportRequest request) {
        checkAdmin();
        List<UserImportItem> items = request.getUsers();
        if (items == null || items.isEmpty()) {
            throw new BusinessException(ResultCode.IMPORT_FILE_EMPTY);
        }

        UserImportResultVO result = new UserImportResultVO();
        result.setTotal(items.size());
        List<String> errors = new ArrayList<>();
        int success = 0;

        for (int i = 0; i < items.size(); i++) {
            UserImportItem item = items.get(i);
            int row = i + 1;
            try {
                importSingleUser(item);
                success++;
            } catch (BusinessException e) {
                errors.add("第" + row + "行（学号 " + item.getStudentId() + "）：" + e.getMessage());
            }
        }
        result.setSuccessCount(success);
        result.setFailCount(items.size() - success);
        result.setErrors(errors);
        log.info("管理员批量导入用户 | 总数={} | 成功={} | 失败={}", result.getTotal(), success, result.getFailCount());
        return result;
    }

    /**
     * 导入单个用户：学号查重 → 创建用户（mustChangePwd=1）→ 自动开通校园卡
     */
    private void importSingleUser(UserImportItem item) {
        if (!StringUtils.hasText(item.getStudentId()) || !StringUtils.hasText(item.getName())
                || !StringUtils.hasText(item.getPassword())) {
            throw new BusinessException(ResultCode.BAD_REQUEST, "学号、姓名、密码不能为空");
        }
        if (item.getPassword().length() < 6 || item.getPassword().length() > 32) {
            throw new BusinessException(ResultCode.BAD_REQUEST, "密码长度需在6-32位之间");
        }
        if (findByStudentId(item.getStudentId().trim()) != null) {
            throw new BusinessException(ResultCode.STUDENT_ID_EXISTS);
        }
        SysUser user = new SysUser();
        user.setStudentId(item.getStudentId().trim());
        user.setPassword(passwordEncoder.encode(item.getPassword()));
        user.setName(item.getName().trim());
        user.setCollege(item.getCollege());
        user.setMajor(item.getMajor());
        user.setGrade(item.getGrade());
        user.setPhone(item.getPhone());
        user.setEmail(item.getEmail());
        user.setStatus(1);
        user.setRole("STUDENT");
        // 管理员统一下发初始密码，用户首次登录必须修改
        user.setMustChangePwd(1);
        save(user);
        // 导入即开通校园卡账户（初始状态未激活，需进入校园卡页面主动激活）
        campusCardService.createCardForUser(user.getId(), user.getName());
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void resetPassword(Long userId, ResetPasswordRequest request) {
        checkAdmin();
        SysUser user = getById(userId);
        if ("ADMIN".equalsIgnoreCase(user.getRole())) {
            throw new BusinessException(ResultCode.BAD_REQUEST, "不能重置管理员账号密码");
        }
        user.setPassword(passwordEncoder.encode(request.getPassword()));
        // 重置后用户首次登录需修改密码
        user.setMustChangePwd(1);
        updateById(user);
        log.info("管理员重置用户密码 | userId={}", userId);
    }

    @Override
    public IPage<UserInfoVO> pageUsers(long current, long size, String keyword) {
        checkAdmin();
        LambdaQueryWrapper<SysUser> wrapper = new LambdaQueryWrapper<>();
        if (StringUtils.hasText(keyword)) {
            wrapper.and(w -> w.like(SysUser::getStudentId, keyword)
                    .or().like(SysUser::getName, keyword));
        }
        wrapper.orderByDesc(SysUser::getId);
        IPage<SysUser> page = page(new Page<>(current, size), wrapper);
        return page.convert(UserInfoVO::of);
    }

    /**
     * 校验当前登录用户是否为管理员
     */
    private void checkAdmin() {
        Long userId = UserContext.getUserId();
        if (userId == null) {
            throw new BusinessException(ResultCode.UNAUTHORIZED);
        }
        SysUser user = super.getById(userId);
        if (user == null || !"ADMIN".equalsIgnoreCase(user.getRole())) {
            throw new BusinessException(ResultCode.NOT_ADMIN);
        }
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void updateStatus(Long userId, Integer status) {
        Long operatorId = UserContext.getUserId();
        checkAdmin();
        if (status == null || (status != 0 && status != 1)) {
            throw new BusinessException(ResultCode.BAD_REQUEST, "状态值不合法（0-禁用 1-启用）");
        }
        if (userId.equals(operatorId)) {
            throw new BusinessException(ResultCode.BAD_REQUEST, "不能操作自己的账号");
        }
        SysUser user = getById(userId);
        if ("ADMIN".equalsIgnoreCase(user.getRole())) {
            throw new BusinessException(ResultCode.BAD_REQUEST, "不能启用/禁用管理员账号");
        }
        user.setStatus(status);
        updateById(user);
        log.info("管理员更新账号状态 | userId={} | status={}", userId, status);
    }

    @Override
    public UserStatsVO getUserStats() {
        checkAdmin();
        UserStatsVO stats = new UserStatsVO();
        stats.setTotalUsers(count());
        stats.setStudentCount(count(new LambdaQueryWrapper<SysUser>().eq(SysUser::getRole, "STUDENT")));
        stats.setTeacherCount(count(new LambdaQueryWrapper<SysUser>().eq(SysUser::getRole, "TEACHER")));
        stats.setAdminCount(count(new LambdaQueryWrapper<SysUser>().eq(SysUser::getRole, "ADMIN")));
        stats.setPendingChangePwdCount(count(new LambdaQueryWrapper<SysUser>().eq(SysUser::getMustChangePwd, 1)));
        stats.setDisabledCount(count(new LambdaQueryWrapper<SysUser>().eq(SysUser::getStatus, 0)));
        LocalDateTime todayStart = LocalDate.now().atStartOfDay();
        stats.setTodayNewCount(count(new LambdaQueryWrapper<SysUser>()
                .ge(SysUser::getCreateTime, todayStart)));
        return stats;
    }

    private SysUser findByStudentId(String studentId) {
        return getOne(new LambdaQueryWrapper<SysUser>()
                .eq(SysUser::getStudentId, studentId));
    }
}
