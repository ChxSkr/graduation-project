package com.campus.life.controller;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.campus.life.annotation.AdminOperation;
import com.campus.life.common.Result;
import com.campus.life.dto.AdminUserUpdateRequest;
import com.campus.life.dto.BatchStatusRequest;
import com.campus.life.dto.BusinessStatsVO;
import com.campus.life.dto.ResetPasswordRequest;
import com.campus.life.dto.UserImportRequest;
import com.campus.life.dto.UserImportResultVO;
import com.campus.life.dto.UserInfoVO;
import com.campus.life.dto.UserStatsVO;
import com.campus.life.dto.UpdateStatusRequest;
import com.campus.life.service.SysUserService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.nio.charset.StandardCharsets;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.List;

/**
 * 管理员 Controller（用户管理 + 业务统计）
 * 路径前缀：/admin —— 需登录且为管理员角色（Service 层校验）
 * 说明：账号由管理员统一导入开通，用户首次登录须修改初始密码
 */
@RestController
@RequestMapping("/admin")
@RequiredArgsConstructor
public class AdminController {

    private static final DateTimeFormatter TIME_FORMATTER = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss");

    private final SysUserService userService;

    /**
     * 批量导入用户
     * POST /api/admin/users/import
     */
    @PostMapping("/users/import")
    @AdminOperation(module = "用户管理", desc = "批量导入用户")
    public Result<UserImportResultVO> importUsers(@Valid @RequestBody UserImportRequest request) {
        return Result.success(userService.importUsers(request), "导入完成");
    }

    /**
     * 重置用户密码（重置后用户首次登录需修改密码）
     * PUT /api/admin/users/{id}/password?userType=STUDENT
     * userType 可选，为空时按主键在三张身份表中定位
     */
    @PutMapping("/users/{id}/password")
    @AdminOperation(module = "用户管理", desc = "重置用户密码")
    public Result<Void> resetPassword(@PathVariable Long id,
                                      @RequestParam(required = false) String userType,
                                      @Valid @RequestBody ResetPasswordRequest request) {
        userService.resetPassword(id, userType, request);
        return Result.success(null, "密码重置成功");
    }

    /**
     * 分页查询用户列表（支持账号/姓名搜索，按角色与状态筛选）
     * GET /api/admin/users?current=1&size=10&keyword=xxx&userType=STUDENT&status=1&college=计算机学院&major=软件工程
     * userType 可选，为空时跨三张身份表合并分页；status 可选（0-禁用 1-正常）
     * college / major 可选，仅对学生的学院、专业字段生效
     */
    @GetMapping("/users")
    public Result<IPage<UserInfoVO>> pageUsers(@RequestParam(defaultValue = "1") long current,
                                              @RequestParam(defaultValue = "10") long size,
                                              @RequestParam(required = false) String keyword,
                                              @RequestParam(required = false) String userType,
                                              @RequestParam(required = false) Integer status,
                                              @RequestParam(required = false) String college,
                                              @RequestParam(required = false) String major) {
        return Result.success(userService.pageUsers(current, size, keyword, userType, status, college, major));
    }

    /**
     * 导出用户列表为 CSV
     * GET /api/admin/users/export?keyword=xxx&userType=STUDENT&status=1&college=计算机学院&major=软件工程
     * Spring 路径匹配对字面量片段优先于路径变量，故本映射与 /users/{id} 不冲突
     */
    @GetMapping("/users/export")
    @AdminOperation(module = "用户管理", desc = "导出用户列表")
    public ResponseEntity<byte[]> exportUsers(@RequestParam(required = false) String keyword,
                                              @RequestParam(required = false) String userType,
                                              @RequestParam(required = false) Integer status,
                                              @RequestParam(required = false) String college,
                                              @RequestParam(required = false) String major) {
        List<UserInfoVO> users = userService.listUsersForExport(keyword, userType, status, college, major);
        StringBuilder csv = new StringBuilder();
        csv.append('\ufeff'); // UTF-8 BOM，保证 Excel 打开不乱码
        csv.append("账号/学号/工号,姓名,角色,学院,专业,年级,职称,手机号,邮箱,状态,待改密,创建时间\r\n");
        for (UserInfoVO user : users) {
            csv.append(csvCell(user.getAccount())).append(',')
                    .append(csvCell(user.getName())).append(',')
                    .append(csvCell(roleLabel(user.getRole()))).append(',')
                    .append(csvCell(user.getCollege())).append(',')
                    .append(csvCell(user.getMajor())).append(',')
                    .append(csvCell(user.getGrade())).append(',')
                    .append(csvCell(user.getTitle())).append(',')
                    .append(csvCell(user.getPhone())).append(',')
                    .append(csvCell(user.getEmail())).append(',')
                    .append(user.getStatus() != null && user.getStatus() == 0 ? "禁用" : "正常").append(',')
                    .append(user.getMustChangePwd() != null && user.getMustChangePwd() == 1 ? "是" : "否").append(',')
                    .append(csvCell(formatTime(user.getCreateTime())))
                    .append("\r\n");
        }
        String filename = "users-" + LocalDateTime.now().format(DateTimeFormatter.ofPattern("yyyyMMddHHmmss")) + ".csv";
        HttpHeaders headers = new HttpHeaders();
        headers.setContentType(new MediaType("text", "csv", StandardCharsets.UTF_8));
        headers.set(HttpHeaders.CONTENT_DISPOSITION, "attachment; filename=\"" + filename + "\"");
        return new ResponseEntity<>(csv.toString().getBytes(StandardCharsets.UTF_8), headers, HttpStatus.OK);
    }

    /**
     * 用户详情
     * GET /api/admin/users/{id}?userType=STUDENT
     */
    @GetMapping("/users/{id}")
    public Result<UserInfoVO> getUserDetail(@PathVariable Long id,
                                            @RequestParam(required = false) String userType) {
        return Result.success(userService.getUserDetail(id, userType));
    }

    /**
     * 编辑用户资料（不改账号与密码）
     * PUT /api/admin/users/{id}?userType=STUDENT
     */
    @PutMapping("/users/{id}")
    @AdminOperation(module = "用户管理", desc = "编辑用户资料")
    public Result<UserInfoVO> updateUser(@PathVariable Long id,
                                         @RequestParam(required = false) String userType,
                                         @Valid @RequestBody AdminUserUpdateRequest request) {
        return Result.success(userService.updateUser(id, userType, request), "资料已更新");
    }

    /**
     * 删除用户（逻辑删除，管理员账号与自己不可删）
     * DELETE /api/admin/users/{id}?userType=STUDENT
     */
    @DeleteMapping("/users/{id}")
    @AdminOperation(module = "用户管理", desc = "删除用户")
    public Result<Void> deleteUser(@PathVariable Long id,
                                   @RequestParam(required = false) String userType) {
        userService.deleteUser(id, userType);
        return Result.success(null, "账号已删除");
    }

    /**
     * 批量启用/禁用账号（同一身份表内，必须显式指定 userType）
     * PUT /api/admin/users/batch/status
     */
    @PutMapping("/users/batch/status")
    @AdminOperation(module = "用户管理", desc = "批量启用/禁用账号")
    public Result<Void> batchUpdateStatus(@Valid @RequestBody BatchStatusRequest request) {
        userService.batchUpdateStatus(request);
        return Result.success(null, request.getStatus() == 1 ? "所选账号已启用" : "所选账号已禁用");
    }

    /**
     * 启用/禁用账号
     * PUT /api/admin/users/{id}/status?userType=STUDENT
     * userType 可选，为空时按主键在三张身份表中定位
     */
    @PutMapping("/users/{id}/status")
    @AdminOperation(module = "用户管理", desc = "启用/禁用账号")
    public Result<Void> updateStatus(@PathVariable Long id,
                                     @RequestParam(required = false) String userType,
                                     @Valid @RequestBody UpdateStatusRequest request) {
        userService.updateStatus(id, userType, request.getStatus());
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

    /**
     * 业务数据统计（业务看板）
     * GET /api/admin/stats/business
     */
    @GetMapping("/stats/business")
    public Result<BusinessStatsVO> getBusinessStats() {
        return Result.success(userService.getBusinessStats());
    }

    /** CSV 单元格转义：统一加引号并转义内部引号，兼容含逗号/引号的内容 */
    private static String csvCell(String value) {
        if (value == null) {
            return "";
        }
        return "\"" + value.replace("\"", "\"\"") + "\"";
    }

    private static String roleLabel(String role) {
        if (role == null) {
            return "";
        }
        return switch (role) {
            case "STUDENT" -> "学生";
            case "TEACHER" -> "教师";
            case "ADMIN" -> "管理员";
            default -> role;
        };
    }

    private static String formatTime(LocalDateTime time) {
        return time == null ? "" : time.format(TIME_FORMATTER);
    }
}
