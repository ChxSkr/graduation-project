package com.campus.life.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import lombok.Data;

import java.util.List;

/**
 * 校园广场动态发布请求
 */
@Data
public class PostCreateRequest {

    @NotBlank(message = "动态内容不能为空")
    @Size(max = 500, message = "动态内容不能超过 500 字")
    private String content;

    /** 话题（选填，对应前端话题标签；不传表示「全部」下的无话题动态） */
    @Size(max = 50, message = "话题长度不能超过 50 字")
    private String topic;

    /** 图片URL列表（前端传数组，后端拼接成逗号分隔字符串） */
    @Size(max = 9, message = "最多上传 9 张图片")
    private List<String> images;

    /**
     * 是否匿名发布（选填，不传视为实名）。
     * 匿名动态对其他学生/教师隐藏作者身份，管理员在后台仍可查看真实作者。
     */
    private Boolean anonymous;
}
