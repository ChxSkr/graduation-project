package com.campus.life.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import lombok.EqualsAndHashCode;

/**
 * 学生校园广场动态实体（student_post 表）
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("student_post")
public class StudentPost extends Post {
}
