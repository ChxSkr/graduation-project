package com.campus.life.service;

import com.campus.life.common.UserType;
import com.campus.life.dto.ConsumeRequest;
import com.campus.life.dto.MonthlySummaryVO;
import com.campus.life.dto.RechargeRequest;
import com.campus.life.entity.CampusCard;
import com.campus.life.entity.CardRecord;

import java.util.List;

/**
 * 校园卡服务接口
 * 校园卡按角色拆为 student_campus_card / teacher_campus_card，内部按当前用户类型派发
 */
public interface CampusCardService {

    /**
     * 获取当前用户的校园卡信息
     */
    CampusCard getCurrentCard();

    /**
     * 为新用户开通校园卡（初始状态：未激活 inactive）
     * userType 用于指定写入学生表还是教师表
     */
    CampusCard createCardForUser(Long userId, String userName, UserType userType);

    /**
     * 激活校园卡（inactive -> normal）
     */
    CampusCard activate();

    /**
     * 充值
     */
    CampusCard recharge(RechargeRequest request);

    /**
     * 消费
     */
    CampusCard consume(ConsumeRequest request);

    /**
     * 挂失 / 解挂
     */
    CampusCard toggleLostStatus();

    /**
     * 获取当前用户消费记录列表（可按类型筛选）
     * @param type all/recharge/consume
     */
    List<CardRecord> listRecords(String type);

    /**
     * 获取月度统计
     */
    List<MonthlySummaryVO> getMonthlySummary();
}
