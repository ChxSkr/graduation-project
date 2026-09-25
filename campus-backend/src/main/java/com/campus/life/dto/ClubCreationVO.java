package com.campus.life.dto;

import lombok.Data;

import java.time.LocalDateTime;

/**
 * 社团创建申请展示对象
 */
@Data
public class ClubCreationVO {

    private Long id;
    private Long applicantId;
    private String applicantName;

    private String clubName;
    private String category;
    private String description;
    private String logo;

    private Long teacherId;
    private String teacherName;

    private String reason;

    /** 状态：pending/approved/rejected */
    private String status;

    private Long reviewerId;
    private String reviewerName;
    private String reviewRemark;

    /** 审核通过后成立的社团ID */
    private Long createdClubId;

    private LocalDateTime createTime;
    private LocalDateTime updateTime;
}
