package com.campus.life.controller;

import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.campus.life.annotation.AdminOperation;
import com.campus.life.common.PageResult;
import com.campus.life.common.Result;
import com.campus.life.dto.NewsSaveRequest;
import com.campus.life.entity.News;
import com.campus.life.entity.NewsCategory;
import com.campus.life.service.AdminGuard;
import com.campus.life.service.NewsService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * 公告（资讯）管理 Controller
 * 路径前缀：/admin/news
 * <p>
 * 说明：/news/** 已在 WebMvcConfig 中作为公开接口放行，因此管理端接口必须挂在 /admin/news/** 下，
 * 由 JwtInterceptor 保证登录态，再由 AdminGuard 保证管理员角色。
 */
@RestController
@RequestMapping("/admin/news")
@RequiredArgsConstructor
public class AdminNewsController {

    private final NewsService newsService;
    private final AdminGuard adminGuard;

    /**
     * 公告分页（含已下架）
     * GET /api/admin/news?current=1&size=10&categoryCode=notice&keyword=&status=1
     */
    @GetMapping
    public Result<PageResult<News>> page(@RequestParam(required = false, defaultValue = "1") Long current,
                                         @RequestParam(required = false, defaultValue = "10") Long size,
                                         @RequestParam(required = false) String categoryCode,
                                         @RequestParam(required = false) String keyword,
                                         @RequestParam(required = false) Integer status) {
        adminGuard.check();
        Page<News> page = newsService.pageNewsForAdmin(current, size, categoryCode, keyword, status);
        return Result.success(PageResult.of(page));
    }

    /**
     * 公告分类列表（供筛选下拉与编辑表单复用）
     * GET /api/admin/news/categories
     */
    @GetMapping("/categories")
    public Result<List<NewsCategory>> categories() {
        adminGuard.check();
        return Result.success(newsService.listCategories());
    }

    /**
     * 公告详情（不增加阅读量，管理端查看用）
     * GET /api/admin/news/{id}
     */
    @GetMapping("/{id}")
    public Result<News> detail(@PathVariable Long id) {
        adminGuard.check();
        return Result.success(newsService.getNewsForAdmin(id));
    }

    /**
     * 新增公告
     * POST /api/admin/news
     */
    @PostMapping
    @AdminOperation(module = "公告管理", desc = "新增公告")
    public Result<News> create(@Valid @RequestBody NewsSaveRequest request) {
        adminGuard.check();
        return Result.success(newsService.createNews(request, adminGuard.currentAdminName()), "公告已发布");
    }

    /**
     * 编辑公告
     * PUT /api/admin/news/{id}
     */
    @PutMapping("/{id}")
    @AdminOperation(module = "公告管理", desc = "编辑公告")
    public Result<News> update(@PathVariable Long id, @Valid @RequestBody NewsSaveRequest request) {
        adminGuard.check();
        return Result.success(newsService.updateNews(id, request), "公告已更新");
    }

    /**
     * 上架 / 下架
     * PUT /api/admin/news/{id}/status?status=1
     */
    @PutMapping("/{id}/status")
    @AdminOperation(module = "公告管理", desc = "上架/下架公告")
    public Result<Void> updateStatus(@PathVariable Long id, @RequestParam Integer status) {
        adminGuard.check();
        newsService.updateNewsStatus(id, status);
        return Result.success(null, status == 1 ? "公告已上架" : "公告已下架");
    }

    /**
     * 删除公告（逻辑删除）
     * DELETE /api/admin/news/{id}
     */
    @DeleteMapping("/{id}")
    @AdminOperation(module = "公告管理", desc = "删除公告")
    public Result<Void> delete(@PathVariable Long id) {
        adminGuard.check();
        newsService.deleteNews(id);
        return Result.success(null, "公告已删除");
    }
}
