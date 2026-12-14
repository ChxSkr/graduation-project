package com.campus.life.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.campus.life.entity.HealthDailyRecord;
import org.apache.ibatis.annotations.Mapper;

/**
 * 每日健康生活数据 Mapper
 */
@Mapper
public interface HealthDailyRecordMapper extends BaseMapper<HealthDailyRecord> {
}
