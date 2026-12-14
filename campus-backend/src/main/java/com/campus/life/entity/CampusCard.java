package com.campus.life.entity;

import lombok.Data;
import lombok.EqualsAndHashCode;

import java.math.BigDecimal;

/**
 * 校园卡实体基类
 * student / teacher 两套校园卡表字段一致，由子类指定具体表名
 */
@Data
@EqualsAndHashCode(callSuper = true)
public abstract class CampusCard extends BaseEntity {

    /** 用户ID */
    private Long userId;

    /** 卡号 */
    private String cardNo;

    /** 余额 */
    private BigDecimal balance;

    /** 持卡人姓名 */
    private String userName;

    /** 状态：normal/frozen/lost */
    private String status;
}
