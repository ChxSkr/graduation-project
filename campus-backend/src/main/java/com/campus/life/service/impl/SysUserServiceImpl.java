package com.campus.life.service.impl;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.campus.life.common.BusinessException;
import com.campus.life.common.IdentityUser;
import com.campus.life.common.ResultCode;
import com.campus.life.common.UserType;
import com.campus.life.dto.AdminUserUpdateRequest;
import com.campus.life.dto.BatchStatusRequest;
import com.campus.life.dto.BusinessStatsVO;
import com.campus.life.dto.ChangePasswordRequest;
import com.campus.life.dto.LoginRequest;
import com.campus.life.dto.LoginResponse;
import com.campus.life.dto.ResetPasswordRequest;
import com.campus.life.dto.UpdateUserRequest;
import com.campus.life.dto.UserImportItem;
import com.campus.life.dto.UserImportRequest;
import com.campus.life.dto.UserImportResultVO;
import com.campus.life.dto.UserInfoVO;
import com.campus.life.dto.UserStatsVO;
import com.campus.life.entity.Student;
import com.campus.life.entity.Teacher;
import com.campus.life.mapper.AdminStatsMapper;
import com.campus.life.service.AdminGuard;
import com.campus.life.service.CampusCardService;
import com.campus.life.service.FileStorageService;
import com.campus.life.service.IdentityService;
import com.campus.life.service.SysUserService;
import com.campus.life.utils.JwtUtils;
import com.campus.life.utils.UserContext;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;
import org.springframework.web.multipart.MultipartFile;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.YearMonth;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * 用户服务实现
 * 身份数据按 student / teacher / admin 三表隔离，统一经 IdentityService 派发
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class SysUserServiceImpl implements SysUserService {

    private final JwtUtils jwtUtils;
    private final PasswordEncoder passwordEncoder;
    private final CampusCardService campusCardService;
    private final IdentityService identityService;
    private final AdminGuard adminGuard;
    private final AdminStatsMapper adminStatsMapper;
    private final FileStorageService fileStorageService;

    @Override
    public LoginResponse login(LoginRequest request) {
        UserType hint = UserType.from(request.getUserType());
        IdentityUser user = identityService.findByAccount(request.getAccount(), hint);
        if (user == null) {
            throw new BusinessException(ResultCode.USER_NOT_EXIST);
        }
        if (!passwordEncoder.matches(request.getPassword(), user.getPasswordHash())) {
            throw new BusinessException(ResultCode.PASSWORD_ERROR);
        }
        if (user.getStatus() != null && user.getStatus() == 0) {
            throw new BusinessException(ResultCode.USER_DISABLED);
        }

        String userType = UserType.codeOf(user.getUserType());
        String token = jwtUtils.generateToken(user.getId(), user.getAccount(), user.getName(), userType);
        log.info("用户登录成功 | userId={} | userType={} | account={}", user.getId(), userType, user.getAccount());

        boolean mustChangePwd = user.getMustChangePwd() != null && user.getMustChangePwd() == 1;
        return LoginResponse.of(token, jwtUtils.getPrefix(), jwtUtils.getExpiration() / 1000,
                UserInfoVO.of(user), mustChangePwd);
    }

    @Override
    public UserInfoVO getCurrentUserInfo() {
        return UserInfoVO.of(requireCurrentUser());
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public UserInfoVO updateCurrentUserInfo(UpdateUserRequest request) {
        IdentityUser current = requireCurrentUser();
        IdentityUser patch = new IdentityUser();
        patch.setId(current.getId());
        patch.setUserType(current.getUserType());
        if (StringUtils.hasText(request.getName())) {
            patch.setName(request.getName().trim());
        }
        if (StringUtils.hasText(request.getCollege())) {
            patch.setCollege(request.getCollege().trim());
        }
        if (StringUtils.hasText(request.getMajor())) {
            patch.setMajor(request.getMajor().trim());
        }
        if (StringUtils.hasText(request.getGrade())) {
            patch.setGrade(request.getGrade().trim());
        }
        if (StringUtils.hasText(request.getAvatar())) {
            patch.setAvatar(request.getAvatar().trim());
        }
        if (StringUtils.hasText(request.getPhone())) {
            patch.setPhone(request.getPhone().trim());
        }
        if (StringUtils.hasText(request.getEmail())) {
            patch.setEmail(request.getEmail().trim());
        }
        identityService.updateProfile(patch);
        return UserInfoVO.of(identityService.getRequired(current.getId(), current.getUserType()));
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public UserInfoVO updateAvatar(MultipartFile file) {
        IdentityUser current = requireCurrentUser();
        String previousAvatar = current.getAvatar();

        // 先落盘拿到新 URL，再写库；写库失败时新文件不会被引用（可由后续清理任务回收）
        String newAvatarUrl = fileStorageService.saveAvatar(file, current.getUserType(), current.getId());

        IdentityUser patch = new IdentityUser();
        patch.setId(current.getId());
        patch.setUserType(current.getUserType());
        patch.setAvatar(newAvatarUrl);
        identityService.updateProfile(patch);

        // 新头像已生效，旧文件成为垃圾数据：失败只记日志，不影响本次上传结果
        if (previousAvatar != null && !previousAvatar.equals(newAvatarUrl)) {
            fileStorageService.deleteAvatar(previousAvatar);
        }

        log.info("头像更新成功 | userId={} | userType={} | url={}", current.getId(), current.getUserType(), newAvatarUrl);
        return UserInfoVO.of(identityService.getRequired(current.getId(), current.getUserType()));
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void changePassword(ChangePasswordRequest request) {
        IdentityUser current = requireCurrentUser();
        if (!passwordEncoder.matches(request.getOldPassword(), current.getPasswordHash())) {
            throw new BusinessException(ResultCode.PASSWORD_ERROR, "原密码不正确");
        }
        // 改密成功后清除首次登录改密标记
        identityService.updatePassword(current.getId(), current.getUserType(),
                passwordEncoder.encode(request.getNewPassword()), false);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public UserImportResultVO importUsers(UserImportRequest request) {
        checkAdmin();
        List<UserImportItem> items = request.getUsers();
        if (items == null || items.isEmpty()) {
            throw new BusinessException(ResultCode.IMPORT_FILE_EMPTY);
        }

        UserType defaultType = UserType.from(request.getUserType());
        UserImportResultVO result = new UserImportResultVO();
        result.setTotal(items.size());
        List<String> errors = new ArrayList<>();
        int success = 0;

        for (int i = 0; i < items.size(); i++) {
            UserImportItem item = items.get(i);
            int row = i + 1;
            try {
                importSingleUser(item, defaultType);
                success++;
            } catch (BusinessException e) {
                errors.add("第" + row + "行（账号 " + item.getAccount() + "）：" + e.getMessage());
            }
        }
        result.setSuccessCount(success);
        result.setFailCount(items.size() - success);
        result.setErrors(errors);
        log.info("管理员批量导入用户 | 总数={} | 成功={} | 失败={}", result.getTotal(), success, result.getFailCount());
        return result;
    }

    /**
     * 导入单个用户：账号查重 → 按角色写入对应身份表（mustChangePwd=1）→ 自动开通校园卡
     */
    private void importSingleUser(UserImportItem item, UserType defaultType) {
        if (!StringUtils.hasText(item.getAccount()) || !StringUtils.hasText(item.getName())
                || !StringUtils.hasText(item.getPassword())) {
            throw new BusinessException(ResultCode.BAD_REQUEST, "账号、姓名、密码不能为空");
        }
        if (item.getPassword().length() < 6 || item.getPassword().length() > 32) {
            throw new BusinessException(ResultCode.BAD_REQUEST, "密码长度需在6-32位之间");
        }
        UserType type = UserType.from(item.getUserType());
        if (type == null) {
            type = defaultType;
        }
        if (type == null) {
            type = UserType.STUDENT;
        }
        if (type == UserType.ADMIN) {
            throw new BusinessException(ResultCode.BAD_REQUEST, "导入角色只能为学生或教师");
        }

        String account = item.getAccount().trim();
        if (identityService.existsAccount(account, type)) {
            throw new BusinessException(ResultCode.BAD_REQUEST,
                    (type == UserType.STUDENT ? "学号" : "工号") + "已存在");
        }

        String encoded = passwordEncoder.encode(item.getPassword());
        IdentityUser created;
        if (type == UserType.STUDENT) {
            Student student = new Student();
            student.setStudentId(account);
            student.setPassword(encoded);
            student.setName(item.getName().trim());
            student.setCollege(item.getCollege());
            student.setMajor(item.getMajor());
            student.setGrade(item.getGrade());
            student.setPhone(item.getPhone());
            student.setEmail(item.getEmail());
            student.setStatus(1);
            student.setMustChangePwd(1);
            created = identityService.createStudent(student);
        } else {
            Teacher teacher = new Teacher();
            teacher.setEmployeeId(account);
            teacher.setPassword(encoded);
            teacher.setName(item.getName().trim());
            teacher.setCollege(item.getCollege());
            teacher.setTitle(item.getTitle());
            teacher.setPhone(item.getPhone());
            teacher.setEmail(item.getEmail());
            teacher.setStatus(1);
            teacher.setMustChangePwd(1);
            created = identityService.createTeacher(teacher);
        }
        // 导入即开通校园卡账户（初始状态未激活，需进入校园卡页面主动激活）
        campusCardService.createCardForUser(created.getId(), created.getName(), type);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void resetPassword(Long userId, String userType, ResetPasswordRequest request) {
        checkAdmin();
        IdentityUser user = identityService.getRequired(userId, UserType.from(userType));
        if (user.getUserType() == UserType.ADMIN) {
            throw new BusinessException(ResultCode.BAD_REQUEST, "不能重置管理员账号密码");
        }
        // 重置后用户首次登录需修改密码
        identityService.updatePassword(user.getId(), user.getUserType(),
                passwordEncoder.encode(request.getPassword()), true);
        log.info("管理员重置用户密码 | userId={} | userType={}", user.getId(), user.getUserType());
    }

    @Override
    public IPage<UserInfoVO> pageUsers(long current, long size, String keyword, String userType, Integer status,
                                       String college, String major) {
        checkAdmin();
        return identityService.pageUsers(current, size, keyword, UserType.from(userType), status, college, major)
                .convert(UserInfoVO::of);
    }

    @Override
    public UserInfoVO getUserDetail(Long userId, String userType) {
        checkAdmin();
        return UserInfoVO.of(identityService.getRequired(userId, UserType.from(userType)));
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public UserInfoVO updateUser(Long userId, String userType, AdminUserUpdateRequest request) {
        checkAdmin();
        IdentityUser user = identityService.getRequired(userId, UserType.from(userType));
        if (StringUtils.hasText(request.getName()) == false && request.getName() != null) {
            throw new BusinessException(ResultCode.BAD_REQUEST, "姓名不能为空");
        }
        IdentityUser patch = new IdentityUser();
        patch.setId(user.getId());
        patch.setUserType(user.getUserType());
        // 仅提交非 null 字段：MyBatis-Plus 默认 NOT_NULL 策略会跳过未赋值字段，避免误清空既有资料
        applyIfNotNull(request.getName(), v -> patch.setName(v.trim()));
        applyIfNotNull(request.getCollege(), v -> patch.setCollege(v.trim()));
        applyIfNotNull(request.getMajor(), v -> patch.setMajor(v.trim()));
        applyIfNotNull(request.getGrade(), v -> patch.setGrade(v.trim()));
        applyIfNotNull(request.getTitle(), v -> patch.setTitle(v.trim()));
        if (request.getIsCounselor() != null) {
            patch.setIsCounselor(request.getIsCounselor());
        }
        applyIfNotNull(request.getPhone(), v -> patch.setPhone(v.trim()));
        applyIfNotNull(request.getEmail(), v -> patch.setEmail(v.trim()));
        identityService.updateProfile(patch);
        log.info("管理员编辑用户资料 | userId={} | userType={}", user.getId(), user.getUserType());
        return UserInfoVO.of(identityService.getRequired(user.getId(), user.getUserType()));
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void deleteUser(Long userId, String userType) {
        checkAdmin();
        IdentityUser user = identityService.getRequired(userId, UserType.from(userType));
        assertNotAdminTarget(user, "不能删除管理员账号");
        assertNotSelf(user, "不能删除自己的账号");
        identityService.deleteUser(user.getId(), user.getUserType());
        log.info("管理员删除用户 | userId={} | userType={}", user.getId(), user.getUserType());
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void batchUpdateStatus(BatchStatusRequest request) {
        checkAdmin();
        Integer status = request.getStatus();
        if (status == null || (status != 0 && status != 1)) {
            throw new BusinessException(ResultCode.BAD_REQUEST, "状态值不合法（0-禁用 1-启用）");
        }
        UserType type = UserType.from(request.getUserType());
        if (type == null) {
            // 三张身份表主键各自自增会撞号，批量操作必须显式指定 userType
            throw new BusinessException(ResultCode.BAD_REQUEST, "请指定用户类型（STUDENT / TEACHER）");
        }
        if (type == UserType.ADMIN) {
            throw new BusinessException(ResultCode.BAD_REQUEST, "不能启用/禁用管理员账号");
        }
        UserType operatorType = UserContext.getUserTypeEnum();
        Long operatorId = UserContext.getUserId();

        List<Long> targets = new ArrayList<>();
        for (Long id : request.getIds()) {
            if (id == null) {
                continue;
            }
            if (type == operatorType && id.equals(operatorId)) {
                throw new BusinessException(ResultCode.BAD_REQUEST, "不能操作自己的账号");
            }
            targets.add(id);
        }
        int affected = 0;
        for (Long id : targets) {
            // 逐条校验存在性，跳过不存在或不属于该身份表的 id，避免误写其他表
            if (identityService.findById(id, type) == null) {
                continue;
            }
            identityService.updateStatus(id, type, status);
            affected++;
        }
        log.info("管理员批量更新账号状态 | userType={} | status={} | 请求={} | 实际生效={}",
                type, status, targets.size(), affected);
    }

    @Override
    public List<UserInfoVO> listUsersForExport(String keyword, String userType, Integer status,
                                               String college, String major) {
        checkAdmin();
        List<UserInfoVO> list = new ArrayList<>();
        for (IdentityUser user : identityService.listUsers(keyword, UserType.from(userType), status, college, major)) {
            list.add(UserInfoVO.of(user));
        }
        return list;
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void updateStatus(Long userId, String userType, Integer status) {
        checkAdmin();
        if (status == null || (status != 0 && status != 1)) {
            throw new BusinessException(ResultCode.BAD_REQUEST, "状态值不合法（0-禁用 1-启用）");
        }
        IdentityUser user = identityService.getRequired(userId, UserType.from(userType));
        assertNotAdminTarget(user, "不能启用/禁用管理员账号");
        assertNotSelf(user, "不能操作自己的账号");
        identityService.updateStatus(user.getId(), user.getUserType(), status);
        log.info("管理员更新账号状态 | userId={} | userType={} | status={}", user.getId(), user.getUserType(), status);
    }

    @Override
    public UserStatsVO getUserStats() {
        checkAdmin();
        UserStatsVO stats = new UserStatsVO();
        stats.setStudentCount(identityService.count(UserType.STUDENT));
        stats.setTeacherCount(identityService.count(UserType.TEACHER));
        stats.setAdminCount(identityService.count(UserType.ADMIN));
        stats.setTotalUsers(identityService.count(null));
        stats.setPendingChangePwdCount(identityService.countMustChangePwd());
        stats.setDisabledCount(identityService.countDisabled());
        stats.setTodayNewCount(identityService.countCreatedAfter(LocalDate.now().atStartOfDay()));
        return stats;
    }

    @Override
    public BusinessStatsVO getBusinessStats() {
        checkAdmin();
        BusinessStatsVO vo = new BusinessStatsVO();

        // 校园卡
        Map<String, Object> card = adminStatsMapper.cardSummary();
        vo.setCardRechargeAmount(toDecimal(card.get("rechargeAmount")));
        // 消费流水原始为负值，对外统一展示为正数总额
        vo.setCardConsumeAmount(toDecimal(card.get("consumeAmount")).abs());
        vo.setCardTxnCount(toLong(card.get("txnCount")));
        vo.setCardTrend(buildCardTrend());

        // 图书借阅
        Map<String, Object> borrow = adminStatsMapper.borrowSummary();
        vo.setBorrowTotal(toLong(borrow.get("total")));
        vo.setBorrowBorrowing(toLong(borrow.get("borrowing")));
        vo.setBorrowOverdue(toLong(borrow.get("overdue")));
        vo.setBorrowReturned(toLong(borrow.get("returned")));
        vo.setTopBooks(toStatItems(adminStatsMapper.topBorrowedBooks(5), false));

        // 缴费
        Map<String, Object> payment = adminStatsMapper.paymentSummary();
        vo.setPaymentTotalAmount(toDecimal(payment.get("totalAmount")));
        vo.setPaymentPaidAmount(toDecimal(payment.get("paidAmount")));
        vo.setPaymentPaidCount(toLong(payment.get("paidCount")));
        vo.setPaymentPendingCount(toLong(payment.get("pendingCount")));
        vo.setPaymentByType(toStatItems(adminStatsMapper.paymentByType(), true));

        // 失物招领
        Map<String, Object> lostFound = adminStatsMapper.lostFoundSummary();
        vo.setLostFoundLostCount(toLong(lostFound.get("lostCount")));
        vo.setLostFoundFoundCount(toLong(lostFound.get("foundCount")));
        vo.setLostFoundCompletedCount(toLong(lostFound.get("completedCount")));
        vo.setLostFoundActiveCount(toLong(lostFound.get("activeCount")));

        // 活动
        Map<String, Object> activity = adminStatsMapper.activitySummary();
        vo.setActivityCount(toLong(activity.get("activityCount")));
        vo.setActivityRegistrationCount(toLong(activity.get("registrationCount")));
        vo.setActivityCheckedInCount(toLong(activity.get("checkedInCount")));

        // 请假
        Map<String, Object> leave = adminStatsMapper.leaveSummary();
        vo.setLeaveTotal(toLong(leave.get("total")));
        vo.setLeavePendingCount(toLong(leave.get("pendingCount")));
        vo.setLeaveApprovedCount(toLong(leave.get("approvedCount")));
        vo.setLeaveRejectedCount(toLong(leave.get("rejectedCount")));

        // 资源与内容
        Map<String, Object> resource = adminStatsMapper.resourceSummary();
        vo.setCourseCount(toLong(resource.get("courseCount")));
        vo.setBookTotalCount(toLong(resource.get("bookTotalCount")));
        vo.setBookAvailableCount(toLong(resource.get("bookAvailableCount")));
        vo.setClubCount(toLong(resource.get("clubCount")));
        vo.setSeatReservationCount(toLong(resource.get("seatReservationCount")));
        vo.setAttendanceCount(toLong(resource.get("attendanceCount")));
        vo.setNewsTotal(toLong(resource.get("newsTotal")));
        vo.setNewsPublished(toLong(resource.get("newsPublished")));

        return vo;
    }

    /**
     * 校园卡近 6 个月收支趋势：对查询结果按月零填充，保证图表时间轴稳定
     */
    private List<BusinessStatsVO.CardTrendPoint> buildCardTrend() {
        Map<String, BusinessStatsVO.CardTrendPoint> byMonth = new HashMap<>();
        List<Map<String, Object>> rows = adminStatsMapper.cardMonthlyTrend();
        if (rows != null) {
            for (Map<String, Object> row : rows) {
                String label = toText(row.get("label"));
                if (!StringUtils.hasText(label)) {
                    continue;
                }
                BusinessStatsVO.CardTrendPoint point = new BusinessStatsVO.CardTrendPoint(label);
                point.setRecharge(toDecimal(row.get("recharge")));
                point.setConsume(toDecimal(row.get("consume")).abs());
                byMonth.put(label, point);
            }
        }
        DateTimeFormatter formatter = DateTimeFormatter.ofPattern("yyyy-MM");
        YearMonth start = YearMonth.now().minusMonths(5);
        List<BusinessStatsVO.CardTrendPoint> trend = new ArrayList<>();
        for (int i = 0; i < 6; i++) {
            String label = start.plusMonths(i).format(formatter);
            BusinessStatsVO.CardTrendPoint existed = byMonth.get(label);
            trend.add(existed != null ? existed : new BusinessStatsVO.CardTrendPoint(label));
        }
        return trend;
    }

    /**
     * Map 结果 → 统计条目列表
     */
    private List<BusinessStatsVO.StatItem> toStatItems(List<Map<String, Object>> rows, boolean withAmount) {
        List<BusinessStatsVO.StatItem> items = new ArrayList<>();
        if (rows == null) {
            return items;
        }
        for (Map<String, Object> row : rows) {
            BusinessStatsVO.StatItem item = new BusinessStatsVO.StatItem(
                    toText(row.get("name")), toLong(row.get("value")));
            if (withAmount) {
                item.setAmount(toDecimal(row.get("amount")));
            }
            items.add(item);
        }
        return items;
    }

    private static BigDecimal toDecimal(Object value) {
        if (value == null) {
            return BigDecimal.ZERO;
        }
        if (value instanceof BigDecimal decimal) {
            return decimal;
        }
        return new BigDecimal(value.toString());
    }

    private static Long toLong(Object value) {
        if (value == null) {
            return 0L;
        }
        if (value instanceof Number number) {
            return number.longValue();
        }
        return Long.parseLong(value.toString());
    }

    private static String toText(Object value) {
        return value == null ? "" : value.toString();
    }

    /**
     * 非 null 时执行赋值（空串视为显式清空，同样写入）
     */
    private static void applyIfNotNull(String value, java.util.function.Consumer<String> setter) {
        if (value != null) {
            setter.accept(value);
        }
    }

    /**
     * 禁止将管理员账号作为管理操作对象
     */
    private void assertNotAdminTarget(IdentityUser user, String message) {
        if (user.getUserType() == UserType.ADMIN) {
            throw new BusinessException(ResultCode.BAD_REQUEST, message);
        }
    }

    /**
     * 禁止操作当前登录账号自身（三表主键会撞号，必须同时比较身份类型与主键）
     */
    private void assertNotSelf(IdentityUser user, String message) {
        if (user.getUserType() == UserContext.getUserTypeEnum()
                && user.getId() != null && user.getId().equals(UserContext.getUserId())) {
            throw new BusinessException(ResultCode.BAD_REQUEST, message);
        }
    }

    /**
     * 获取当前登录用户（含身份类型）
     */
    private IdentityUser requireCurrentUser() {
        Long userId = UserContext.getUserId();
        UserType type = UserContext.getUserTypeEnum();
        if (userId == null || type == null) {
            throw new BusinessException(ResultCode.UNAUTHORIZED);
        }
        return identityService.getRequired(userId, type);
    }

    /**
     * 校验当前登录用户是否为管理员
     */
    private void checkAdmin() {
        adminGuard.check();
    }
}
