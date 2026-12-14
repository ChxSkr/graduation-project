package com.campus.life.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import lombok.EqualsAndHashCode;

/**
 * 学生动态评论实体（student_post_comment 表）
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("student_post_comment")
public class StudentPostComment extends PostComment {
}
