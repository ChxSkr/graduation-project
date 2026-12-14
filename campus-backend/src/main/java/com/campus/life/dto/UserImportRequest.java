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

    /** 默认角色：STUDENT / TEACHER（单项未指定 userType 时生效，默认学生） */
    private String userType;

    @Valid
    @NotEmpty(message = "导入列表不能为空")
    private List<UserImportItem> users;
}
