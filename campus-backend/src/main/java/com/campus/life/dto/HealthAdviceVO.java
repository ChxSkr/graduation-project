package com.campus.life.dto;

import lombok.Data;

import java.util.List;

/**
 * AI 生活建议（规则结论 + GLM 生成文本）
 */
@Data
public class HealthAdviceVO {

    /** 规则引擎分析结论 */
    private List<HealthIssueVO> issues;

    /** AI 生成的个性化生活建议 */
    private String advice;
}
