package com.campus.life.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * 考勤请求
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class AttendanceRequest {

    /** 课程ID */
    @NotNull(message = "课程ID不能为空")
    private Long courseId;

    /** 课程名称 */
    @NotBlank(message = "课程名称不能为空")
    private String courseName;

    /** 考勤类型：normal/late/absent/leave */
    @NotBlank(message = "考勤类型不能为空")
    private String type;

    /** 签到方式：gps/qrcode/gesture */
    @NotBlank(message = "签到方式不能为空")
    private String method;

    /** 签到位置 */
    private String location;
}