package com.campus.life.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import lombok.EqualsAndHashCode;

/**
 * 教师失物招领实体（teacher_lost_found 表）
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("teacher_lost_found")
public class TeacherLostFound extends LostFound {
}
