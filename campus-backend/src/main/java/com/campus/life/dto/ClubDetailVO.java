package com.campus.life.dto;

import lombok.Data;

/**
 * 社团详情VO
 * 在社团基础信息之外，附带「当前登录用户与该社团的关系状态」，供前端决定按钮文案。
 */
@Data
public class ClubDetailVO {

    private Long id;
    private String name;
    private String logo;
    private String category;
    private String description;

    private Integer status;
    private Integer memberCount;

    /** 社长ID */
    private Long presidentId;
    /** 社长姓名 */
    private String presidentName;

    /** 指导教师ID */
    private Long teacherId;
    /** 指导教师姓名 */
    private String teacherName;

    /**
     * 当前用户在该社团的成员状态：
     * null-未加入 / pending-待社长审核 / approved-已加入 / rejected-已驳回 / left-已退出
     */
    private String joinedStatus;
}
