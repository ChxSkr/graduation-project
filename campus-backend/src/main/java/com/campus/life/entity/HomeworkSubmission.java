package com.campus.life.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.math.BigDecimal;
import java.time.LocalDateTime;

/**
 * 作业提交记录实体
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("student_homework_submission")
public class HomeworkSubmission extends BaseEntity {

    /** 作业ID */
    private Long homeworkId;

    /** 用户ID */
    private Long userId;

    /** 提交内容 */
    private String content;

    /** 附件 */
    private String attachments;

    /** 成绩 */
    private BigDecimal score;

    /** 教师评语 */
    private String comment;

    /** 提交时间 */
    private LocalDateTime submitTime;

    /** 批改时间 */
    private LocalDateTime gradeTime;

    /** 状态：submitted-已提交，graded-已批改，late-迟交 */
    private String status;
}