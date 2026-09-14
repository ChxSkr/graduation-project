package com.campus.life.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.time.LocalDateTime;

/**
 * 缴费响应VO
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class PaymentVO {

    private Long id;

    private LocalDateTime createTime;

    private LocalDateTime updateTime;

    /** 用户ID */
    private Long userId;

    /** 缴费类型：water/electricity/union/other */
    private String type;

    /** 缴费标题 */
    private String title;

    /** 缴费金额 */
    private BigDecimal amount;

    /** 缴费周期 */
    private String period;

    /** 状态：pending/completed/failed */
    private String status;

    /** 支付时间 */
    private LocalDateTime payTime;

    /** 用户姓名 */
    private String userName;
}