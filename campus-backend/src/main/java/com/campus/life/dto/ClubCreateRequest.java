package com.campus.life.dto;

import jakarta.validation.constraints.NotBlank;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * 创建社团请求
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class ClubCreateRequest {

    /** 社团名称 */
    @NotBlank(message = "社团名称不能为空")
    private String name;

    /** 社团分类 */
    @NotBlank(message = "社团分类不能为空")
    private String category;

    /** 社团描述 */
    @NotBlank(message = "社团描述不能为空")
    private String description;
}