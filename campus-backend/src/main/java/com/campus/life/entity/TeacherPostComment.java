package com.campus.life.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import lombok.EqualsAndHashCode;

/**
 * 教师动态评论实体（teacher_post_comment 表）
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("teacher_post_comment")
public class TeacherPostComment extends PostComment {
}
