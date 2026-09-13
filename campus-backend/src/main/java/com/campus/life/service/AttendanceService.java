package com.campus.life.service;

import com.baomidou.mybatisplus.extension.service.IService;
import com.campus.life.dto.AttendanceRequest;
import com.campus.life.dto.AttendanceVO;
import com.campus.life.entity.Attendance;

import java.time.LocalDate;
import java.util.List;

/**
 * 考勤服务接口
 */
public interface AttendanceService extends IService<Attendance> {

    /**
     * 签到打卡
     *
     * @param userId  用户ID
     * @param request 考勤请求
     * @return 考勤VO
     */
    AttendanceVO checkIn(Long userId, AttendanceRequest request);

    /**
     * 查询我的考勤记录
     *
     * @param userId  用户ID
     * @param start   开始日期
     * @param end     结束日期
     * @return 考勤VO列表
     */
    List<AttendanceVO> getMyAttendance(Long userId, LocalDate start, LocalDate end);
}