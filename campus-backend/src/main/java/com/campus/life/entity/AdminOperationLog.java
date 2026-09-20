package com.campus.life.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.io.Serializable;
import java.time.LocalDateTime;

/**
 * 管理操作日志实体（admin_operation_log 表）
 * <p>
 * 注意：该表**没有 deleted 逻辑删除列**，故不继承 BaseEntity，
 * 也不适用 MyBatis-Plus 的逻辑删除；日志按时间清理而非软删。
 */
@Data
@TableName("admin_operation_log")
public class AdminOperationLog implements Serializable {

    @TableId(type = IdType.AUTO)
    private Long id;

    /** 操作管理员ID */
    private Long adminId;

    /** 操作人账号 */
    private String username;

    /** 模块，如「用户管理」 */
    private String module;

    /** 操作描述，如「批量导入用户」 */
    private String operation;

    /** 请求方法（Controller.方法名） */
    private String method;

    /** 请求参数（已脱敏、已截断） */
    private String params;

    /** 操作来源IP */
    private String ip;

    /** 结果：0-失败 1-成功 */
    private Integer result;

    /** 失败原因（成功时为 null） */
    private String errorMsg;

    /** 耗时（毫秒） */
    private Long costTime;

    /** 记录时间 */
    private LocalDateTime createTime;
}
