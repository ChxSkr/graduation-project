import { HttpClient } from '../HttpClient';
import { HomeworkVO, HomeworkCreateRequest } from '../../models/Homework';

/**
 * 作业相关 API（教师端）
 */
export class HomeworkApi {
  /** 获取某课程作业列表（含提交数） */
  static listCourseHomeworks(courseId: number): Promise<HomeworkVO[]> {
    return HttpClient.get<HomeworkVO[]>(`/homework/course/${courseId}`);
  }

  /** 创建作业（教师） */
  static createHomework(req: HomeworkCreateRequest): Promise<HomeworkVO> {
    return HttpClient.post<HomeworkVO>('/homework', JSON.parse(JSON.stringify(req)));
  }
}