package com.campus.life.dto;

import lombok.Data;

/**
 * 登录响应
 */
@Data
public class LoginResponse {

    private String token;
    private String tokenPrefix;
    private Long expiresIn;
    private UserInfoVO userInfo;

    /** 是否需要修改初始密码（首次登录，管理员导入/重置密码后为 true） */
    private Boolean mustChangePassword;

    public static LoginResponse of(String token, String prefix, Long expiresIn, UserInfoVO userInfo,
                                   Boolean mustChangePassword) {
        LoginResponse resp = new LoginResponse();
        resp.token = token;
        resp.tokenPrefix = prefix;
        resp.expiresIn = expiresIn;
        resp.userInfo = userInfo;
        resp.mustChangePassword = mustChangePassword;
        return resp;
    }
}
