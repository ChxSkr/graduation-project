package com.campus.life.service;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.campus.life.entity.AdminOperationLog;

import java.time.LocalDateTime;
import java.util.List;

/**
 * 管理操作日志服务
 */
public interface AdminOperationLogService {

    /**
     * 分页查询操作日志
     *
     * @param keyword 关键词（匹配操作描述 / 操作人账号 / 请求方法）
     * @param module  模块筛选
     * @param result  结果筛选：0-失败 1-成功
     * @param start   起始时间（含）
     * @param end     截止时间（含）
     */
    IPage<AdminOperationLog> page(long current, long size, String keyword, String module,
                                  Integer result, LocalDateTime start, LocalDateTime end);

    /**
     * 日志中出现过的模块列表（供前端筛选下拉）
     */
    List<String> listModules();

    /**
     * 清理日志
     *
     * @param before 清理该时间之前的记录（与 all 二选一）
     * @param all    true 表示清空全部
     * @return 实际删除条数
     */
    int clear(LocalDateTime before, boolean all);
}
