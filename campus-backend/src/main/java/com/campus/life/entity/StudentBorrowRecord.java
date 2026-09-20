package com.campus.life.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import lombok.EqualsAndHashCode;

/**
 * 学生借阅记录实体（student_borrow_record 表）
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("student_borrow_record")
public class StudentBorrowRecord extends BorrowRecord {
}
