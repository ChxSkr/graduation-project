package com.campus.life.dto;

import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.NotNull;
import lombok.Data;

import java.util.List;

/**
 * 批量启用/禁用账号请求
 * 三张身份表主键各自自增会撞号，批量操作必须显式指定 userType 以消歧。
 */
@Data
public class BatchStatusRequest {

    /** 身份类型：STUDENT / TEACHER / ADMIN（必填，避免跨表撞号误操作） */
    private String userType;

    /** 待操作的用户主键集合（同一身份表内） */
    @NotEmpty(message = "请至少选择一个账号")
    private List<Long> ids;

    /** 目标状态：0-禁用 1-正常 */
    @NotNull(message = "状态值不能为空")
    private Integer status;
}
