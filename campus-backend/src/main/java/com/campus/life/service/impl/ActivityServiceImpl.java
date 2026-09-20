package com.campus.life.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.campus.life.common.BusinessException;
import com.campus.life.common.IdentityUser;
import com.campus.life.common.ResultCode;
import com.campus.life.common.UserType;
import com.campus.life.dto.ActivityCreateRequest;
import com.campus.life.dto.ActivityRegisterRequest;
import com.campus.life.dto.ActivityVO;
import com.campus.life.entity.Activity;
import com.campus.life.entity.ActivityRegistration;
import com.campus.life.entity.StudentActivityRegistration;
import com.campus.life.entity.TeacherActivityRegistration;
import com.campus.life.mapper.ActivityMapper;
import com.campus.life.mapper.StudentActivityRegistrationMapper;
import com.campus.life.mapper.TeacherActivityRegistrationMapper;
import com.campus.life.service.ActivityService;
import com.campus.life.service.IdentityService;
import com.campus.life.utils.UserContext;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.util.List;
import java.util.UUID;
import java.util.stream.Collectors;

/**
 * 活动服务实现
 * Activity 为全局表；活动报名按当前登录用户类型在 student_* / teacher_* 两套表之间派发
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class ActivityServiceImpl extends ServiceImpl<ActivityMapper, Activity> implements ActivityService {

    private final StudentActivityRegistrationMapper studentRegistrationMapper;
    private final TeacherActivityRegistrationMapper teacherRegistrationMapper;
    private final IdentityService identityService;

    @Override
    @Transactional(rollbackFor = Exception.class)
    public ActivityVO createActivity(Long userId, ActivityCreateRequest request) {
        IdentityUser user = identityService.findById(userId, null);
        if (user == null) {
            throw new BusinessException(ResultCode.USER_NOT_EXIST);
        }

        Activity activity = new Activity();
        activity.setOrganizerId(userId);
        activity.setOrganizerName(user.getName());
        activity.setTitle(request.getTitle());
        activity.setDescription(request.getDescription());
        activity.setLocation(request.getLocation());
        activity.setStartTime(request.getStartTime());
        activity.setEndTime(request.getEndTime());
        activity.setMaxParticipants(request.getMaxParticipants());
        activity.setCurrentParticipants(0);
        activity.setStatus("registration");
        save(activity);

        log.info("创建活动成功 | userId={} | activityId={}", userId, activity.getId());
        return convertToVO(activity);
    }

    @Override
    public List<ActivityVO> getActivityList(String status) {
        LambdaQueryWrapper<Activity> wrapper = new LambdaQueryWrapper<>();
        if (StringUtils.hasText(status)) {
            wrapper.eq(Activity::getStatus, status);
        }
        wrapper.orderByDesc(Activity::getCreateTime);
        List<Activity> activities = list(wrapper);
        return activities.stream().map(this::convertToVO).collect(Collectors.toList());
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public ActivityVO registerActivity(Long userId, ActivityRegisterRequest request) {
        Activity activity = getById(request.getActivityId());
        if (activity == null) {
            throw new BusinessException(ResultCode.ACTIVITY_NOT_EXIST);
        }

        if (!"registration".equals(activity.getStatus())) {
            throw new BusinessException(ResultCode.ACTIVITY_REGISTRATION_CLOSED);
        }

        if (activity.getCurrentParticipants() >= activity.getMaxParticipants()) {
            throw new BusinessException(ResultCode.ACTIVITY_FULL);
        }

        if (countActiveRegistration(request.getActivityId(), userId) > 0) {
            throw new BusinessException(ResultCode.ACTIVITY_ALREADY_REGISTERED);
        }

        IdentityUser user = identityService.findById(userId, null);
        if (user == null) {
            throw new BusinessException(ResultCode.USER_NOT_EXIST);
        }

        ActivityRegistration registration = newRegistration();
        registration.setActivityId(request.getActivityId());
        registration.setUserId(userId);
        registration.setUserName(user.getName());
        registration.setStudentId(user.getStudentId());
        registration.setStatus("registered");
        registration.setTicketCode(UUID.randomUUID().toString().replace("-", "").substring(0, 12).toUpperCase());
        insertRegistration(registration);

        activity.setCurrentParticipants(activity.getCurrentParticipants() + 1);
        updateById(activity);

        log.info("活动报名成功 | userId={} | activityId={}", userId, activity.getId());
        return convertToVO(activity);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void cancelRegistration(Long userId, Long activityId) {
        ActivityRegistration registration = selectActiveRegistration(activityId, userId);
        if (registration == null) {
            throw new BusinessException(ResultCode.ACTIVITY_NOT_REGISTERED);
        }

        registration.setStatus("cancelled");
        updateRegistration(registration);

        Activity activity = getById(activityId);
        if (activity != null) {
            activity.setCurrentParticipants(Math.max(0, activity.getCurrentParticipants() - 1));
            updateById(activity);
        }

        log.info("取消活动报名 | userId={} | activityId={}", userId, activityId);
    }

    private UserType currentType() {
        UserType type = UserContext.getUserTypeEnum();
        return type == null ? UserType.STUDENT : type;
    }

    private ActivityRegistration newRegistration() {
        return currentType() == UserType.TEACHER
                ? new TeacherActivityRegistration()
                : new StudentActivityRegistration();
    }

    private void insertRegistration(ActivityRegistration registration) {
        if (registration instanceof TeacherActivityRegistration) {
            teacherRegistrationMapper.insert((TeacherActivityRegistration) registration);
        } else {
            studentRegistrationMapper.insert((StudentActivityRegistration) registration);
        }
    }

    private void updateRegistration(ActivityRegistration registration) {
        if (registration instanceof TeacherActivityRegistration) {
            teacherRegistrationMapper.updateById((TeacherActivityRegistration) registration);
        } else {
            studentRegistrationMapper.updateById((StudentActivityRegistration) registration);
        }
    }

    private long countActiveRegistration(Long activityId, Long userId) {
        if (currentType() == UserType.TEACHER) {
            return teacherRegistrationMapper.selectCount(new LambdaQueryWrapper<TeacherActivityRegistration>()
                    .eq(TeacherActivityRegistration::getActivityId, activityId)
                    .eq(TeacherActivityRegistration::getUserId, userId)
                    .ne(TeacherActivityRegistration::getStatus, "cancelled"));
        }
        return studentRegistrationMapper.selectCount(new LambdaQueryWrapper<StudentActivityRegistration>()
                .eq(StudentActivityRegistration::getActivityId, activityId)
                .eq(StudentActivityRegistration::getUserId, userId)
                .ne(StudentActivityRegistration::getStatus, "cancelled"));
    }

    private ActivityRegistration selectActiveRegistration(Long activityId, Long userId) {
        if (currentType() == UserType.TEACHER) {
            return teacherRegistrationMapper.selectOne(new LambdaQueryWrapper<TeacherActivityRegistration>()
                    .eq(TeacherActivityRegistration::getActivityId, activityId)
                    .eq(TeacherActivityRegistration::getUserId, userId)
                    .ne(TeacherActivityRegistration::getStatus, "cancelled"));
        }
        return studentRegistrationMapper.selectOne(new LambdaQueryWrapper<StudentActivityRegistration>()
                .eq(StudentActivityRegistration::getActivityId, activityId)
                .eq(StudentActivityRegistration::getUserId, userId)
                .ne(StudentActivityRegistration::getStatus, "cancelled"));
    }

    private ActivityVO convertToVO(Activity activity) {
        ActivityVO vo = new ActivityVO();
        vo.setId(activity.getId());
        vo.setCreateTime(activity.getCreateTime());
        vo.setUpdateTime(activity.getUpdateTime());
        vo.setOrganizerId(activity.getOrganizerId());
        vo.setTitle(activity.getTitle());
        vo.setCover(activity.getCover());
        vo.setDescription(activity.getDescription());
        vo.setLocation(activity.getLocation());
        vo.setStartTime(activity.getStartTime());
        vo.setEndTime(activity.getEndTime());
        vo.setMaxParticipants(activity.getMaxParticipants());
        vo.setCurrentParticipants(activity.getCurrentParticipants());
        vo.setStatus(activity.getStatus());
        vo.setOrganizerName(activity.getOrganizerName());
        vo.setParticipantCount(activity.getCurrentParticipants());
        return vo;
    }
}
