package com.campus.life.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import lombok.EqualsAndHashCode;

/**
 * 教师动态点赞实体（teacher_post_like 表）
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("teacher_post_like")
public class TeacherPostLike extends PostLike {
}
