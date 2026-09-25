import { HttpClient } from '../HttpClient';
import { Course } from '../../models/Course';

/**
 * 课程表相关 API（只读）
 * 课表由管理员统一导入，学生只读；教师如需调整上课时间/地点须提交调课申请（见 CourseChangeApi）。
 */
export class CourseApi {
  /** 获取所有课程 */
  static list(): Promise<Course[]> {
    return HttpClient.get<Course[]>('/course/list');
  }

  /** 获取某周某天的课程 */
  static listByDay(dayOfWeek: number, week: number): Promise<Course[]> {
    const params: Record<string, Object> = {
      'dayOfWeek': dayOfWeek as Object,
      'week': week as Object
    };
    return HttpClient.get<Course[]>('/course/listByDay', params);
  }

  /** 获取某周所有课程 */
  static listByWeek(week: number): Promise<Course[]> {
    const params: Record<string, Object> = {
      'week': week as Object
    };
    return HttpClient.get<Course[]>('/course/listByWeek', params);
  }

  /** 获取详情 */
  static detail(id: number): Promise<Course> {
    return HttpClient.get<Course>(`/course/${id}`);
  }
}
