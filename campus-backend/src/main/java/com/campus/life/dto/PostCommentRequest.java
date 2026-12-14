package com.campus.life.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import lombok.Data;

/**
 * 动态评论请求
 */
@Data
public class PostCommentRequest {

    @NotBlank(message = "评论内容不能为空")
    @Size(max = 200, message = "评论内容不能超过 200 字")
    private String content;

    /** 父评论ID（选填，为空表示一级评论） */
    private Long parentId;
}
