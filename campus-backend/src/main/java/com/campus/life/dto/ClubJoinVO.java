package com.campus.life.dto;

import lombok.Data;

import java.time.LocalDateTime;

/**
 * 「我提交的加入申请」展示对象
 */
@Data
public class ClubJoinVO {

    /** 成员行ID */
    private Long id;

    private Long clubId;
    private String clubName;
    private String clubCategory;

    /** 我在该社团的角色：president/member */
    private String role;

    /** 申请状态：pending-待社长审核 / approved-已加入 / rejected-已驳回 / left-已退出 */
    private String status;

    /** 申请时间 */
    private LocalDateTime applyTime;

    /** 通过时间（未通过为空） */
    private LocalDateTime joinTime;
}
