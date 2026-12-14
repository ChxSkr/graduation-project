package com.campus.life.dto;

import lombok.Data;

import java.util.List;

/**
 * 批量导入用户结果
 */
@Data
public class UserImportResultVO {

    /** 导入总数 */
    private int total;

    /** 成功数 */
    private int successCount;

    /** 失败数 */
    private int failCount;

    /** 失败明细 */
    private List<String> errors;
}
