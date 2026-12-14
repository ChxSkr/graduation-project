package com.campus.life.dto;

import jakarta.validation.constraints.NotNull;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * 作业响应VO
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class HomeworkVO {

    private Long id;

    private java.time.LocalDateTime createTime;

    private java.time.LocalDateTime updateTime;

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

    /** 作业类型：assignment/paper/report */
    private String type;

    /** 截止时间 */
    private java.time.LocalDateTime deadline;

    /** 附件 */
    private String attachments;

    /** 状态：published/closed */
    private String status;

    /** 教师姓名 */
    private String teacherName;

    /** 提交数 */
    private Integer submissionCount;
}