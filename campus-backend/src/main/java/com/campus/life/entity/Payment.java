package com.campus.life.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.math.BigDecimal;
import java.time.LocalDateTime;

/**
 * 缴费记录实体
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("payment")
public class Payment extends BaseEntity {

    /** 用户ID */
    private Long userId;

    /** 缴费类型：water-水费/electricity-电费/union-党费/other-其他 */
    private String type;

    /** 缴费标题 */
    private String title;

    /** 缴费金额 */
    private BigDecimal amount;

    /** 缴费周期 */
    private String period;

    /** 状态：pending-待缴费/completed-已缴费/failed-缴费失败 */
    private String status;

    /** 支付时间 */
    private LocalDateTime payTime;
}