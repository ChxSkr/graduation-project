package com.campus.life.entity;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.math.BigDecimal;
import java.time.LocalDateTime;

/**
 * 活动实体
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("activity")
public class Activity extends BaseEntity {

    /** 组织者ID */
    private Long organizerId;

    /** 组织者名称 */
    @TableField(exist = false)
    private String organizerName;

    /** 组织者类型：club/user */
    @TableField("organizer_type")
    private String organizerType;

    /** 活动标题 */
    private String title;

    /** 封面图URL */
    @TableField("cover_image")
    private String cover;

    /** 活动描述 */
    private String description;

    /** 活动地点 */
    private String location;

    /** 开始时间 */
    private LocalDateTime startTime;

    /** 结束时间 */
    private LocalDateTime endTime;

    /** 最大参与人数 */
    @TableField("max_participants")
    private Integer maxParticipants;

    /** 当前参与人数 */
    @TableField("current_participants")
    private Integer currentParticipants;

    /** 学分 */
    private BigDecimal credit;

    /** 状态 */
    private String status;
}