package com.campus.life.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.time.LocalDate;

/**
 * 考勤记录实体
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("student_attendance")
public class Attendance extends BaseEntity {

    /** 用户ID */
    private Long userId;

    /** 课程ID */
    private Long courseId;

    /** 课程名称 */
    private String courseName;

    /** 教师ID */
    private Long teacherId;

    /** 考勤类型：normal-正常，late-迟到，absent-缺勤，leave-请假 */
    private String type;

    /** 签到方式：gps-定位，qrcode-二维码，gesture-手势 */
    private String method;

    /** 签到位置 */
    private String location;

    /** 备注 */
    private String remark;

    /** 考勤日期 */
    private LocalDate date;

    /** 第几节 */
    private Integer section;
}