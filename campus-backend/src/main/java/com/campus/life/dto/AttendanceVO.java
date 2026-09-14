package com.campus.life.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDate;
import java.time.LocalDateTime;

/**
 * 考勤响应VO
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class AttendanceVO {

    private Long id;

    private LocalDateTime createTime;

    private LocalDateTime updateTime;

    /** 用户ID */
    private Long userId;

    /** 课程ID */
    private Long courseId;

    /** 课程名称 */
    private String courseName;

    /** 教师ID */
    private Long teacherId;

    /** 考勤类型：normal/late/absent/leave */
    private String type;

    /** 签到方式：gps/qrcode/gesture */
    private String method;

    /** 签到位置 */
    private String location;

    /** 备注 */
    private String remark;

    /** 考勤日期 */
    private LocalDate date;

    /** 第几节 */
    private Integer section;

    /** 教师姓名 */
    private String teacherName;
}