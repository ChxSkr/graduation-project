package com.campus.life.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import lombok.EqualsAndHashCode;

/**
 * 学生动态点赞实体（student_post_like 表）
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("student_post_like")
public class StudentPostLike extends PostLike {
}
