package com.campus.life.dto;

import jakarta.validation.constraints.Min;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * 图书查询请求
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class BookQueryRequest {

    /** 关键字（书名/作者/ISBN） */
    private String keyword;

    /** 分类 */
    private String category;

    /** 页码 */
    @Min(value = 1, message = "页码最小为1")
    private Integer page = 1;

    /** 每页大小 */
    @Min(value = 1, message = "每页大小最小为1")
    private Integer size = 10;
}