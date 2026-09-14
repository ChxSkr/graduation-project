package com.campus.life.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.time.LocalDate;

/**
 * 社团成员实体
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("club_member")
public class ClubMember extends BaseEntity {

    /** 社团ID */
    private Long clubId;

    /** 用户ID */
    private Long userId;

    /** 用户名称 */
    private String userName;

    /** 角色：member-成员/officer-干事/president-社长 */
    private String role;

    /** 加入日期 */
    private LocalDate joinDate;

    /** 状态：active-活跃/inactive-不活跃 */
    private String status;
}