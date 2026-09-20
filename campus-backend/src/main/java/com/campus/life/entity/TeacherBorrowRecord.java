package com.campus.life.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import lombok.EqualsAndHashCode;

/**
 * 教师借阅记录实体（teacher_borrow_record 表）
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("teacher_borrow_record")
public class TeacherBorrowRecord extends BorrowRecord {
}
