package com.campus.life.dto;

import jakarta.validation.constraints.NotNull;
import lombok.Data;

/**
 * 管理员启用/禁用账号请求
 */
@Data
public class UpdateStatusRequest {

    /** 目标状态：0-禁用 1-启用 */
    @NotNull(message = "状态不能为空")
    private Integer status;
}
