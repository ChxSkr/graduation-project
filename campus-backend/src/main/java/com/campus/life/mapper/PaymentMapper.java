package com.campus.life.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.campus.life.entity.Payment;
import org.apache.ibatis.annotations.Mapper;

/**
 * 缴费记录 Mapper
 */
@Mapper
public interface PaymentMapper extends BaseMapper<Payment> {
}