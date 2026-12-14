package com.campus.life.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDate;
import java.time.LocalDateTime;

/**
 * 请假响应VO
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class LeaveVO {

    private Long id;

    private LocalDateTime createTime;

    private LocalDateTime updateTime;

    /** 用户ID */
    private Long userId;

    /** 课程ID */
    private Long courseId;

    /** 课程名称 */
    private String courseName;

    /** 审批教师ID（辅导员） */
    private Long teacherId;

    /** 辅导员教师ID */
    private Long counselorId;

    /** 课程授课教师ID（只读同步对象） */
    private Long courseTeacherId;

    /** 请假类型：personal/sick/official */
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

    /** 状态：pending/approved/rejected */
    private String status;

    /** 审批备注 */
    private String reviewRemark;

    /** 用户姓名 */
    private String userName;
}