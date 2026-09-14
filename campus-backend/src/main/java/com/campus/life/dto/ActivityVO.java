package com.campus.life.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

/**
 * 活动响应VO
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class ActivityVO {

    private Long id;

    private LocalDateTime createTime;

    private LocalDateTime updateTime;

    /** 组织者ID */
    private Long organizerId;

    /** 活动标题 */
    private String title;

    /** 封面图URL */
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
    private Integer maxParticipants;

    /** 当前参与人数 */
    private Integer currentParticipants;

    /** 状态：registration/open/ended/cancelled */
    private String status;

    /** 报名截止时间 */
    private LocalDateTime registrationDeadline;

    /** 组织者姓名 */
    private String organizerName;

    /** 报名数 */
    private Integer participantCount;
}