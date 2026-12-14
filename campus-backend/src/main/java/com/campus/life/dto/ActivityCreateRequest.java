package com.campus.life.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

/**
 * 创建活动请求
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class ActivityCreateRequest {

    /** 活动标题 */
    @NotBlank(message = "活动标题不能为空")
    private String title;

    /** 活动描述 */
    @NotBlank(message = "活动描述不能为空")
    private String description;

    /** 活动地点 */
    @NotBlank(message = "活动地点不能为空")
    private String location;

    /** 开始时间 */
    @NotNull(message = "开始时间不能为空")
    private LocalDateTime startTime;

    /** 结束时间 */
    @NotNull(message = "结束时间不能为空")
    private LocalDateTime endTime;

    /** 最大参与人数 */
    @NotNull(message = "最大参与人数不能为空")
    private Integer maxParticipants;

    /** 报名截止时间 */
    @NotNull(message = "报名截止时间不能为空")
    private LocalDateTime registrationDeadline;
}