package com.campus.life.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

/**
 * 社团响应VO
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class ClubVO {

    private Long id;

    private LocalDateTime createTime;

    private LocalDateTime updateTime;

    /** 社团名称 */
    private String name;

    /** 社团Logo */
    private String logo;

    /** 社团分类 */
    private String category;

    /** 社团描述 */
    private String description;

    /** 社长ID */
    private Long presidentId;

    /** 成员数量 */
    private Integer members;

    /** 状态：1-正常（已成立）/ 0-停用 */
    private Integer status;

    /** 社长姓名 */
    private String presidentName;

    /** 指导教师ID */
    private Long teacherId;

    /** 指导教师姓名 */
    private String teacherName;

    /** 成员数 */
    private Integer memberCount;
}
