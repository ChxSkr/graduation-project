package com.campus.life.dto;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import lombok.Data;

/**
 * 社团创建申请审核请求（管理员）
 */
@Data
public class ClubCreationReviewRequest {

    @NotNull(message = "审核结果不能为空")
    private Boolean approved;

    @Size(max = 255, message = "审核备注过长")
    private String remark;
}
