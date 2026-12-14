import { Course } from '@campus/common';
import { Logger } from '@campus/common';
import { DateUtil } from '@campus/common';
import { CourseApi } from '@campus/common';
import { ApiError } from '@campus/common';

/**
 * 课表视图模型（只读）
 * 课表由管理员统一导入，学生只读；教师调整上课时间/地点走调课申请，不在此处理。
 */
@Observed
export class ScheduleViewModel {
  courseList: Course[] = [];
  currentWeek: number = 1;
  selectedDay: number = 1;
  isLoading: boolean = false;
  totalWeeks: number = 20;

  constructor() {
    this.currentWeek = DateUtil.getCurrentWeek();
    this.selectedDay = DateUtil.getCurrentDayOfWeek();
  }

  /**
   * 从后端加载所有课程
   */
  async loadCourses(): Promise<void> {
    this.isLoading = true;
    try {
      const list = await CourseApi.list();
      this.courseList = list;
      Logger.info('Loaded ' + this.courseList.length + ' courses');
    } catch (e) {
      this.handleApiError(e, 'loadCourses');
    } finally {
      this.isLoading = false;
    }
  }

  /**
   * 获取某周某天的课程（基于内存中的 courseList 过滤）
   */
  getCoursesByDay(day: number): Course[] {
    return this.courseList.filter(c =>
      c.dayOfWeek === day &&
      this.currentWeek >= c.weekStart &&
      this.currentWeek <= c.weekEnd
    );
  }

  getCourseAt(day: number, section: number): Course | null {
    const courses = this.getCoursesByDay(day);
    for (const c of courses) {
      if (section >= c.startSection && section <= c.endSection) {
        return c;
      }
    }
    return null;
  }

  /**
   * 根据 ID 获取课程（优先从内存找）
   */
  getCourseById(id: string): Course | undefined {
    return this.courseList.find(c => String(c.id) === String(id));
  }

  setCurrentWeek(week: number): void {
    if (week >= 1 && week <= this.totalWeeks) {
      this.currentWeek = week;
    }
  }

  setSelectedDay(day: number): void {
    if (day >= 1 && day <= 7) {
      this.selectedDay = day;
    }
  }

  nextWeek(): void {
    if (this.currentWeek < this.totalWeeks) {
      this.currentWeek++;
    }
  }

  prevWeek(): void {
    if (this.currentWeek > 1) {
      this.currentWeek--;
    }
  }

  /**
   * 统一错误处理
   */
  private handleApiError(e: Object, methodName: string): void {
    const err = e as ApiError;
    Logger.error(`${methodName} failed: code=${err?.code ?? 'unknown'} msg=${err?.message ?? JSON.stringify(e)}`);
  }
}
