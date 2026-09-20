package com.campus.life.entity;

import lombok.Data;
import lombok.EqualsAndHashCode;

/**
 * 活动报名实体基类
 * student / teacher 两套活动报名表字段一致，由子类指定具体表名
 */
@Data
@EqualsAndHashCode(callSuper = true)
public abstract class ActivityRegistration extends BaseEntity {

    /** 活动ID */
    private Long activityId;

    /** 用户ID */
    private Long userId;

    /** 用户名称 */
    private String userName;

    /** 学号 */
    private String studentId;

    /** 状态：registered-已报名/checkedIn-已签到/cancelled-已取消 */
    private String status;

    /** 门票核销码 */
    private String ticketCode;
}
