package com.campus.life.dto;

import jakarta.validation.constraints.NotNull;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDate;

/**
 * 座位查询请求
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class SeatQueryRequest {

    /** 楼层 */
    @NotNull(message = "楼层不能为空")
    private Integer floor;

    /** 日期 */
    @NotNull(message = "日期不能为空")
    private LocalDate date;
}