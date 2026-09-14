package com.campus.life.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import lombok.Data;

/**
 * 批量导入用户项（管理员统一导入）
 */
@Data
public class UserImportItem {

    @NotBlank(message = "学号不能为空")
    private String studentId;

    @NotBlank(message = "密码不能为空")
    @Size(min = 6, max = 32, message = "密码长度需在6-32位之间")
    private String password;

    @NotBlank(message = "姓名不能为空")
    private String name;

    private String college;
    private String major;
    private String grade;
    private String phone;
    private String email;
}
