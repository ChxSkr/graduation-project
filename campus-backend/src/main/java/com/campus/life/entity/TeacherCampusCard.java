package com.campus.life.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import lombok.EqualsAndHashCode;

/**
 * 教师校园卡实体（teacher_campus_card 表）
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("teacher_campus_card")
public class TeacherCampusCard extends CampusCard {
}
