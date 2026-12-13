package com.campus.life.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.campus.life.common.BusinessException;
import com.campus.life.common.ResultCode;
import com.campus.life.common.IdentityUser;
import com.campus.life.common.UserType;
import com.campus.life.dto.LeaveApplyRequest;
import com.campus.life.dto.LeaveVO;
import com.campus.life.entity.ClassInfo;
import com.campus.life.entity.LeaveApplication;
import com.campus.life.entity.Student;
import com.campus.life.entity.StudentCourse;
import com.campus.life.entity.Teacher;
import com.campus.life.entity.TeacherCourse;
import com.campus.life.mapper.ClassInfoMapper;
import com.campus.life.mapper.LeaveApplicationMapper;
import com.campus.life.mapper.StudentCourseMapper;
import com.campus.life.mapper.StudentMapper;
import com.campus.life.mapper.TeacherCourseMapper;
import com.campus.life.mapper.TeacherMapper;
import com.campus.life.service.IdentityService;
import com.campus.life.service.LeaveService;
import com.campus.life.utils.UserContext;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.time.LocalDate;
import java.util.List;
import java.util.Objects;
import java.util.stream.Collectors;

/**
 * 请假服务实现
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class LeaveServiceImpl extends ServiceImpl<LeaveApplicationMapper, LeaveApplication> implements LeaveService {

    private final IdentityService identityService;
    private final StudentMapper studentMapper;
    private final ClassInfoMapper classInfoMapper;
    private final TeacherMapper teacherMapper;
    private final StudentCourseMapper studentCourseMapper;
    private final TeacherCourseMapper teacherCourseMapper;

    @Override
    @Transactional(rollbackFor = Exception.class)
    public LeaveVO applyLeave(Long userId, LeaveApplyRequest request) {
        if (UserContext.getUserTypeEnum() != UserType.STUDENT) {
            throw new BusinessException("仅学生可提交请假申请");
        }
        Long counselorId = resolveCounselorId(userId);
        Long courseTeacherId = resolveCourseTeacherId(userId, request.getCourseId());

        validateDateRange(request.getStartDate(), request.getEndDate());

        checkTimeConflict(userId, request.getStartDate(), request.getEndDate());

        LeaveApplication leave = new LeaveApplication();
        leave.setUserId(userId);
        leave.setCourseId(request.getCourseId());
        leave.setCourseName(request.getCourseName());
        leave.setType(request.getType());
        leave.setReason(request.getReason());
        leave.setStartDate(request.getStartDate());
        leave.setEndDate(request.getEndDate());
        leave.setDuration(request.getDuration());
        leave.setStatus("pending");
        leave.setCounselorId(counselorId);
        leave.setCourseTeacherId(courseTeacherId);
        leave.setTeacherId(counselorId);
        save(leave);

        log.info("申请请假 | userId={} | leaveId={} | counselorId={} | courseTeacherId={} | type={}",
                userId, leave.getId(), counselorId, courseTeacherId, leave.getType());

        return toVO(leave, null);
    }

    @Override
    public List<LeaveVO> getMyLeaves(Long userId) {
        List<LeaveApplication> list = list(new LambdaQueryWrapper<LeaveApplication>()
                .eq(LeaveApplication::getUserId, userId)
                .orderByDesc(LeaveApplication::getCreateTime));
        return list.stream()
                .map(l -> {
                    IdentityUser user = identityService.findById(l.getUserId(), null);
                    String userName = user != null ? user.getName() : null;
                    return toVO(l, userName);
                })
                .collect(Collectors.toList());
    }

    @Override
    public List<LeaveVO> listCourseTeacherLeaves(Long teacherId, String status) {
        IdentityUser teacher = identityService.findById(teacherId, UserType.TEACHER);
        if (teacher == null) {
            throw new BusinessException("当前用户不是教师");
        }
        LambdaQueryWrapper<LeaveApplication> wrapper = new LambdaQueryWrapper<LeaveApplication>()
                .eq(LeaveApplication::getCourseTeacherId, teacherId)
                .orderByDesc(LeaveApplication::getCreateTime);
        if (StringUtils.hasText(status)) {
            wrapper.eq(LeaveApplication::getStatus, status);
        }
        return toVOList(list(wrapper));
    }

    @Override
    public List<LeaveVO> listCounselorLeaves(Long counselorId, String status) {
        requireCounselor(counselorId);
        LambdaQueryWrapper<LeaveApplication> wrapper = new LambdaQueryWrapper<LeaveApplication>()
                .eq(LeaveApplication::getCounselorId, counselorId)
                .orderByDesc(LeaveApplication::getCreateTime);
        if (StringUtils.hasText(status)) {
            wrapper.eq(LeaveApplication::getStatus, status);
        }
        return toVOList(list(wrapper));
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void reviewLeave(Long counselorId, Long leaveId, boolean approved, String remark) {
        requireCounselor(counselorId);
        LeaveApplication leave = getById(leaveId);
        if (leave == null) {
            throw new BusinessException(ResultCode.LEAVE_NOT_EXIST);
        }
        if (!Objects.equals(counselorId, leave.getCounselorId())) {
            throw new BusinessException("无权审批该请假申请");
        }
        if (!"pending".equals(leave.getStatus())) {
            throw new BusinessException(ResultCode.LEAVE_ALREADY_REVIEWED);
        }

        leave.setTeacherId(counselorId);
        leave.setStatus(approved ? "approved" : "rejected");
        leave.setReviewRemark(remark);
        updateById(leave);

        log.info("审批请假 | counselorId={} | leaveId={} | approved={}", counselorId, leaveId, approved);
    }

    /**
     * 校验日期范围
     */
    private void validateDateRange(LocalDate startDate, LocalDate endDate) {
        if (startDate.isAfter(endDate)) {
            throw new BusinessException("开始日期不能晚于结束日期");
        }
    }

    /**
     * 请假时间冲突检查：检查是否存在重叠的请假申请
     */
    private void checkTimeConflict(Long userId, LocalDate startDate, LocalDate endDate) {
        long count = count(new LambdaQueryWrapper<LeaveApplication>()
                .eq(LeaveApplication::getUserId, userId)
                .eq(LeaveApplication::getStatus, "pending")
                .lt(LeaveApplication::getStartDate, endDate)
                .gt(LeaveApplication::getEndDate, startDate));
        if (count > 0) {
            throw new BusinessException(ResultCode.LEAVE_TIME_CONFLICT);
        }
    }

    /** 按学生所属班级解析辅导员；优先 counselor_id，兼容按姓名匹配 */
    private Long resolveCounselorId(Long studentId) {
        Student student = studentMapper.selectById(studentId);
        if (student == null || student.getClassId() == null) {
            throw new BusinessException("尚未分班，无法提交请假申请");
        }
        ClassInfo clazz = classInfoMapper.selectById(student.getClassId());
        if (clazz == null) {
            throw new BusinessException("班级信息不存在");
        }
        if (clazz.getCounselorId() != null) {
            Teacher counselor = teacherMapper.selectById(clazz.getCounselorId());
            if (counselor != null && !Integer.valueOf(0).equals(counselor.getIsCounselor())) {
                return counselor.getId();
            }
        }
        if (StringUtils.hasText(clazz.getCounselor())) {
            Teacher counselor = teacherMapper.selectOne(new LambdaQueryWrapper<Teacher>()
                    .eq(Teacher::getName, clazz.getCounselor().trim())
                    .eq(Teacher::getIsCounselor, 1)
                    .last("LIMIT 1"));
            if (counselor != null) {
                return counselor.getId();
            }
        }
        throw new BusinessException("未配置辅导员，请联系管理员");
    }

    /** 按学生课表的 course_ref_id 精确定位授课教师，兜底按课程维度匹配 */
    private Long resolveCourseTeacherId(Long studentId, Long courseId) {
        StudentCourse studentCourse = studentCourseMapper.selectById(courseId);
        if (studentCourse == null || !Objects.equals(studentCourse.getUserId(), studentId)) {
            throw new BusinessException("课程不存在");
        }
        if (studentCourse.getCourseRefId() != null) {
            TeacherCourse ref = teacherCourseMapper.selectById(studentCourse.getCourseRefId());
            if (ref != null && ref.getUserId() != null) {
                return ref.getUserId();
            }
        }
        TeacherCourse matched = teacherCourseMapper.selectOne(new LambdaQueryWrapper<TeacherCourse>()
                .eq(TeacherCourse::getName, studentCourse.getName())
                .eq(TeacherCourse::getDayOfWeek, studentCourse.getDayOfWeek())
                .eq(TeacherCourse::getStartSection, studentCourse.getStartSection())
                .eq(TeacherCourse::getEndSection, studentCourse.getEndSection())
                .eq(TeacherCourse::getWeekStart, studentCourse.getWeekStart())
                .eq(TeacherCourse::getWeekEnd, studentCourse.getWeekEnd())
                .eq(TeacherCourse::getClassroom, studentCourse.getClassroom())
                .last("LIMIT 1"));
        if (matched == null || matched.getUserId() == null) {
            throw new BusinessException("课程未关联授课教师");
        }
        return matched.getUserId();
    }

    private void requireCounselor(Long counselorId) {
        IdentityUser user = identityService.findById(counselorId, UserType.TEACHER);
        if (user == null || !Integer.valueOf(1).equals(user.getIsCounselor())) {
            throw new BusinessException("仅辅导员可执行此操作");
        }
    }

    private List<LeaveVO> toVOList(List<LeaveApplication> leaves) {
        return leaves.stream()
                .map(l -> {
                    IdentityUser user = identityService.findById(l.getUserId(), null);
                    return toVO(l, user == null ? null : user.getName());
                })
                .collect(Collectors.toList());
    }

    /**
     * 转换为 VO
     */
    private LeaveVO toVO(LeaveApplication leave, String userName) {
        LeaveVO vo = new LeaveVO();
        vo.setId(leave.getId());
        vo.setCreateTime(leave.getCreateTime());
        vo.setUpdateTime(leave.getUpdateTime());
        vo.setUserId(leave.getUserId());
        vo.setCourseId(leave.getCourseId());
        vo.setCourseName(leave.getCourseName());
        vo.setTeacherId(leave.getTeacherId());
        vo.setCounselorId(leave.getCounselorId());
        vo.setCourseTeacherId(leave.getCourseTeacherId());
        vo.setType(leave.getType());
        vo.setReason(leave.getReason());
        vo.setStartDate(leave.getStartDate());
        vo.setEndDate(leave.getEndDate());
        vo.setDuration(leave.getDuration());
        vo.setAttachment(leave.getAttachment());
        vo.setStatus(leave.getStatus());
        vo.setReviewRemark(leave.getReviewRemark());
        vo.setUserName(userName);
        return vo;
    }
}