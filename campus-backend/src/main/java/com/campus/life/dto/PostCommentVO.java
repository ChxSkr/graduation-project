package com.campus.life.dto;

import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

/**
 * 动态评论响应 VO
 */
@Data
@NoArgsConstructor
public class PostCommentVO {

    private Long id;

    private Long postId;

    private Long userId;

    /** 评论人身份：STUDENT / TEACHER */
    private String userType;

    /** 评论人昵称 */
    private String nickname;

    /** 评论人头像（相对地址） */
    private String avatar;

    private String content;

    private Long parentId;

    /** 是否当前登录用户自己发布 */
    private Boolean mine = false;

    private LocalDateTime createTime;
}
