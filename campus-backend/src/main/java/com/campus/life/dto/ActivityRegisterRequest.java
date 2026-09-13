package com.campus.life.dto;

import jakarta.validation.constraints.NotNull;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * 活动报名请求
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class ActivityRegisterRequest {

    /** 活动ID */
    @NotNull(message = "活动ID不能为空")
    private Long activityId;
}