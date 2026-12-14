package com.campus.life.controller;

import com.campus.life.common.PageResult;
import com.campus.life.common.Result;
import com.campus.life.dto.BookQueryRequest;
import com.campus.life.dto.BookVO;
import com.campus.life.dto.BorrowRecordVO;
import com.campus.life.dto.BorrowRequest;
import com.campus.life.dto.ReturnRequest;
import com.campus.life.service.BookService;
import com.campus.life.utils.UserContext;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * 图书控制器
 * 路径前缀：/books
 */
@RestController
@RequestMapping("/books")
@RequiredArgsConstructor
public class BookController {

    private final BookService bookService;

    /**
     * 搜索图书（分页）
     * GET /api/books?keyword=&category=&page=1&size=10
     */
    @GetMapping
    public Result<PageResult<BookVO>> searchBooks(@Valid BookQueryRequest request) {
        return Result.success(bookService.searchBooks(request));
    }

    /**
     * 获取图书详情
     * GET /api/books/{id}
     */
    @GetMapping("/{id}")
    public Result<BookVO> getBook(@PathVariable Long id) {
        return Result.success(bookService.getBook(id));
    }

    /**
     * 借阅图书
     * POST /api/books/{id}/borrow
     */
    @PostMapping("/{id}/borrow")
    public Result<BorrowRecordVO> borrowBook(@PathVariable Long id) {
        Long userId = UserContext.getUserId();
        BorrowRequest request = new BorrowRequest();
        request.setBookId(id);
        return Result.success(bookService.borrowBook(userId, request), "借阅成功");
    }

    /**
     * 归还图书
     * POST /api/books/{id}/return
     */
    @PostMapping("/{id}/return")
    public Result<BorrowRecordVO> returnBook(@PathVariable Long id) {
        Long userId = UserContext.getUserId();
        ReturnRequest request = new ReturnRequest();
        request.setBorrowId(id);
        return Result.success(bookService.returnBook(userId, request), "归还成功");
    }

    /**
     * 查询我的借阅记录
     * GET /api/books/my/borrows
     */
    @GetMapping("/my/borrows")
    public Result<List<BorrowRecordVO>> getMyBorrows() {
        Long userId = UserContext.getUserId();
        return Result.success(bookService.getMyBorrows(userId));
    }
}