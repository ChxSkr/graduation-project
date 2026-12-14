package com.campus.life.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import lombok.EqualsAndHashCode;

/**
 * 管理员实体（admin 表）
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("admin")
public class Admin extends IdentityBase {

    /** 管理账号 */
    private String account;
}
