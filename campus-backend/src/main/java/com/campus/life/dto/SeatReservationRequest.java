package com.campus.life.dto;

import jakarta.validation.constraints.NotNull;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDate;
import java.time.LocalDateTime;

/**
 * 座位预约请求
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class SeatReservationRequest {

    /** 座位ID */
    @NotNull(message = "座位ID不能为空")
    private Long seatId;

    /** 日期 */
    @NotNull(message = "日期不能为空")
    private LocalDate date;

    /** 开始时间 */
    @NotNull(message = "开始时间不能为空")
    private LocalDateTime startTime;

    /** 结束时间 */
    @NotNull(message = "结束时间不能为空")
    private LocalDateTime endTime;
}