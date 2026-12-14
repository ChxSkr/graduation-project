package com.campus.life.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

/**
 * 图书响应VO
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class BookVO {

    private Long id;

    private LocalDateTime createTime;

    private LocalDateTime updateTime;

    /** 国际标准书号 */
    private String isbn;

    /** 书名 */
    private String name;

    /** 作者 */
    private String author;

    /** 出版社 */
    private String publisher;

    /** 分类 */
    private String category;

    /** 馆藏位置 */
    private String location;

    /** 总册数 */
    private Integer totalCopies;

    /** 可借册数 */
    private Integer availableCopies;

    /** 封面图片 */
    private String cover;

    /** 图书简介 */
    private String description;

    /** 状态文本 */
    private String statusText;
}