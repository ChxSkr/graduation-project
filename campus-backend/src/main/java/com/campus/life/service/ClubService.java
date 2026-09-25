package com.campus.life.service;

import com.baomidou.mybatisplus.extension.service.IService;
import com.campus.life.dto.ClubDetailVO;
import com.campus.life.dto.ClubVO;
import com.campus.life.dto.MyClubBundleVO;
import com.campus.life.dto.TeacherOptionVO;
import com.campus.life.entity.Club;

import java.util.List;

/**
 * 社团服务
 * 社团成立走「创建申请 + 管理员审核」（见 ClubCreationService）；
 * 加入社团走「加入申请 + 社长审核」，成员状态存于 student_club_member。
 */
public interface ClubService extends IService<Club> {

    /**
     * 社团列表（仅返回已成立社团），keyword 匹配名称、category 精确匹配
     */
    List<ClubVO> getClubList(String keyword, String category);

    /**
     * 全部社团（管理端查看用，含停用社团）；keyword 匹配名称，status 为空表示不筛选
     */
    List<ClubVO> listAllForAdmin(String keyword, Integer status);

    /**
     * 社团详情，附带当前用户在该社团的成员状态
     */
    ClubDetailVO getClubDetail(Long userId, Long clubId);

    /**
     * 搜索指导教师（姓名/工号模糊匹配，最多 20 条）
     */
    List<TeacherOptionVO> searchTeachers(String keyword);

    /**
     * 提交加入申请（仅学生，落 pending 状态，等待社长审核）
     */
    void applyJoin(Long userId, Long clubId);

    /**
     * 退出社团（社长不可退出；退出只改状态，不做逻辑删除）
     */
    void leaveClub(Long userId, Long clubId);

    /**
     * 「我的社团」聚合数据：我提交的创建申请、我提交的加入申请、我任社长的社团（含待审加入申请）
     */
    MyClubBundleVO getMyClubBundle(Long userId);

    /**
     * 社长审批加入申请
     */
    void reviewJoinRequest(Long presidentId, Long clubId, Long applicantUserId, boolean approved, String remark);
}
