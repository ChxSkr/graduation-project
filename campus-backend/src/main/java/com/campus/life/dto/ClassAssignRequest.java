package com.campus.life.dto;

import jakarta.validation.constraints.NotEmpty;
import lombok.Data;

import java.util.List;

/**
 * 学生分班请求（管理员将一批学生纳入指定班级）
 */
@Data
public class ClassAssignRequest {

    @NotEmpty(message = "请至少选择一名学生")
    private List<Long> studentIds;
}
