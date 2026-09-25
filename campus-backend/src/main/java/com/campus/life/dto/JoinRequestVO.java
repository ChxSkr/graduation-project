package com.campus.life.dto;

import lombok.Data;

import java.time.LocalDateTime;

/**
 * 待社长审核的加入申请项
 */
@Data
public class JoinRequestVO {

    /** 申请学生的用户ID */
    private Long userId;

    private String userName;

    /** 学号 */
    private String studentId;

    /** 学院 */
    private String college;

    /** 申请时间（成员行创建时间） */
    private LocalDateTime applyTime;
}
