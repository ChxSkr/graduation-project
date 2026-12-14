import { HttpClient } from '../HttpClient';
import {
  ClubVO,
  ClubDetailVO,
  ClubCreationVO,
  ClubCreationApplyRequest,
  MyClubBundleVO,
  ClubReviewRequest,
  TeacherOption
} from '../../models/Club';

/**
 * 社团相关 API（学生端）
 * 社团成立走「创建申请 + 管理员审核」，加入社团走「加入申请 + 社长审核」。
 */
export class ClubApi {
  /** 社团列表；keyword 匹配名称，category 精确匹配分类 */
  static list(keyword?: string, category?: string): Promise<ClubVO[]> {
    const params: Record<string, Object> = {};
    if (keyword !== undefined && keyword !== '') {
      params['keyword'] = keyword;
    }
    if (category !== undefined && category !== '') {
      params['category'] = category;
    }
    return HttpClient.get<ClubVO[]>('/clubs', params);
  }

  /** 社团详情（含当前用户的成员状态） */
  static detail(id: number): Promise<ClubDetailVO> {
    return HttpClient.get<ClubDetailVO>('/clubs/' + id);
  }

  /** 搜索指导教师（姓名/工号模糊匹配） */
  static searchTeachers(keyword: string): Promise<TeacherOption[]> {
    const params: Record<string, Object> = {};
    if (keyword !== '') {
      params['keyword'] = keyword;
    }
    return HttpClient.get<TeacherOption[]>('/clubs/teachers', params);
  }

  /** 提交社团创建申请 */
  static applyCreation(body: ClubCreationApplyRequest): Promise<ClubCreationVO> {
    return HttpClient.post<ClubCreationVO>('/clubs/creation/apply', JSON.parse(JSON.stringify(body)));
  }

  /** 我提交的社团创建申请 */
  static myCreations(): Promise<ClubCreationVO[]> {
    return HttpClient.get<ClubCreationVO[]>('/clubs/creation/my');
  }

  /** 提交加入社团申请（待社长审核） */
  static applyJoin(clubId: number): Promise<void> {
    return HttpClient.post<void>('/clubs/' + clubId + '/join');
  }

  /** 我的社团：创建申请 / 加入申请 / 我任社长的社团（含待审加入申请） */
  static myBundle(): Promise<MyClubBundleVO> {
    return HttpClient.get<MyClubBundleVO>('/clubs/my');
  }

  /** 社长审批加入申请 */
  static reviewJoinRequest(clubId: number, userId: number, approved: boolean, remark?: string): Promise<void> {
    const body: ClubReviewRequest = { approved: approved, remark: remark ?? '' };
    return HttpClient.put<void>(
      '/clubs/' + clubId + '/join-request/' + userId + '/review',
      JSON.parse(JSON.stringify(body))
    );
  }

  /** 退出社团 */
  static leave(clubId: number): Promise<void> {
    return HttpClient.delete<void>('/clubs/' + clubId + '/leave');
  }
}
