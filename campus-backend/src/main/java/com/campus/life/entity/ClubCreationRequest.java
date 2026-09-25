package com.campus.life.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import lombok.EqualsAndHashCode;

/**
 * 社团创建申请实体（club_creation_request 表）
 * 学生提交拟成立社团的信息与指导教师，由管理员审核；
 * 审核通过后写入 club（申请人即社长）并自动生成社长成员行。
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("club_creation_request")
public class ClubCreationRequest extends BaseEntity {

    /** 申请人ID（student.id） */
    private Long applicantId;

    /** 拟成立社团名称 */
    private String clubName;

    /** 社团类别 */
    private String category;

    /** 社团简介 */
    private String description;

    /** 社团Logo */
    private String logo;

    /** 指导教师ID（teacher.id） */
    private Long teacherId;

    /** 指导教师姓名（冗余，便于列表展示） */
    private String teacherName;

    /** 申请理由 */
    private String reason;

    /** 状态：pending-待审核 / approved-已通过 / rejected-已驳回 */
    private String status;

    /** 审核人ID（admin.id） */
    private Long reviewerId;

    /** 审核备注 */
    private String reviewRemark;

    /** 通过后成立的社团ID（club.id） */
    private Long createdClubId;
}
