/**
 * 请假相关模型（教师端请假审批）
 */
export interface LeaveVO {
  id: string;
  userId?: string;
  courseName?: string;
  teacherId?: string;
  /** 请假类型：personal/sick/official */
  type: string;
  reason: string;
  startDate: string;
  endDate: string;
  duration: number;
  attachment?: string;
  /** 状态：pending/approved/rejected */
  status: string;
  reviewRemark?: string;
  userName?: string;
}

/** 请假审批请求 */
export interface LeaveReviewRequest {
  approved: boolean;
  remark?: string;
}