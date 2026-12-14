package com.campus.life.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import lombok.EqualsAndHashCode;

/**
 * 教师校园广场动态实体（teacher_post 表）
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("teacher_post")
public class TeacherPost extends Post {
}
