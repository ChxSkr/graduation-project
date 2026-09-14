package com.campus.life.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;

/**
 * 创建缴费请求
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class PaymentCreateRequest {

    /** 缴费类型：water/electricity/union/other */
    @NotBlank(message = "缴费类型不能为空")
    private String type;

    /** 缴费标题 */
    @NotBlank(message = "缴费标题不能为空")
    private String title;

    /** 缴费金额 */
    @NotNull(message = "缴费金额不能为空")
    private BigDecimal amount;

    /** 缴费周期 */
    @NotBlank(message = "缴费周期不能为空")
    private String period;
}