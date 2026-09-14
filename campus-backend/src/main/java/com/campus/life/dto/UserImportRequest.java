package com.campus.life.dto;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotEmpty;
import lombok.Data;

import java.util.List;

/**
 * 批量导入用户请求
 */
@Data
public class UserImportRequest {

    @Valid
    @NotEmpty(message = "导入列表不能为空")
    private List<UserImportItem> users;
}
