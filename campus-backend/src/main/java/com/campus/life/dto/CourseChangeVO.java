package com.campus.life.dto;

import lombok.Data;

import java.time.LocalDateTime;

/**
 * 调课申请展示对象
 */
@Data
public class CourseChangeVO {

    private Long id;
    private Long teacherId;
    private String teacherName;
    private Long courseId;
    private String courseName;

    private Integer oldDayOfWeek;
    private Integer oldStartSection;
    private Integer oldEndSection;
    private String oldClassroom;

    private Integer newDayOfWeek;
    private Integer newStartSection;
    private Integer newEndSection;
    private String newClassroom;

    private String reason;
    private String status;
    private Long approverId;
    private String approverName;
    private String reviewRemark;

    private LocalDateTime createTime;
    private LocalDateTime updateTime;
}
