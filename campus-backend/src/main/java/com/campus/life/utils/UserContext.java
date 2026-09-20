package com.campus.life.utils;

import com.campus.life.common.UserType;

/**
 * 用户上下文（基于 ThreadLocal）
 * 用于在拦截器中存储当前登录用户信息，供后续业务使用
 */
public class UserContext {

    private static final ThreadLocal<Long> USER_ID = new ThreadLocal<>();
    private static final ThreadLocal<String> ACCOUNT = new ThreadLocal<>();
    private static final ThreadLocal<String> NAME = new ThreadLocal<>();
    private static final ThreadLocal<String> USER_TYPE = new ThreadLocal<>();

    public static void setUserId(Long userId) {
        USER_ID.set(userId);
    }

    public static Long getUserId() {
        return USER_ID.get();
    }

    public static void setAccount(String account) {
        ACCOUNT.set(account);
    }

    public static String getAccount() {
        return ACCOUNT.get();
    }

    public static void setName(String name) {
        NAME.set(name);
    }

    public static String getName() {
        return NAME.get();
    }

    public static void setUserType(String userType) {
        USER_TYPE.set(userType);
    }

    public static String getUserType() {
        return USER_TYPE.get();
    }

    /**
     * 当前登录用户类型（非法或未登录返回 null）
     */
    public static UserType getUserTypeEnum() {
        return UserType.from(USER_TYPE.get());
    }

    public static void clear() {
        USER_ID.remove();
        ACCOUNT.remove();
        NAME.remove();
        USER_TYPE.remove();
    }
}
