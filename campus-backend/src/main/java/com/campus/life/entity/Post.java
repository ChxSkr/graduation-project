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
 * 校园广场动态实体基类
 *
 * <p>student_post / teacher_post 两套表字段完全一致，由子类指定具体表名。
 *
 * <p><b>注意</b>：这两张表没有 {@code deleted} 列（见 split_users_v3.sql 2.20 / 3.16），
 * 因此<b>不继承 BaseEntity</b>，也不走 MyBatis-Plus 逻辑删除，删除即物理删除。
 */
@Data
@EqualsAndHashCode
public abstract class Post implements Serializable {

    @TableId(type = IdType.AUTO)
    private Long id;

    /** 发布人ID（学生ID / 教师ID） */
    private Long userId;

    /** 动态内容 */
    private String content;

    /** 图片URL，逗号分隔 */
    private String images;

    /** 视频URL */
    private String videoUrl;

    /** 话题 */
    private String topic;

    /** 是否匿名发布：0-实名 1-匿名 */
    private Integer anonymous;

    /** 点赞数 */
    private Integer likeCount;

    /** 评论数 */
    private Integer commentCount;

    /** 状态：0-隐藏 1-正常 */
    private Integer status;

    @TableField(fill = FieldFill.INSERT)
    private LocalDateTime createTime;

    @TableField(fill = FieldFill.INSERT_UPDATE)
    private LocalDateTime updateTime;
}
