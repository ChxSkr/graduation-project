package com.campus.life.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDate;

/**
 * 请假申请请求
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class LeaveApplyRequest {

    /** 课程ID */
    @NotNull(message = "课程ID不能为空")
    private Long courseId;

    /** 课程名称 */
    @NotBlank(message = "课程名称不能为空")
    private String courseName;

    /** 请假类型：personal/sick/official */
    @NotBlank(message = "请假类型不能为空")
    private String type;

    /** 请假原因 */
    @NotBlank(message = "请假原因不能为空")
    private String reason;

    /** 开始日期 */
    @NotNull(message = "开始日期不能为空")
    private LocalDate startDate;

    /** 结束日期 */
    @NotNull(message = "结束日期不能为空")
    private LocalDate endDate;

    /** 请假天数 */
    @NotNull(message = "请假天数不能为空")
    private Integer duration;
}