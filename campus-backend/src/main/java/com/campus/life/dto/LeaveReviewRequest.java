package com.campus.life.dto;

import jakarta.validation.constraints.NotNull;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * 请假审批请求
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class LeaveReviewRequest {

    /** 是否通过 */
    @NotNull(message = "审批结果不能为空")
    private Boolean approved;

    /** 审批备注 */
    private String remark;
}