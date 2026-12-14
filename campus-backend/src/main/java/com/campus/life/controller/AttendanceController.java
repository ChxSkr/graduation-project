package com.campus.life.controller;

import com.campus.life.common.Result;
import com.campus.life.dto.AttendanceRequest;
import com.campus.life.dto.AttendanceVO;
import com.campus.life.service.AttendanceService;
import com.campus.life.utils.UserContext;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDate;
import java.util.List;

/**
 * 考勤控制器
 * 路径前缀：/attendance
 */
@RestController
@RequestMapping("/attendance")
@RequiredArgsConstructor
public class AttendanceController {

    private final AttendanceService attendanceService;

    /**
     * 打卡签到
     * POST /api/attendance/check-in
     */
    @PostMapping("/check-in")
    public Result<AttendanceVO> checkIn(@Valid @RequestBody AttendanceRequest request) {
        Long userId = UserContext.getUserId();
        return Result.success(attendanceService.checkIn(userId, request), "签到成功");
    }

    /**
     * 查询我的考勤记录
     * GET /api/attendance/my?start=2024-01-01&end=2024-01-15
     */
    @GetMapping("/my")
    public Result<List<AttendanceVO>> getMyAttendance(
            @RequestParam @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate start,
            @RequestParam @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate end) {
        Long userId = UserContext.getUserId();
        return Result.success(attendanceService.getMyAttendance(userId, start, end));
    }
}