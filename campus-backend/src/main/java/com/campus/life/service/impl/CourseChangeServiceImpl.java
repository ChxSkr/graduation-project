package com.campus.life.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.conditions.update.LambdaUpdateWrapper;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.campus.life.common.BusinessException;
import com.campus.life.common.IdentityUser;
import com.campus.life.common.ResultCode;
import com.campus.life.common.UserType;
import com.campus.life.dto.CourseChangeApplyRequest;
import com.campus.life.dto.CourseChangeVO;
import com.campus.life.entity.CourseChangeRequest;
import com.campus.life.entity.StudentCourse;
import com.campus.life.entity.TeacherCourse;
import com.campus.life.mapper.CourseChangeRequestMapper;
import com.campus.life.mapper.StudentCourseMapper;
import com.campus.life.mapper.TeacherCourseMapper;
import com.campus.life.service.CourseChangeService;
import com.campus.life.service.IdentityService;
import com.campus.life.utils.UserContext;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.util.List;
import java.util.Objects;
import java.util.stream.Collectors;

/**
 * 调课申请服务实现
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class CourseChangeServiceImpl extends ServiceImpl<CourseChangeRequestMapper, CourseChangeRequest>
        implements CourseChangeService {

    private final TeacherCourseMapper teacherCourseMapper;
    private final StudentCourseMapper studentCourseMapper;
    private final IdentityService identityService;

    @Override
    @Transactional(rollbackFor = Exception.class)
    public CourseChangeVO apply(Long teacherId, CourseChangeApplyRequest request) {
        if (UserContext.getUserTypeEnum() != UserType.TEACHER) {
            throw new BusinessException(ResultCode.COURSE_CHANGE_NOT_TEACHER);
        }
        TeacherCourse course = teacherCourseMapper.selectById(request.getCourseId());
        if (course == null || !Objects.equals(course.getUserId(), teacherId)) {
            throw new BusinessException(ResultCode.COURSE_NOT_EXIST);
        }
        long pending = count(new LambdaQueryWrapper<CourseChangeRequest>()
                .eq(CourseChangeRequest::getCourseId, course.getId())
                .eq(CourseChangeRequest::getStatus, "pending"));
        if (pending > 0) {
            throw new BusinessException(ResultCode.COURSE_CHANGE_PENDING_EXISTS);
        }

        // 未提交的字段沿用课程原值，仅对提交的变化项生效
        Integer newDay = request.getNewDayOfWeek() != null ? request.getNewDayOfWeek() : course.getDayOfWeek();
        Integer newStart = request.getNewStartSection() != null ? request.getNewStartSection() : course.getStartSection();
        Integer newEnd = request.getNewEndSection() != null ? request.getNewEndSection() : course.getEndSection();
        String newClassroom = StringUtils.hasText(request.getNewClassroom())
                ? request.getNewClassroom().trim() : course.getClassroom();

        validateRange(newStart, newEnd);
        if (Objects.equals(newDay, course.getDayOfWeek())
                && Objects.equals(newStart, course.getStartSection())
                && Objects.equals(newEnd, course.getEndSection())
                && Objects.equals(normalize(newClassroom), normalize(course.getClassroom()))) {
            throw new BusinessException(ResultCode.COURSE_CHANGE_NO_DIFF);
        }

        CourseChangeRequest entity = new CourseChangeRequest();
        entity.setTeacherId(teacherId);
        entity.setCourseId(course.getId());
        entity.setCourseName(course.getName());
        entity.setOldDayOfWeek(course.getDayOfWeek());
        entity.setOldStartSection(course.getStartSection());
        entity.setOldEndSection(course.getEndSection());
        entity.setOldClassroom(course.getClassroom());
        entity.setNewDayOfWeek(newDay);
        entity.setNewStartSection(newStart);
        entity.setNewEndSection(newEnd);
        entity.setNewClassroom(newClassroom);
        entity.setReason(request.getReason().trim());
        entity.setStatus("pending");
        save(entity);

        log.info("提交调课申请 | teacherId={} | courseId={} | requestId={}", teacherId, course.getId(), entity.getId());
        return toVO(entity);
    }

    @Override
    public List<CourseChangeVO> listMine(Long teacherId) {
        List<CourseChangeRequest> list = list(new LambdaQueryWrapper<CourseChangeRequest>()
                .eq(CourseChangeRequest::getTeacherId, teacherId)
                .orderByDesc(CourseChangeRequest::getCreateTime));
        return list.stream().map(this::toVO).collect(Collectors.toList());
    }

    @Override
    public List<CourseChangeVO> listAll(String status) {
        LambdaQueryWrapper<CourseChangeRequest> wrapper = new LambdaQueryWrapper<CourseChangeRequest>()
                .orderByDesc(CourseChangeRequest::getCreateTime);
        if (StringUtils.hasText(status)) {
            wrapper.eq(CourseChangeRequest::getStatus, status);
        }
        return list(wrapper).stream().map(this::toVO).collect(Collectors.toList());
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void review(Long adminId, Long id, boolean approved, String remark) {
        CourseChangeRequest request = getById(id);
        if (request == null) {
            throw new BusinessException(ResultCode.COURSE_CHANGE_NOT_EXIST);
        }
        if (!"pending".equals(request.getStatus())) {
            throw new BusinessException(ResultCode.COURSE_CHANGE_ALREADY_REVIEWED);
        }

        request.setStatus(approved ? "approved" : "rejected");
        request.setApproverId(adminId);
        request.setReviewRemark(remark);
        updateById(request);

        if (approved) {
            applyToCourse(request);
        }
        log.info("审批调课申请 | adminId={} | requestId={} | approved={}", adminId, id, approved);
    }

    /**
     * 审批通过：更新教师授课课表，并同步同一课程的班级学生课表
     */
    private void applyToCourse(CourseChangeRequest request) {
        TeacherCourse course = teacherCourseMapper.selectById(request.getCourseId());
        if (course == null) {
            throw new BusinessException(ResultCode.COURSE_NOT_EXIST);
        }
        course.setDayOfWeek(request.getNewDayOfWeek());
        course.setStartSection(request.getNewStartSection());
        course.setEndSection(request.getNewEndSection());
        course.setClassroom(request.getNewClassroom());
        teacherCourseMapper.updateById(course);

        // 学生课表按「课程名 + 授课教师 + 原时间 + 原教室」定位同班级课程记录
        IdentityUser teacher = identityService.findById(request.getTeacherId(), UserType.TEACHER);
        LambdaUpdateWrapper<StudentCourse> wrapper = new LambdaUpdateWrapper<StudentCourse>()
                .eq(StudentCourse::getName, request.getCourseName())
                .eq(StudentCourse::getDayOfWeek, request.getOldDayOfWeek())
                .eq(StudentCourse::getStartSection, request.getOldStartSection())
                .eq(StudentCourse::getEndSection, request.getOldEndSection())
                .set(StudentCourse::getDayOfWeek, request.getNewDayOfWeek())
                .set(StudentCourse::getStartSection, request.getNewStartSection())
                .set(StudentCourse::getEndSection, request.getNewEndSection())
                .set(StudentCourse::getClassroom, request.getNewClassroom());
        if (teacher != null && StringUtils.hasText(teacher.getName())) {
            wrapper.eq(StudentCourse::getTeacher, teacher.getName());
        }
        if (StringUtils.hasText(request.getOldClassroom())) {
            wrapper.eq(StudentCourse::getClassroom, request.getOldClassroom());
        }
        int updated = studentCourseMapper.update(null, wrapper);
        log.info("调课同步学生课表 | requestId={} | affectedRows={}", request.getId(), updated);
    }

    private void validateRange(Integer startSection, Integer endSection) {
        if (startSection > endSection) {
            throw new BusinessException("开始节次不能大于结束节次");
        }
    }

    private String normalize(String value) {
        return value == null ? null : value.trim();
    }

    private CourseChangeVO toVO(CourseChangeRequest request) {
        CourseChangeVO vo = new CourseChangeVO();
        vo.setId(request.getId());
        vo.setTeacherId(request.getTeacherId());
        vo.setCourseId(request.getCourseId());
        vo.setCourseName(request.getCourseName());
        vo.setOldDayOfWeek(request.getOldDayOfWeek());
        vo.setOldStartSection(request.getOldStartSection());
        vo.setOldEndSection(request.getOldEndSection());
        vo.setOldClassroom(request.getOldClassroom());
        vo.setNewDayOfWeek(request.getNewDayOfWeek());
        vo.setNewStartSection(request.getNewStartSection());
        vo.setNewEndSection(request.getNewEndSection());
        vo.setNewClassroom(request.getNewClassroom());
        vo.setReason(request.getReason());
        vo.setStatus(request.getStatus());
        vo.setApproverId(request.getApproverId());
        vo.setReviewRemark(request.getReviewRemark());
        vo.setCreateTime(request.getCreateTime());
        vo.setUpdateTime(request.getUpdateTime());

        IdentityUser teacher = identityService.findById(request.getTeacherId(), UserType.TEACHER);
        if (teacher != null) {
            vo.setTeacherName(teacher.getName());
        }
        if (request.getApproverId() != null) {
            IdentityUser admin = identityService.findById(request.getApproverId(), UserType.ADMIN);
            if (admin != null) {
                vo.setApproverName(admin.getName());
            }
        }
        return vo;
    }
}
