package com.campus.life.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.campus.life.common.BusinessException;
import com.campus.life.common.ResultCode;
import com.campus.life.entity.AdminOperationLog;
import com.campus.life.mapper.AdminOperationLogMapper;
import com.campus.life.service.AdminOperationLogService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;

/**
 * 管理操作日志服务实现
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class AdminOperationLogServiceImpl implements AdminOperationLogService {

    private final AdminOperationLogMapper operationLogMapper;

    @Override
    public IPage<AdminOperationLog> page(long current, long size, String keyword, String module,
                                        Integer result, LocalDateTime start, LocalDateTime end) {
        LambdaQueryWrapper<AdminOperationLog> wrapper = new LambdaQueryWrapper<AdminOperationLog>()
                .orderByDesc(AdminOperationLog::getCreateTime)
                .orderByDesc(AdminOperationLog::getId);
        if (StringUtils.hasText(module)) {
            wrapper.eq(AdminOperationLog::getModule, module.trim());
        }
        if (result != null) {
            wrapper.eq(AdminOperationLog::getResult, result);
        }
        if (start != null) {
            wrapper.ge(AdminOperationLog::getCreateTime, start);
        }
        if (end != null) {
            wrapper.le(AdminOperationLog::getCreateTime, end);
        }
        if (StringUtils.hasText(keyword)) {
            String trimmed = keyword.trim();
            wrapper.and(w -> w.like(AdminOperationLog::getOperation, trimmed)
                    .or().like(AdminOperationLog::getUsername, trimmed)
                    .or().like(AdminOperationLog::getMethod, trimmed));
        }
        return operationLogMapper.selectPage(new Page<>(current, size), wrapper);
    }

    @Override
    public List<String> listModules() {
        // 日志表无固定枚举，模块取值直接从历史数据去重得到
        List<Map<String, Object>> rows = operationLogMapper.selectMaps(
                new QueryWrapper<AdminOperationLog>().select("DISTINCT module AS module"));
        List<String> modules = new ArrayList<>();
        for (Map<String, Object> row : rows) {
            Object value = row.get("module");
            if (value != null && StringUtils.hasText(value.toString())) {
                modules.add(value.toString());
            }
        }
        return modules;
    }

    @Override
    public int clear(LocalDateTime before, boolean all) {
        if (!all && before == null) {
            throw new BusinessException(ResultCode.BAD_REQUEST, "请指定清理截止时间，或显式传 all=true 清空全部");
        }
        LambdaQueryWrapper<AdminOperationLog> wrapper = new LambdaQueryWrapper<>();
        if (!all) {
            wrapper.lt(AdminOperationLog::getCreateTime, before);
        }
        int deleted = operationLogMapper.delete(wrapper);
        log.info("清理管理操作日志 | 模式={} | 截止={} | 删除={}", all ? "全部" : "按时间", before, deleted);
        return deleted;
    }
}
