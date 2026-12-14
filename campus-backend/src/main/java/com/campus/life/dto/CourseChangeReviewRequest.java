package com.campus.life.dto;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import lombok.Data;

/**
 * 调课审批请求（管理员）
 */
@Data
public class CourseChangeReviewRequest {

    @NotNull(message = "审批结果不能为空")
    private Boolean approved;

    @Size(max = 255, message = "审批备注过长")
    private String remark;
}
