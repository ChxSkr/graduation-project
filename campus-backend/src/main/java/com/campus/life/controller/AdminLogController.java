package com.campus.life.controller;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.campus.life.annotation.AdminOperation;
import com.campus.life.common.Result;
import com.campus.life.entity.AdminOperationLog;
import com.campus.life.service.AdminGuard;
import com.campus.life.service.AdminOperationLogService;
import lombok.RequiredArgsConstructor;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDateTime;
import java.util.List;

/**
 * 管理操作日志 Controller
 * 路径前缀：/admin/logs —— 需登录且为管理员（AdminGuard 校验）
 * <p>
 * 日志由 {@code AdminOperationLogAspect} 在业务方法执行后自动落库，本 Controller 只提供查询与清理。
 */
@RestController
@RequestMapping("/admin/logs")
@RequiredArgsConstructor
public class AdminLogController {

    private final AdminOperationLogService operationLogService;
    private final AdminGuard adminGuard;

    /**
     * 分页查询操作日志
     * GET /api/admin/logs?current=1&size=10&keyword=&module=用户管理&result=1&startTime=2026-09-01 00:00:00&endTime=2026-09-30 23:59:59
     */
    @GetMapping
    public Result<IPage<AdminOperationLog>> page(
            @RequestParam(defaultValue = "1") long current,
            @RequestParam(defaultValue = "10") long size,
            @RequestParam(required = false) String keyword,
            @RequestParam(required = false) String module,
            @RequestParam(required = false) Integer result,
            @RequestParam(required = false)
            @DateTimeFormat(pattern = "yyyy-MM-dd HH:mm:ss") LocalDateTime startTime,
            @RequestParam(required = false)
            @DateTimeFormat(pattern = "yyyy-MM-dd HH:mm:ss") LocalDateTime endTime) {
        adminGuard.check();
        return Result.success(operationLogService.page(current, size, keyword, module, result, startTime, endTime));
    }

    /**
     * 日志模块列表（供筛选下拉）
     * GET /api/admin/logs/modules
     */
    @GetMapping("/modules")
    public Result<List<String>> modules() {
        adminGuard.check();
        return Result.success(operationLogService.listModules());
    }

    /**
     * 清理操作日志
     * DELETE /api/admin/logs?before=2026-09-01 00:00:00   —— 清理该时间之前的记录
     * DELETE /api/admin/logs?all=true                     —— 清空全部
     * 说明：清理动作本身同样会被记录（在删除完成后写入），保证审计链不断
     */
    @DeleteMapping
    @AdminOperation(module = "操作日志", desc = "清理操作日志")
    public Result<Integer> clear(
            @RequestParam(required = false)
            @DateTimeFormat(pattern = "yyyy-MM-dd HH:mm:ss") LocalDateTime before,
            @RequestParam(defaultValue = "false") boolean all) {
        adminGuard.check();
        int deleted = operationLogService.clear(before, all);
        return Result.success(deleted, all ? "已清空全部操作日志" : "已清理指定时间之前的操作日志");
    }
}
