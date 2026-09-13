package com.campus.life.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.campus.life.common.BusinessException;
import com.campus.life.common.PageResult;
import com.campus.life.common.ResultCode;
import com.campus.life.dto.BookQueryRequest;
import com.campus.life.dto.BookVO;
import com.campus.life.dto.BorrowRecordVO;
import com.campus.life.dto.BorrowRequest;
import com.campus.life.dto.ReturnRequest;
import com.campus.life.entity.Book;
import com.campus.life.entity.BorrowRecord;
import com.campus.life.mapper.BookMapper;
import com.campus.life.mapper.BorrowRecordMapper;
import com.campus.life.service.BookService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.time.LocalDateTime;
import java.util.List;
import java.util.stream.Collectors;

/**
 * 图书服务实现
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class BookServiceImpl extends ServiceImpl<BookMapper, Book> implements BookService {

    private final BorrowRecordMapper borrowRecordMapper;

    @Override
    public PageResult<BookVO> searchBooks(BookQueryRequest request) {
        LambdaQueryWrapper<Book> wrapper = new LambdaQueryWrapper<>();
        if (StringUtils.hasText(request.getKeyword())) {
            wrapper.and(w -> w.like(Book::getName, request.getKeyword())
                    .or().like(Book::getAuthor, request.getKeyword())
                    .or().like(Book::getIsbn, request.getKeyword()));
        }
        if (StringUtils.hasText(request.getCategory())) {
            wrapper.eq(Book::getCategory, request.getCategory());
        }
        wrapper.orderByDesc(Book::getCreateTime);

        Page<Book> page = page(new Page<>(request.getPage(), request.getSize()), wrapper);
        Page<BookVO> voPage = new Page<>(page.getCurrent(), page.getSize(), page.getTotal());
        voPage.setRecords(page.getRecords().stream().map(this::convertToVO).collect(Collectors.toList()));
        return PageResult.of(voPage);
    }

    @Override
    public BookVO getBook(Long id) {
        Book book = getById(id);
        if (book == null) {
            throw new BusinessException(ResultCode.BOOK_NOT_EXIST);
        }
        return convertToVO(book);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public BorrowRecordVO borrowBook(Long userId, BorrowRequest request) {
        Book book = getById(request.getBookId());
        if (book == null) {
            throw new BusinessException(ResultCode.BOOK_NOT_EXIST);
        }
        if (book.getAvailableCopies() <= 0) {
            throw new BusinessException(ResultCode.BOOK_NO_STOCK);
        }

        Long count = borrowRecordMapper.selectCount(new LambdaQueryWrapper<BorrowRecord>()
                .eq(BorrowRecord::getUserId, userId)
                .eq(BorrowRecord::getBookId, request.getBookId())
                .in(BorrowRecord::getStatus, "borrowed", "overdue"));
        if (count > 0) {
            throw new BusinessException(ResultCode.BOOK_ALREADY_BORROWED);
        }

        BorrowRecord record = new BorrowRecord();
        record.setUserId(userId);
        record.setBookId(request.getBookId());
        record.setBorrowDate(LocalDateTime.now());
        record.setDueDate(LocalDateTime.now().plusDays(30));
        record.setStatus("borrowed");
        borrowRecordMapper.insert(record);

        book.setAvailableCopies(book.getAvailableCopies() - 1);
        updateById(book);

        log.info("借阅成功 | userId={} | bookId={} | borrowId={}", userId, book.getId(), record.getId());
        return convertToBorrowVO(record, book);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public BorrowRecordVO returnBook(Long userId, ReturnRequest request) {
        BorrowRecord record = borrowRecordMapper.selectById(request.getBorrowId());
        if (record == null) {
            throw new BusinessException(ResultCode.BORROW_RECORD_NOT_EXIST);
        }
        if (!record.getUserId().equals(userId)) {
            throw new BusinessException(ResultCode.NOT_BORROWER);
        }
        if ("returned".equals(record.getStatus())) {
            throw new BusinessException("该图书已归还");
        }

        record.setReturnDate(LocalDateTime.now());
        record.setStatus("returned");
        borrowRecordMapper.updateById(record);

        Book book = getById(record.getBookId());
        if (book != null) {
            book.setAvailableCopies(book.getAvailableCopies() + 1);
            updateById(book);
        }

        log.info("归还成功 | userId={} | bookId={} | borrowId={}", userId, record.getBookId(), record.getId());
        return convertToBorrowVO(record, book);
    }

    @Override
    public List<BorrowRecordVO> getMyBorrows(Long userId) {
        List<BorrowRecord> records = borrowRecordMapper.selectList(new LambdaQueryWrapper<BorrowRecord>()
                .eq(BorrowRecord::getUserId, userId)
                .orderByDesc(BorrowRecord::getBorrowDate));
        return records.stream().map(r -> {
            Book book = getById(r.getBookId());
            return convertToBorrowVO(r, book);
        }).collect(Collectors.toList());
    }

    private BookVO convertToVO(Book book) {
        BookVO vo = new BookVO();
        vo.setId(book.getId());
        vo.setCreateTime(book.getCreateTime());
        vo.setUpdateTime(book.getUpdateTime());
        vo.setIsbn(book.getIsbn());
        vo.setName(book.getName());
        vo.setAuthor(book.getAuthor());
        vo.setPublisher(book.getPublisher());
        vo.setCategory(book.getCategory());
        vo.setLocation(book.getLocation());
        vo.setTotalCopies(book.getTotalCopies());
        vo.setAvailableCopies(book.getAvailableCopies());
        vo.setCover(book.getCover());
        vo.setDescription(book.getDescription());
        vo.setStatusText(book.getAvailableCopies() > 0 ? "可借" : "已借完");
        return vo;
    }

    private BorrowRecordVO convertToBorrowVO(BorrowRecord record, Book book) {
        BorrowRecordVO vo = new BorrowRecordVO();
        vo.setId(record.getId());
        vo.setCreateTime(record.getCreateTime());
        vo.setUpdateTime(record.getUpdateTime());
        vo.setUserId(record.getUserId());
        vo.setBookId(record.getBookId());
        vo.setBorrowDate(record.getBorrowDate());
        vo.setDueDate(record.getDueDate());
        vo.setReturnDate(record.getReturnDate());
        vo.setStatus(record.getStatus());
        if (book != null) {
            vo.setBookName(book.getName());
            vo.setBookCover(book.getCover());
        }
        return vo;
    }
}