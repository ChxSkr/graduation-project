import { HttpClient } from '../HttpClient';
import { CourseChangeVO, CourseChangeApplyRequest } from '../../models/CourseChange';

/**
 * 调课申请相关 API（教师端）
 * 说明：课表由管理员统一导入，教师无权直接修改，只能提交调课申请。
 */
export class CourseChangeApi {
  /** 提交调课申请 */
  static apply(params: CourseChangeApplyRequest): Promise<CourseChangeVO> {
    return HttpClient.post<CourseChangeVO>('/course/change/apply', JSON.parse(JSON.stringify(params)));
  }

  /** 我的调课申请 */
  static my(): Promise<CourseChangeVO[]> {
    return HttpClient.get<CourseChangeVO[]>('/course/change/my');
  }
}
