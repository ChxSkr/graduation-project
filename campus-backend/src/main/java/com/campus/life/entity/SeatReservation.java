package com.campus.life.entity;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.time.LocalDate;
import java.time.LocalDateTime;

/**
 * 座位预约记录实体
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("seat_reservation")
public class SeatReservation extends BaseEntity {

    /** 用户ID */
    private Long userId;

    /** 座位ID */
    private Long seatId;

    /** 预约日期 */
    @TableField("reserve_date")
    private LocalDate date;

    /** 开始时间 */
    @TableField("start_time")
    private LocalDateTime startTime;

    /** 结束时间 */
    @TableField("end_time")
    private LocalDateTime endTime;

    /** 状态：reserved/checkedIn/cancelled/timeout */
    private String status;

    /** 签到时间 */
    @TableField("check_in_time")
    private LocalDateTime checkInTime;

    /** 签退时间 */
    @TableField("check_out_time")
    private LocalDateTime checkOutTime;
}
