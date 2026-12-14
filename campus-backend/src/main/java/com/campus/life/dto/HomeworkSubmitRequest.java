package com.campus.life.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * 提交作业请求
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class HomeworkSubmitRequest {

    /** 作业ID */
    @NotNull(message = "作业ID不能为空")
    private Long homeworkId;

    /** 提交内容 */
    @NotBlank(message = "提交内容不能为空")
    private String content;

    /** 附件 */
    private String attachments;
}