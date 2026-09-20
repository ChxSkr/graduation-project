package com.campus.life.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import lombok.Data;

import java.time.LocalDateTime;

/**
 * 公告（资讯）新增/编辑请求
 */
@Data
public class NewsSaveRequest {

    @NotBlank(message = "标题不能为空")
    @Size(max = 100, message = "标题长度不能超过100位")
    private String title;

    @Size(max = 255, message = "摘要长度不能超过255位")
    private String summary;

    @NotBlank(message = "正文不能为空")
    private String content;

    @NotBlank(message = "请选择公告分类")
    private String categoryCode;

    private String coverImage;

    @Size(max = 32, message = "作者长度不能超过32位")
    private String author;

    /** 状态：0-下架 1-上架（缺省按上架处理） */
    private Integer status;

    /** 发布时间（缺省取当前时间） */
    private LocalDateTime publishTime;
}
