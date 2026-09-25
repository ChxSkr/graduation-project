package com.campus.life.dto;

import jakarta.validation.constraints.*;
import lombok.Data;

/**
 * 调课申请请求（教师提交，仅涉及上课时间与上课地点）
 */
@Data
public class CourseChangeApplyRequest {

    @NotNull(message = "课程ID不能为空")
    private Long courseId;

    /** 新星期几：1-7，不修改可留空 */
    @Min(value = 1, message = "星期取值1-7")
    @Max(value = 7, message = "星期取值1-7")
    private Integer newDayOfWeek;

    /** 新开始节次：1-12，不修改可留空 */
    @Min(value = 1, message = "节次取值1-12")
    @Max(value = 12, message = "节次取值1-12")
    private Integer newStartSection;

    /** 新结束节次：1-12，不修改可留空 */
    @Min(value = 1, message = "节次取值1-12")
    @Max(value = 12, message = "节次取值1-12")
    private Integer newEndSection;

    /** 新教室，不修改可留空 */
    @Size(max = 100, message = "教室名称过长")
    private String newClassroom;

    @NotBlank(message = "申请理由不能为空")
    @Size(max = 255, message = "申请理由过长")
    private String reason;
}
