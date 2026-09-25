package com.campus.life.service;

import com.baomidou.mybatisplus.extension.service.IService;
import com.campus.life.dto.LeaveApplyRequest;
import com.campus.life.dto.LeaveVO;
import com.campus.life.entity.LeaveApplication;

import java.util.List;

/**
 * 请假服务接口
 */
public interface LeaveService extends IService<LeaveApplication> {

    /**
     * 申请请假
     *
     * @param userId  用户ID
     * @param request 请假申请请求
     * @return 请假VO
     */
    LeaveVO applyLeave(Long userId, LeaveApplyRequest request);

    /**
     * 获取我的请假申请
     *
     * @param userId 用户ID
     * @return 请假VO列表
     */
    List<LeaveVO> getMyLeaves(Long userId);

    /**
     * 审批请假申请
     *
     * @param teacherId 教师ID
     * @param leaveId   请假申请ID
     * @param approved  是否通过
     * @param remark    审批备注
     */
    void reviewLeave(Long teacherId, Long leaveId, boolean approved, String remark);

    /**
     * 教师端获取请假列表（可筛状态）
     *
     * @param status 可选状态：pending/approved/rejected，为空返回全部
     * @return 请假VO列表
     */
    List<LeaveVO> listLeaves(String status);
}