/**
 * 作业相关模型（教师端作业管理）
 */
export interface HomeworkVO {
  id: string;
  courseId: string;
  courseName: string;
  teacherId?: string;
  title: string;
  content: string;
  /** 作业类型：assignment/paper/report */
  type: string;
  /** 截止时间 */
  deadline: string;
  attachments?: string;
  /** 状态：published/closed */
  status: string;
  teacherName?: string;
  /** 提交数 */
  submissionCount: number;
}

/** 创建作业请求 */
export interface HomeworkCreateRequest {
  courseId: string;
  courseName: string;
  title: string;
  content: string;
  /** 作业类型：assignment/paper/report */
  type: string;
  /** 截止时间 */
  deadline: string;
}