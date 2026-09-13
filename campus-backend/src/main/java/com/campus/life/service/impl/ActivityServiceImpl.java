package com.campus.life.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.campus.life.common.BusinessException;
import com.campus.life.common.ResultCode;
import com.campus.life.dto.ActivityCreateRequest;
import com.campus.life.dto.ActivityRegisterRequest;
import com.campus.life.dto.ActivityVO;
import com.campus.life.entity.Activity;
import com.campus.life.entity.ActivityRegistration;
import com.campus.life.entity.SysUser;
import com.campus.life.mapper.ActivityMapper;
import com.campus.life.mapper.ActivityRegistrationMapper;
import com.campus.life.mapper.SysUserMapper;
import com.campus.life.service.ActivityService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.time.LocalDateTime;
import java.util.List;
import java.util.UUID;
import java.util.stream.Collectors;

@Slf4j
@Service
@RequiredArgsConstructor
public class ActivityServiceImpl extends ServiceImpl<ActivityMapper, Activity> implements ActivityService {

    private final ActivityRegistrationMapper activityRegistrationMapper;
    private final SysUserMapper sysUserMapper;

    @Override
    @Transactional(rollbackFor = Exception.class)
    public ActivityVO createActivity(Long userId, ActivityCreateRequest request) {
        SysUser user = sysUserMapper.selectById(userId);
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

        Long count = activityRegistrationMapper.selectCount(new LambdaQueryWrapper<ActivityRegistration>()
                .eq(ActivityRegistration::getActivityId, request.getActivityId())
                .eq(ActivityRegistration::getUserId, userId)
                .ne(ActivityRegistration::getStatus, "cancelled"));
        if (count > 0) {
            throw new BusinessException(ResultCode.ACTIVITY_ALREADY_REGISTERED);
        }

        SysUser user = sysUserMapper.selectById(userId);
        if (user == null) {
            throw new BusinessException(ResultCode.USER_NOT_EXIST);
        }

        ActivityRegistration registration = new ActivityRegistration();
        registration.setActivityId(request.getActivityId());
        registration.setUserId(userId);
        registration.setUserName(user.getName());
        registration.setStudentId(user.getStudentId());
        registration.setStatus("registered");
        registration.setTicketCode(UUID.randomUUID().toString().replace("-", "").substring(0, 12).toUpperCase());
        activityRegistrationMapper.insert(registration);

        activity.setCurrentParticipants(activity.getCurrentParticipants() + 1);
        updateById(activity);

        log.info("活动报名成功 | userId={} | activityId={}", userId, activity.getId());
        return convertToVO(activity);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void cancelRegistration(Long userId, Long activityId) {
        ActivityRegistration registration = activityRegistrationMapper.selectOne(new LambdaQueryWrapper<ActivityRegistration>()
                .eq(ActivityRegistration::getActivityId, activityId)
                .eq(ActivityRegistration::getUserId, userId)
                .ne(ActivityRegistration::getStatus, "cancelled"));
        if (registration == null) {
            throw new BusinessException(ResultCode.ACTIVITY_NOT_REGISTERED);
        }

        registration.setStatus("cancelled");
        activityRegistrationMapper.updateById(registration);

        Activity activity = getById(activityId);
        if (activity != null) {
            activity.setCurrentParticipants(Math.max(0, activity.getCurrentParticipants() - 1));
            updateById(activity);
        }

        log.info("取消活动报名 | userId={} | activityId={}", userId, activityId);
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