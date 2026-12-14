package com.campus.life.dto;

import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

/**
 * 管理端动态评论 VO
 *
 * <p>与 {@link PostCommentVO} 的差异同 {@link AdminPostVO}：不做匿名脱敏，
 * 额外下发评论人账号（学号 / 工号）与真实姓名，供管理员追溯。
 */
@Data
@NoArgsConstructor
public class AdminPostCommentVO {

    private Long id;

    private Long userId;

    /** 评论人身份：STUDENT / TEACHER */
    private String userType;

    /** 评论人账号：学号 / 工号 */
    private String authorAccount;

    /** 评论人真实姓名 */
    private String authorName;

    /** 评论人头像（相对地址） */
    private String authorAvatar;

    private String content;

    private LocalDateTime createTime;
}
