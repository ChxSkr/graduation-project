package com.campus.life.common;

import lombok.Getter;

/**
 * 用户类型（身份表完全隔离拆分后的角色标识）
 * STUDENT - 学生（student 表）
 * TEACHER - 教师（teacher 表）
 * ADMIN   - 管理员（admin 表）
 */
@Getter
public enum UserType {

    STUDENT("STUDENT", "学生"),
    TEACHER("TEACHER", "教师"),
    ADMIN("ADMIN", "管理员");

    private final String code;
    private final String label;

    UserType(String code, String label) {
        this.code = code;
        this.label = label;
    }

    /**
     * 解析用户类型，忽略大小写与首尾空白；非法值返回 null
     */
    public static UserType from(String value) {
        if (value == null) {
            return null;
        }
        String trimmed = value.trim();
        for (UserType type : values()) {
            if (type.code.equalsIgnoreCase(trimmed)) {
                return type;
            }
        }
        return null;
    }

    public static String codeOf(UserType type) {
        return type == null ? null : type.code;
    }
}
