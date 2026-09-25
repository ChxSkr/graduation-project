package com.campus.life.service;

import com.baomidou.mybatisplus.extension.service.IService;
import com.campus.life.dto.ClubCreationApplyRequest;
import com.campus.life.dto.ClubCreationVO;
import com.campus.life.entity.ClubCreationRequest;

import java.util.List;

/**
 * 社团创建申请服务
 * 学生提交申请（含指导教师）→ 管理员审核 → 通过后成立社团（club 落库 + 申请人成为社长）
 */
public interface ClubCreationService extends IService<ClubCreationRequest> {

    /**
     * 提交社团创建申请
     */
    ClubCreationVO apply(Long userId, ClubCreationApplyRequest request);

    /**
     * 我提交的创建申请
     */
    List<ClubCreationVO> listMine(Long userId);

    /**
     * 全部创建申请（管理端），status 为空表示不筛选
     */
    List<ClubCreationVO> listAll(String status);

    /**
     * 管理员审核创建申请；通过后成立社团并写入社长成员行
     */
    void review(Long adminId, Long id, boolean approved, String remark);
}
