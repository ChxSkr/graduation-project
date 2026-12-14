package com.campus.life.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import lombok.EqualsAndHashCode;

/**
 * 学生校园卡消费记录实体（student_card_record 表）
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("student_card_record")
public class StudentCardRecord extends CardRecord {
}
