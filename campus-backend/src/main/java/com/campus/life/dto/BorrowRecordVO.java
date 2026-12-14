package com.campus.life.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

/**
 * 借阅记录响应VO
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class BorrowRecordVO {

    private Long id;

    private LocalDateTime createTime;

    private LocalDateTime updateTime;

    /** 用户ID */
    private Long userId;

    /** 图书ID */
    private Long bookId;

    /** 借阅日期 */
    private LocalDateTime borrowDate;

    /** 应还日期 */
    private LocalDateTime dueDate;

    /** 实际归还日期 */
    private LocalDateTime returnDate;

    /** 状态：borrowed/returned/overdue */
    private String status;

    /** 书名 */
    private String bookName;

    /** 封面 */
    private String bookCover;
}