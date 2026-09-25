package com.campus.life.dto;

import lombok.Data;

import java.util.List;

/**
 * 「我的社团」聚合响应
 * 学生端一个请求取回三块数据：我提交的创建申请、我提交的加入申请、我任社长的社团（含待审加入申请）
 */
@Data
public class MyClubBundleVO {

    private List<ClubCreationVO> creations;

    private List<ClubJoinVO> joined;

    private List<PresidedClubVO> presided;
}
