package com.campus.life.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import lombok.EqualsAndHashCode;

/**
 * 活动报名实体
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("activity_registration")
public class ActivityRegistration extends BaseEntity {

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