package com.campus.life.service;

import com.baomidou.mybatisplus.extension.service.IService;
import com.campus.life.common.PageResult;
import com.campus.life.dto.BookQueryRequest;
import com.campus.life.dto.BookVO;
import com.campus.life.dto.BorrowRecordVO;
import com.campus.life.dto.BorrowRequest;
import com.campus.life.dto.ReturnRequest;
import com.campus.life.entity.Book;

import java.util.List;

/**
 * 图书服务接口
 */
public interface BookService extends IService<Book> {

    /**
     * 分页搜索图书
     */
    PageResult<BookVO> searchBooks(BookQueryRequest request);

    /**
     * 获取图书详情
     */
    BookVO getBook(Long id);

    /**
     * 借阅图书
     */
    BorrowRecordVO borrowBook(Long userId, BorrowRequest request);

    /**
     * 归还图书
     */
    BorrowRecordVO returnBook(Long userId, ReturnRequest request);

    /**
     * 获取当前用户的借阅记录
     */
    List<BorrowRecordVO> getMyBorrows(Long userId);
}