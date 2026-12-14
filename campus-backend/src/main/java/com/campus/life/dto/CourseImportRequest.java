package com.campus.life.dto;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.Size;
import lombok.Data;

import java.util.List;

/**
 * 课表导入请求（管理员按班级批量导入）
 * 目标班级由「年级 + 专业」定位，导入后：
 * 1）为该班级全部学生生成学生课表；
 * 2）按课程中的授课教师姓名匹配教师身份，生成对应的教师授课课表。
 */
@Data
public class CourseImportRequest {

    @NotBlank(message = "年级不能为空")
    @Size(max = 30, message = "年级过长")
    private String grade;

    @NotBlank(message = "专业不能为空")
    @Size(max = 50, message = "专业过长")
    private String major;

    /** 班级名称（写入教师课表 class_name），缺省为「年级+专业」 */
    @Size(max = 100, message = "班级名称过长")
    private String className;

    /** 是否覆盖目标班级原有课表，缺省 true */
    private Boolean overwrite;

    @NotEmpty(message = "导入数据不能为空")
    @Valid
    private List<CourseImportItem> courses;
}
