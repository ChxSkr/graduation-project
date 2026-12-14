/**
 * 社团相关模型
 * 对应后端 /api/clubs（社团浏览、创建申请、加入申请、社长审批）与 /api/admin/club（管理员审核）
 *
 * 口径说明：
 * - 社团状态 status：1-正常（已成立）/ 0-停用
 * - 申请状态 status：pending-待审核 / approved-已通过 / rejected-已驳回
 * - 成员状态 joinedStatus：pending-待社长审核 / approved-已加入 / rejected-已驳回 / left-已退出
 */

/** 社团（列表项） */
export interface ClubVO {
  id: number;
  name: string;
  logo?: string;
  category?: string;
  description?: string;
  /** 社长ID */
  presidentId?: number;
  /** 社长姓名 */
  presidentName?: string;
  /** 指导教师ID */
  teacherId?: number;
  /** 指导教师姓名 */
  teacherName?: string;
  /** 成员数量 */
  members?: number;
  memberCount?: number;
  /** 状态：1-正常（已成立）/ 0-停用 */
  status: number;
  createTime?: string;
}

/** 社团详情 */
export interface ClubDetailVO {
  id: number;
  name: string;
  logo?: string;
  category?: string;
  description?: string;
  status: number;
  memberCount?: number;
  presidentId?: number;
  presidentName?: string;
  teacherId?: number;
  teacherName?: string;
  /** 当前用户在该社团的成员状态：pending/approved/rejected/left，未加入时后端不返回该字段 */
  joinedStatus?: string;
}

/** 指导教师候选项 */
export interface TeacherOption {
  id: number;
  /** 工号 */
  employeeId?: string;
  name: string;
  college?: string;
  title?: string;
}

/** 社团创建申请请求 */
export interface ClubCreationApplyRequest {
  clubName: string;
  category?: string;
  description?: string;
  logo?: string;
  teacherId: number;
  reason?: string;
}

/** 社团创建申请（我的申请 / 管理端列表） */
export interface ClubCreationVO {
  id: number;
  applicantId?: number;
  applicantName?: string;
  clubName: string;
  category?: string;
  description?: string;
  logo?: string;
  teacherId?: number;
  teacherName?: string;
  reason?: string;
  /** pending/approved/rejected */
  status: string;
  reviewerId?: number;
  reviewerName?: string;
  reviewRemark?: string;
  /** 审核通过后成立的社团ID */
  createdClubId?: number;
  createTime?: string;
  updateTime?: string;
}

/** 我提交的加入申请 */
export interface ClubJoinVO {
  id: number;
  clubId: number;
  clubName?: string;
  clubCategory?: string;
  /** 我在该社团的角色：president/member */
  role?: string;
  /** pending/approved/rejected/left */
  status: string;
  applyTime?: string;
  joinTime?: string;
}

/** 待社长审核的加入申请 */
export interface JoinRequestVO {
  userId: number;
  userName?: string;
  studentId?: string;
  college?: string;
  applyTime?: string;
}

/** 我任社长的社团 */
export interface PresidedClubVO {
  clubId: number;
  clubName: string;
  category?: string;
  memberCount?: number;
  pendingMembers: JoinRequestVO[];
}

/** 「我的社团」聚合响应 */
export interface MyClubBundleVO {
  creations: ClubCreationVO[];
  joined: ClubJoinVO[];
  presided: PresidedClubVO[];
}

/** 审批请求（社长审批加入申请 / 管理员审核创建申请共用） */
export interface ClubReviewRequest {
  approved: boolean;
  remark?: string;
}
