package com.campus.life.entity;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import lombok.EqualsAndHashCode;

/**
 * 图书馆座位实体
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("library_seat")
public class LibrarySeat extends BaseEntity {

    /** 区域 */
    private String area;

    /** 座位号 */
    @TableField("seat_no")
    private String seatNo;

    /** 所在楼层 */
    private Integer floor;

    /** 状态：available/booked/inUse */
    private String status;
}
