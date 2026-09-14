package com.campus.life.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.campus.life.entity.SeatReservation;
import org.apache.ibatis.annotations.Mapper;

/**
 * 座位预约 Mapper
 */
@Mapper
public interface SeatReservationMapper extends BaseMapper<SeatReservation> {
}