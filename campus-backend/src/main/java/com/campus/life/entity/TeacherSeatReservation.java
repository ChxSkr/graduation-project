package com.campus.life.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import lombok.EqualsAndHashCode;

/**
 * 教师座位预约记录实体（teacher_seat_reservation 表）
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("teacher_seat_reservation")
public class TeacherSeatReservation extends SeatReservation {
}
