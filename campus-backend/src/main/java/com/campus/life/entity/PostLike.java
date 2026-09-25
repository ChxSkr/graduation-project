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
 * 动态点赞实体基类
 *
 * <p>唯一索引 uk_post_user(post_id, user_id) 保证同一用户对同一动态只能点一次赞。
 * 两表均无 {@code deleted} 列，取消点赞走物理删除。
 */
@Data
@EqualsAndHashCode
public abstract class PostLike implements Serializable {

    @TableId(type = IdType.AUTO)
    private Long id;

    /** 动态ID */
    private Long postId;

    /** 点赞人ID */
    private Long userId;

    @TableField(fill = FieldFill.INSERT)
    private LocalDateTime createTime;
}
