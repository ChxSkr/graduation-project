package com.campus.life.entity;

import com.fasterxml.jackson.annotation.JsonIgnore;
import lombok.Data;
import lombok.EqualsAndHashCode;

/**
 * 身份实体基类
 * student / teacher / admin 三张身份表的共有字段抽象
 */
@Data
@EqualsAndHashCode(callSuper = true)
public abstract class IdentityBase extends BaseEntity {

    /** 密码（BCrypt 加密） */
    @JsonIgnore
    private String password;

    /** 姓名 */
    private String name;

    /** 头像URL */
    private String avatar;

    /** 手机号 */
    private String phone;

    /** 邮箱 */
    private String email;

    /** 账号状态：0-禁用 1-正常 */
    private Integer status;

    /** 首次登录需修改密码：0-否 1-是 */
    private Integer mustChangePwd;
}
