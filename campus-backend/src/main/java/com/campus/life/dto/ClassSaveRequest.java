package com.campus.life.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import lombok.Data;

/**
 * 班级新增 / 编辑请求（管理员）
 */
@Data
public class ClassSaveRequest {

    @NotBlank(message = "班级名称不能为空")
    @Size(max = 100, message = "班级名称过长")
    private String className;

    @NotBlank(message = "年级不能为空")
    @Size(max = 50, message = "年级过长")
    private String grade;

    @NotBlank(message = "专业不能为空")
    @Size(max = 100, message = "专业过长")
    private String major;

    @Size(max = 100, message = "学院名称过长")
    private String college;

    @Size(max = 50, message = "辅导员姓名过长")
    private String counselor;

    /** 辅导员教师ID（teacher.id，可选） */
    private Long counselorId;

    @Size(max = 255, message = "备注过长")
    private String remark;
}
