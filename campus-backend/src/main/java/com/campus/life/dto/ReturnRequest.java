package com.campus.life.dto;

import jakarta.validation.constraints.NotNull;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * 归还请求
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class ReturnRequest {

    /** 借阅ID */
    @NotNull(message = "借阅ID不能为空")
    private Long borrowId;
}