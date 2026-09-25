package com.campus.life.entity;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import lombok.EqualsAndHashCode;

/**
 * 社团实体
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("club")
public class Club extends BaseEntity {

    /** 社团名称 */
    private String name;

    /** 社团Logo */
    private String logo;

    /** 社团分类 */
    private String category;

    /** 社团描述 */
    private String description;

    /** 社长ID */
    @TableField("leader_id")
    private Long presidentId;

    /** 指导教师ID */
    @TableField("teacher_id")
    private Long teacherId;

    /** 社长姓名 */
    @TableField(exist = false)
    private String presidentName;

    /** 成员数量 */
    @TableField("member_count")
    private Integer members;

    /** 状态：1-正常（已成立）/ 0-停用 */
    private Integer status;
}