import { HttpClient } from '../HttpClient';
import { LeaveVO, LeaveReviewRequest } from '../../models/Leave';

/**
 * 请假相关 API（教师端审批）
 */
export class LeaveApi {
  /** 教师端获取请假列表（status 可选：pending/approved/rejected，缺省全部） */
  static listTeacherLeaves(status?: string): Promise<LeaveVO[]> {
    const params: Record<string, Object> = {};
    if (status !== undefined && status !== '') {
      params['status'] = status as Object;
    }
    return HttpClient.get<LeaveVO[]>('/leave/teacher/list', params);
  }

  /** 审批请假（教师） */
  static reviewLeave(id: number, approved: boolean, remark?: string): Promise<void> {
    const body: LeaveReviewRequest = { approved: approved, remark: remark ?? '' };
    return HttpClient.put<void>(`/leave/${id}/review`, JSON.parse(JSON.stringify(body)));
  }
}