package com.campus.life.service;

import com.campus.life.dto.CourseChangeApplyRequest;
import com.campus.life.dto.CourseChangeVO;

import java.util.List;

/**
 * 调课申请服务
 * 教师对授课课表提出更改上课时间 / 上课地点的申请，管理员审批；
 * 审批通过后同步更新教师课表与对应班级的学生课表。
 */
public interface CourseChangeService {

    /**
     * 教师提交调课申请
     */
    CourseChangeVO apply(Long teacherId, CourseChangeApplyRequest request);

    /**
     * 教师查看本人提交的调课申请
     */
    List<CourseChangeVO> listMine(Long teacherId);

    /**
     * 管理员查看调课申请（status 为空返回全部）
     */
    List<CourseChangeVO> listAll(String status);

    /**
     * 管理员审批调课申请；通过时同步更新课表
     */
    void review(Long adminId, Long id, boolean approved, String remark);
}
