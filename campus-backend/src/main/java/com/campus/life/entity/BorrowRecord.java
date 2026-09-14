package com.campus.life.entity;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.time.LocalDateTime;

/**
 * 借阅记录实体
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("borrow_record")
public class BorrowRecord extends BaseEntity {

    /** 用户ID */
    private Long userId;

    /** 图书ID */
    private Long bookId;

    /** 借阅日期 */
    @TableField("borrow_time")
    private LocalDateTime borrowDate;

    /** 应还日期 */
    @TableField("due_time")
    private LocalDateTime dueDate;

    /** 实际归还日期 */
    @TableField("return_time")
    private LocalDateTime returnDate;

    /** 状态：borrowed/returned/overdue */
    private String status;

    /** 续借次数 */
    @TableField("renew_count")
    private Integer renewCount;
}
