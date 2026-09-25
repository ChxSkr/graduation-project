package com.campus.life.entity;

import com.baomidou.mybatisplus.annotation.FieldFill;
import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableId;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.io.Serializable;
import java.time.LocalDateTime;

/**
 * 动态评论实体基类
 *
 * <p>student_post_comment / teacher_post_comment 字段一致；两表均无 {@code deleted} 列，
 * 因此同样不继承 BaseEntity。
 */
@Data
@EqualsAndHashCode
public abstract class PostComment implements Serializable {

    @TableId(type = IdType.AUTO)
    private Long id;

    /** 动态ID */
    private Long postId;

    /** 评论人ID */
    private Long userId;

    /** 评论内容 */
    private String content;

    /** 父评论ID（为空表示一级评论） */
    private Long parentId;

    @TableField(fill = FieldFill.INSERT)
    private LocalDateTime createTime;
}
