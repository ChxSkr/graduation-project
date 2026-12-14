package com.campus.life.common;

import lombok.Data;

import java.time.LocalDateTime;

/**
 * 统一身份模型
 * student / teacher / admin 三表拆分后，对上层暴露的统一投影，
 * 避免业务代码直接依赖具体的身份实体与 Mapper。
 */
@Data
public class IdentityUser {

    private Long id;

    /** 身份类型：STUDENT / TEACHER / ADMIN */
    private UserType userType;

    /** 登录账号：学生为学号、教师为工号、管理员为管理账号 */
    private String account;

    /** 学号（仅学生有值，供前端展示） */
    private String studentId;

    private String name;
    private String college;
    private String major;
    private String grade;
    private String title;

    /** 是否辅导员：0-否 1-是（仅教师有效） */
    private Integer isCounselor;

    private String avatar;
    private String phone;
    private String email;

    /** 账号状态：0-禁用 1-正常 */
    private Integer status;

    /** 首次登录需修改密码：0-否 1-是 */
    private Integer mustChangePwd;

    private LocalDateTime createTime;

    /** 密码哈希（仅内部认证使用，不得对外输出） */
    private String passwordHash;
}
