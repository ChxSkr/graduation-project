import { HttpClient } from '../HttpClient';
import { LeaveVO, LeaveReviewRequest, LeaveApplyRequest } from '../../models/Leave';

/**
 * 请假相关 API（学生申请 / 辅导员审批 / 课程教师只读同步）
 */
export class LeaveApi {
  /** 学生提交请假申请 */
  static applyLeave(request: LeaveApplyRequest): Promise<LeaveVO> {
    return HttpClient.post<LeaveVO>('/leave/apply', JSON.parse(JSON.stringify(request)));
  }

  /** 学生查询自己的请假记录 */
  static getMyLeaves(): Promise<LeaveVO[]> {
    return HttpClient.get<LeaveVO[]>('/leave/my');
  }

  /** 辅导员端获取待办/已办列表（status 可选：pending/approved/rejected，缺省全部） */
  static listCounselorLeaves(status?: string): Promise<LeaveVO[]> {
    const params: Record<string, Object> = {};
    if (status !== undefined && status !== '') {
      params['status'] = status as Object;
    }
    return HttpClient.get<LeaveVO[]>('/leave/counselor/list', params);
  }

  /** 课程教师端获取同步副本（只读） */
  static listTeacherLeaves(status?: string): Promise<LeaveVO[]> {
    const params: Record<string, Object> = {};
    if (status !== undefined && status !== '') {
      params['status'] = status as Object;
    }
    return HttpClient.get<LeaveVO[]>('/leave/teacher/list', params);
  }

  /** 审批请假（辅导员） */
  static reviewLeave(id: number, approved: boolean, remark?: string): Promise<void> {
    const body: LeaveReviewRequest = { approved: approved, remark: remark ?? '' };
    return HttpClient.put<void>(`/leave/${id}/review`, JSON.parse(JSON.stringify(body)));
  }
}