package com.campus.life.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import lombok.EqualsAndHashCode;

/**
 * 学生座位预约记录实体（student_seat_reservation 表）
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("student_seat_reservation")
public class StudentSeatReservation extends SeatReservation {
}
