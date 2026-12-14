package com.campus.life.entity;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import lombok.EqualsAndHashCode;

/**
 * 图书实体
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("book")
public class Book extends BaseEntity {

    /** 国际标准书号 */
    private String isbn;

    /** 书名 */
    @TableField("title")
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
    @TableField("total_count")
    private Integer totalCopies;

    /** 可借册数 */
    @TableField("available_count")
    private Integer availableCopies;

    /** 封面图片 */
    @TableField("cover_image")
    private String cover;

    /** 图书简介 */
    @TableField("summary")
    private String description;
}
