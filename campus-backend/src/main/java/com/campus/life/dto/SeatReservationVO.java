package com.campus.life.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDate;
import java.time.LocalDateTime;

/**
 * 座位预约响应VO
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class SeatReservationVO {

    private Long id;

    private LocalDateTime createTime;

    private LocalDateTime updateTime;

    /** 用户ID */
    private Long userId;

    /** 座位ID */
    private Long seatId;

    /** 座位号 */
    private String seatNo;

    /** 预约日期 */
    private LocalDate date;

    /** 开始时间 */
    private LocalDateTime startTime;

    /** 结束时间 */
    private LocalDateTime endTime;

    /** 状态：reserved/checkedIn/cancelled/timeout */
    private String status;

    /** 区域名 */
    private String areaName;
}