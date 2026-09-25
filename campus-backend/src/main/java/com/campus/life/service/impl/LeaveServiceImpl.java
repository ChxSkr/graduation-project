package com.campus.life.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.campus.life.common.BusinessException;
import com.campus.life.common.ResultCode;
import com.campus.life.common.IdentityUser;
import com.campus.life.dto.LeaveApplyRequest;
import com.campus.life.dto.LeaveVO;
import com.campus.life.entity.LeaveApplication;
import com.campus.life.mapper.LeaveApplicationMapper;
import com.campus.life.service.IdentityService;
import com.campus.life.service.LeaveService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.util.List;
import java.util.stream.Collectors;

/**
 * 请假服务实现
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class LeaveServiceImpl extends ServiceImpl<LeaveApplicationMapper, LeaveApplication> implements LeaveService {

    private final IdentityService identityService;

    @Override
    @Transactional(rollbackFor = Exception.class)
    public LeaveVO applyLeave(Long userId, LeaveApplyRequest request) {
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
        save(leave);

        log.info("申请请假 | userId={} | leaveId={} | type={}", userId, leave.getId(), leave.getType());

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
    public List<LeaveVO> listLeaves(String status) {
        LambdaQueryWrapper<LeaveApplication> wrapper = new LambdaQueryWrapper<LeaveApplication>()
                .orderByDesc(LeaveApplication::getCreateTime);
        if (status != null && !status.isEmpty()) {
            wrapper.eq(LeaveApplication::getStatus, status);
        }
        List<LeaveApplication> list = list(wrapper);
        return list.stream()
                .map(l -> {
                    IdentityUser user = identityService.findById(l.getUserId(), null);
                    String userName = user != null ? user.getName() : null;
                    return toVO(l, userName);
                })
                .collect(Collectors.toList());
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void reviewLeave(Long teacherId, Long leaveId, boolean approved, String remark) {
        LeaveApplication leave = getById(leaveId);
        if (leave == null) {
            throw new BusinessException(ResultCode.LEAVE_NOT_EXIST);
        }

        if (!"pending".equals(leave.getStatus())) {
            throw new BusinessException(ResultCode.LEAVE_ALREADY_REVIEWED);
        }

        leave.setTeacherId(teacherId);
        leave.setStatus(approved ? "approved" : "rejected");
        leave.setReviewRemark(remark);
        updateById(leave);

        log.info("审批请假 | teacherId={} | leaveId={} | approved={}", teacherId, leaveId, approved);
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