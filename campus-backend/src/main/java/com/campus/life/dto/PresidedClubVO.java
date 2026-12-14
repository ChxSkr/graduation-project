package com.campus.life.dto;

import lombok.Data;

import java.util.List;

/**
 * 「我任社长的社团」展示对象，内嵌待审核加入申请，避免前端多次往返
 */
@Data
public class PresidedClubVO {

    private Long clubId;
    private String clubName;
    private String category;
    private Integer memberCount;

    /** 待社长审核的加入申请 */
    private List<JoinRequestVO> pendingMembers;
}
