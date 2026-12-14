package com.campus.life.entity;

import lombok.Data;
import lombok.EqualsAndHashCode;

import java.time.LocalDateTime;

/**
 * 社团成员实体基类
 * student / teacher 两套社团成员表字段一致，由子类指定具体表名
 * <p>
 * 状态口径：pending-待社长审核 / approved-已加入 / rejected-社长驳回 / left-已退出。
 * 退出与驳回只改状态、不做逻辑删除：uk_club_user(club_id, user_id) 不含 deleted，
 * 若逻辑删除该行，同一用户将永远无法再次申请该社团。
 */
@Data
@EqualsAndHashCode(callSuper = true)
public abstract class ClubMember extends BaseEntity {

    /** 社团ID */
    private Long clubId;

    /** 用户ID */
    private Long userId;

    /** 角色：president-社长 / member-成员 */
    private String role;

    /** 加入时间（审核通过时写入） */
    private LocalDateTime joinTime;

    /** 状态：pending/approved/rejected/left */
    private String status;
}
