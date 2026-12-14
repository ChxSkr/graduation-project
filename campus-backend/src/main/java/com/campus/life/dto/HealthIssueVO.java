package com.campus.life.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * 规则引擎分析结论项
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class HealthIssueVO {

    /** 指标名：步数/睡眠/静息心率/运动/数据完整性 */
    private String name;

    /** 等级：good-良好，info-提示，warn-预警 */
    private String level;

    /** 结论描述与建议 */
    private String message;
}
