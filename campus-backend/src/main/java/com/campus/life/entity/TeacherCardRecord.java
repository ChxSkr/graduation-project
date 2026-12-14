package com.campus.life.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import lombok.EqualsAndHashCode;

/**
 * 教师校园卡消费记录实体（teacher_card_record 表）
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("teacher_card_record")
public class TeacherCardRecord extends CardRecord {
}
