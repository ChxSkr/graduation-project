/**
 * 请假相关模型（教师端请假审批）
 */
export interface LeaveVO {
  id: string;
  userId?: string;
  courseName?: string;
  /** 审批教师ID（辅导员） */
  teacherId?: string;
  /** 辅导员教师ID */
  counselorId?: string;
  /** 课程授课教师ID（只读同步对象） */
  courseTeacherId?: string;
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

/** 学生请假申请请求 */
export interface LeaveApplyRequest {
  /** 课程 ID（后端必填） */
  courseId: number;
  /** 课程名称（后端必填） */
  courseName: string;
  /** 请假类型：personal/sick/official */
  type: string;
  reason: string;
  /** 开始日期 YYYY-MM-DD */
  startDate: string;
  /** 结束日期 YYYY-MM-DD */
  endDate: string;
  /** 请假天数 */
  duration: number;
}