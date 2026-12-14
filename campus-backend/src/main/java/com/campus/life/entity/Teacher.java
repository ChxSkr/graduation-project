package com.campus.life.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import lombok.EqualsAndHashCode;

/**
 * 教师实体（teacher 表）
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("teacher")
public class Teacher extends IdentityBase {

    /** 工号 */
    private String employeeId;

    /** 学院 */
    private String college;

    /** 职称 */
    private String title;

    /** 是否辅导员：0-否 1-是 */
    private Integer isCounselor;
}
