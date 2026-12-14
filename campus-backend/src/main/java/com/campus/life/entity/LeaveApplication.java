package com.campus.life.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.time.LocalDate;

/**
 * 请假申请实体
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("student_leave_application")
public class LeaveApplication extends BaseEntity {

    /** 用户ID */
    private Long userId;

    /** 课程ID */
    private Long courseId;

    /** 课程名称 */
    private String courseName;

    /** 审批教师ID（辅导员） */
    private Long teacherId;

    /** 辅导员教师ID（teacher.id） */
    private Long counselorId;

    /** 课程授课教师ID（teacher.id） */
    private Long courseTeacherId;

    /** 请假类型：personal-事假，sick-病假，official-事假 */
    private String type;

    /** 请假原因 */
    private String reason;

    /** 开始日期 */
    private LocalDate startDate;

    /** 结束日期 */
    private LocalDate endDate;

    /** 请假天数 */
    private Integer duration;

    /** 附件（证明材料） */
    private String attachment;

    /** 状态：pending-待审批，approved-已通过，rejected-已驳回 */
    private String status;

    /** 审批备注 */
    private String reviewRemark;
}