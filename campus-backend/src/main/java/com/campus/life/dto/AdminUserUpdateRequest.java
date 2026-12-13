package com.campus.life.dto;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.Size;
import lombok.Data;

/**
 * 管理员编辑用户资料请求
 * 仅允许修改资料类字段，账号（学号/工号/管理账号）与密码不在本接口范围内：
 * 密码走「重置密码」接口，账号为身份标识不可变更。
 */
@Data
public class AdminUserUpdateRequest {

    @Size(max = 32, message = "姓名长度不能超过32位")
    private String name;

    /** 学院（仅学生/教师有意义） */
    private String college;

    /** 专业（仅学生有意义） */
    private String major;

    /** 年级（仅学生有意义） */
    private String grade;

    /** 职称（仅教师有意义） */
    private String title;

    /** 是否辅导员：0-否 1-是（仅教师有意义） */
    private Integer isCounselor;

    private String phone;

    @Email(message = "邮箱格式不正确")
    private String email;
}
