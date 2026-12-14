package com.campus.life.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.campus.life.entity.Attendance;
import org.apache.ibatis.annotations.Mapper;

/**
 * 考勤记录 Mapper
 */
@Mapper
public interface AttendanceMapper extends BaseMapper<Attendance> {
}