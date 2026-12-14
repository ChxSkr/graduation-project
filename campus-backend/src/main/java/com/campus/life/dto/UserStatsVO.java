package com.campus.life.dto;

import lombok.Data;

/**
 * 用户统计 VO（管理后台仪表盘）
 */
@Data
public class UserStatsVO {

    /** 用户总数 */
    private long totalUsers;

    /** 学生数 */
    private long studentCount;

    /** 教师数 */
    private long teacherCount;

    /** 管理员数 */
    private long adminCount;

    /** 待修改初始密码用户数 */
    private long pendingChangePwdCount;

    /** 禁用账号数 */
    private long disabledCount;

    /** 今日新增用户数 */
    private long todayNewCount;
}
