package com.campus.life.dto;

import jakarta.validation.constraints.NotNull;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * 借阅请求
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class BorrowRequest {

    /** 图书ID */
    @NotNull(message = "图书ID不能为空")
    private Long bookId;
}