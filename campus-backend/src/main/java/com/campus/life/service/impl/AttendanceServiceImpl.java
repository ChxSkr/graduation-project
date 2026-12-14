package com.campus.life.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.campus.life.common.BusinessException;
import com.campus.life.common.ResultCode;
import com.campus.life.dto.AttendanceRequest;
import com.campus.life.dto.AttendanceVO;
import com.campus.life.entity.Attendance;
import com.campus.life.entity.StudentCourse;
import com.campus.life.mapper.AttendanceMapper;
import com.campus.life.mapper.StudentCourseMapper;
import com.campus.life.service.AttendanceService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.time.LocalDate;
import java.util.List;
import java.util.stream.Collectors;

/**
 * 考勤服务实现
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class AttendanceServiceImpl extends ServiceImpl<AttendanceMapper, Attendance> implements AttendanceService {

    private final StudentCourseMapper studentCourseMapper;

    @Override
    @Transactional(rollbackFor = Exception.class)
    public AttendanceVO checkIn(Long userId, AttendanceRequest request) {
        LocalDate today = LocalDate.now();

        checkDuplicateCheckIn(userId, request.getCourseId(), today);

        validateLocation(request);

        StudentCourse course = studentCourseMapper.selectById(request.getCourseId());
        if (course == null) {
            throw new BusinessException(ResultCode.COURSE_NOT_EXIST);
        }

        Attendance attendance = new Attendance();
        attendance.setUserId(userId);
        attendance.setCourseId(request.getCourseId());
        attendance.setCourseName(request.getCourseName());
        attendance.setTeacherId(course.getUserId());
        attendance.setType(request.getType());
        attendance.setMethod(request.getMethod());
        attendance.setLocation(request.getLocation());
        attendance.setDate(today);
        save(attendance);

        log.info("签到打卡 | userId={} | courseId={} | date={}", userId, request.getCourseId(), today);

        return toVO(attendance, course.getTeacher());
    }

    @Override
    public List<AttendanceVO> getMyAttendance(Long userId, LocalDate start, LocalDate end) {
        LambdaQueryWrapper<Attendance> wrapper = new LambdaQueryWrapper<Attendance>()
                .eq(Attendance::getUserId, userId)
                .between(Attendance::getDate, start, end)
                .orderByDesc(Attendance::getDate)
                .orderByDesc(Attendance::getCreateTime);
        List<Attendance> list = list(wrapper);
        return list.stream()
                .map(a -> {
                    StudentCourse course = studentCourseMapper.selectById(a.getCourseId());
                    String teacherName = course != null ? course.getTeacher() : null;
                    return toVO(a, teacherName);
                })
                .collect(Collectors.toList());
    }

    /**
     * 重复打卡检查：同一用户、同一课程、同一天只能打卡一次
     */
    private void checkDuplicateCheckIn(Long userId, Long courseId, LocalDate date) {
        long count = count(new LambdaQueryWrapper<Attendance>()
                .eq(Attendance::getUserId, userId)
                .eq(Attendance::getCourseId, courseId)
                .eq(Attendance::getDate, date));
        if (count > 0) {
            throw new BusinessException(ResultCode.ATTENDANCE_ALREADY_CHECKED);
        }
    }

    /**
     * 考勤定位校验：GPS 签到必须提供位置信息
     */
    private void validateLocation(AttendanceRequest request) {
        if ("gps".equals(request.getMethod()) && !StringUtils.hasText(request.getLocation())) {
            throw new BusinessException(ResultCode.ATTENDANCE_LOCATION_INVALID);
        }
    }

    /**
     * 转换为 VO
     */
    private AttendanceVO toVO(Attendance attendance, String teacherName) {
        AttendanceVO vo = new AttendanceVO();
        vo.setId(attendance.getId());
        vo.setCreateTime(attendance.getCreateTime());
        vo.setUpdateTime(attendance.getUpdateTime());
        vo.setUserId(attendance.getUserId());
        vo.setCourseId(attendance.getCourseId());
        vo.setCourseName(attendance.getCourseName());
        vo.setTeacherId(attendance.getTeacherId());
        vo.setType(attendance.getType());
        vo.setMethod(attendance.getMethod());
        vo.setLocation(attendance.getLocation());
        vo.setRemark(attendance.getRemark());
        vo.setDate(attendance.getDate());
        vo.setSection(attendance.getSection());
        vo.setTeacherName(teacherName);
        return vo;
    }
}