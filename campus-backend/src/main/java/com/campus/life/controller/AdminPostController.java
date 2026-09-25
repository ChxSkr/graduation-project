package com.campus.life.controller;

import com.campus.life.common.PageResult;
import com.campus.life.common.Result;
import com.campus.life.common.UserType;
import com.campus.life.dto.AdminPostVO;
import com.campus.life.service.AdminGuard;
import com.campus.life.service.PostService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

/**
 * 管理员校园广场 Controller
 * 路径前缀：/admin/post —— 需登录且为管理员角色（AdminGuard 校验）
 *
 * <p>动态分存于 student_post / teacher_post 两套表，两表主键各自自增会撞号，
 * 因此列表与详情都必须由前端指明 userType（缺省按学生处理）。
 *
 * <p>管理端**不做匿名脱敏**：匿名动态在此展示真实作者（账号 + 姓名），
 * 这是「匿名发布」能够被治理的前提。因此本模块只读、不提供写接口，
 * 避免管理员误改用户内容；如需下架动态，应另行走 status 处置流程。
 */
@RestController
@RequestMapping("/admin/post")
@RequiredArgsConstructor
public class AdminPostController {

    private final AdminGuard adminGuard;
    private final PostService postService;

    /**
     * 动态列表（含匿名动态与已隐藏动态，展示真实作者）
     * GET /api/admin/post/list?current=1&size=10&userType=STUDENT&keyword=&anonymous=
     *
     * @param anonymous 匿名筛选：1-只看匿名，0-只看实名，不传-全部
     */
    @GetMapping("/list")
    public Result<PageResult<AdminPostVO>> list(@RequestParam(required = false, defaultValue = "1") Long current,
                                                @RequestParam(required = false, defaultValue = "10") Long size,
                                                @RequestParam(required = false) String userType,
                                                @RequestParam(required = false) String keyword,
                                                @RequestParam(required = false) Integer anonymous) {
        adminGuard.check();
        return Result.success(PageResult.of(
                postService.adminList(current, size, keyword, anonymous, resolveType(userType))));
    }

    /**
     * 动态详情（完整内容 + 配图 + 评论列表，展示真实作者）
     * GET /api/admin/post/{id}?userType=STUDENT
     */
    @GetMapping("/{id}")
    public Result<AdminPostVO> detail(@PathVariable Long id,
                                      @RequestParam(required = false) String userType) {
        adminGuard.check();
        return Result.success(postService.adminDetail(id, resolveType(userType)));
    }

    /** 非法 / 缺失的身份一律按学生处理（前端始终会传，此处仅容错，避免 500） */
    private UserType resolveType(String userType) {
        return UserType.from(userType) == UserType.TEACHER ? UserType.TEACHER : UserType.STUDENT;
    }
}
