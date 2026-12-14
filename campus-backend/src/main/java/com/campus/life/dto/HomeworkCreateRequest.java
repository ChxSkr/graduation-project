package com.campus.life.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

/**
 * 创建作业请求
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class HomeworkCreateRequest {

    /** 课程ID */
    @NotNull(message = "课程ID不能为空")
    private Long courseId;

    /** 课程名称 */
    @NotBlank(message = "课程名称不能为空")
    private String courseName;

    /** 作业标题 */
    @NotBlank(message = "作业标题不能为空")
    private String title;

    /** 作业内容 */
    @NotBlank(message = "作业内容不能为空")
    private String content;

    /** 作业类型：assignment/paper/report */
    @NotBlank(message = "作业类型不能为空")
    private String type;

    /** 截止时间 */
    @NotNull(message = "截止时间不能为空")
    private LocalDateTime deadline;
}