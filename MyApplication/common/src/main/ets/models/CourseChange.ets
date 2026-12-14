/**
 * 调课申请相关模型（教师申请更改上课时间 / 上课地点）
 */
export interface CourseChangeVO {
  id: string;
  teacherId?: string;
  teacherName?: string;
  courseId: string;
  courseName?: string;
  oldDayOfWeek?: number;
  oldStartSection?: number;
  oldEndSection?: number;
  oldClassroom?: string;
  newDayOfWeek?: number;
  newStartSection?: number;
  newEndSection?: number;
  newClassroom?: string;
  reason?: string;
  /** 状态：pending-待审批，approved-已通过，rejected-已驳回 */
  status: string;
  approverId?: string;
  approverName?: string;
  reviewRemark?: string;
  createTime?: string;
  updateTime?: string;
}

/** 调课申请请求 */
export interface CourseChangeApplyRequest {
  courseId: number;
  newDayOfWeek?: number;
  newStartSection?: number;
  newEndSection?: number;
  newClassroom?: string;
  reason: string;
}
