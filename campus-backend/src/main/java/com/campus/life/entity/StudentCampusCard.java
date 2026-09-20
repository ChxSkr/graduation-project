package com.campus.life.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import lombok.EqualsAndHashCode;

/**
 * 学生校园卡实体（student_campus_card 表）
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("student_campus_card")
public class StudentCampusCard extends CampusCard {
}
