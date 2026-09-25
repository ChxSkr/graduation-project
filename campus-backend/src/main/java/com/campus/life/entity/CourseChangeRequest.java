package com.campus.life.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import lombok.EqualsAndHashCode;

/**
 * 调课申请实体（course_change_request 表）
 * 教师对授课课表（teacher_course）提出更改「上课时间 / 上课地点」的申请，由管理员审批；
 * 审批通过后同步更新教师课表与同一课程的班级学生课表。
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("course_change_request")
public class CourseChangeRequest extends BaseEntity {

    /** 申请教师ID */
    private Long teacherId;

    /** 授课课表ID（teacher_course.id） */
    private Long courseId;

    /** 课程名称（冗余，便于审批列表展示） */
    private String courseName;

    /** 原星期几：1-7 */
    private Integer oldDayOfWeek;

    /** 原开始节次：1-12 */
    private Integer oldStartSection;

    /** 原结束节次：1-12 */
    private Integer oldEndSection;

    /** 原教室 */
    private String oldClassroom;

    /** 新星期几：1-7 */
    private Integer newDayOfWeek;

    /** 新开始节次：1-12 */
    private Integer newStartSection;

    /** 新结束节次：1-12 */
    private Integer newEndSection;

    /** 新教室 */
    private String newClassroom;

    /** 申请理由 */
    private String reason;

    /** 状态：pending-待审批，approved-已通过，rejected-已驳回 */
    private String status;

    /** 审批人ID（管理员） */
    private Long approverId;

    /** 审批备注 */
    private String reviewRemark;
}
