package com.campus.life.service;

import com.campus.life.common.BusinessException;
import com.campus.life.common.IdentityUser;
import com.campus.life.common.ResultCode;
import com.campus.life.common.UserType;
import com.campus.life.utils.UserContext;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Component;

/**
 * 管理员权限守卫
 * JwtInterceptor 只保证「已登录」，角色校验需显式进行；
 * 管理端 Controller/Service 统一经此校验，避免各处重复实现。
 */
@Component
@RequiredArgsConstructor
public class AdminGuard {

    private final IdentityService identityService;

    /**
     * 校验当前登录用户为管理员，否则抛出业务异常
     */
    public void check() {
        Long userId = UserContext.getUserId();
        if (userId == null) {
            throw new BusinessException(ResultCode.UNAUTHORIZED);
        }
        IdentityUser user = identityService.findById(userId, UserContext.getUserTypeEnum());
        if (user == null || user.getUserType() != UserType.ADMIN) {
            throw new BusinessException(ResultCode.NOT_ADMIN);
        }
    }

    /**
     * 当前操作管理员名称（用于公告作者等默认值）
     */
    public String currentAdminName() {
        String name = UserContext.getName();
        return name == null || name.isBlank() ? "管理员" : name;
    }
}
