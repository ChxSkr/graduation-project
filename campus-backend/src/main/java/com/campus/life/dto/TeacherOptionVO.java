package com.campus.life.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * 指导老师候选项VO（创建社团时选择指导教师用）
 * 仅暴露展示所需字段，不含手机号/邮箱等联系方式。
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class TeacherOptionVO {

    private Long id;

    /** 工号 */
    private String employeeId;

    private String name;

    /** 学院 */
    private String college;

    /** 职称 */
    private String title;
}
