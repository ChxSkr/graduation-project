package com.campus.life.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.time.LocalDateTime;

/**
 * 作业实体
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("teacher_homework")
public class Homework extends BaseEntity {

    /** 课程ID */
    private Long courseId;

    /** 课程名称 */
    private String courseName;

    /** 教师ID */
    private Long teacherId;

    /** 作业标题 */
    private String title;

    /** 作业内容 */
    private String content;

    /** 作业类型：assignment-作业，paper-论文，report-报告 */
    private String type;

    /** 截止时间 */
    private LocalDateTime deadline;

    /** 附件 */
    private String attachments;

    /** 状态：published-已发布，closed-已关闭 */
    private String status;
}