package com.campus.life.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import lombok.Data;

/**
 * 社团创建申请请求（学生提交，须指定一位指导教师）
 */
@Data
public class ClubCreationApplyRequest {

    @NotBlank(message = "社团名称不能为空")
    @Size(max = 100, message = "社团名称过长")
    private String clubName;

    @Size(max = 50, message = "社团类别过长")
    private String category;

    @Size(max = 1000, message = "社团简介过长")
    private String description;

    @Size(max = 255, message = "Logo地址过长")
    private String logo;

    @NotNull(message = "请选择指导教师")
    private Long teacherId;

    @Size(max = 255, message = "申请理由过长")
    private String reason;
}
