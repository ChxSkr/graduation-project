package com.campus.life.service;

import com.baomidou.mybatisplus.extension.service.IService;
import com.campus.life.dto.ActivityCreateRequest;
import com.campus.life.dto.ActivityRegisterRequest;
import com.campus.life.dto.ActivityVO;
import com.campus.life.entity.Activity;

import java.util.List;

public interface ActivityService extends IService<Activity> {

    ActivityVO createActivity(Long userId, ActivityCreateRequest request);

    List<ActivityVO> getActivityList(String status);

    ActivityVO registerActivity(Long userId, ActivityRegisterRequest request);

    void cancelRegistration(Long userId, Long activityId);
}