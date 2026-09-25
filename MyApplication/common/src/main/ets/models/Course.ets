export interface Course {
  id: string;
  name: string;
  teacher: string;
  classroom: string;
  dayOfWeek: number;      // 1-7, 1=周一
  startSection: number;   // 1-12
  endSection: number;     // 1-12
  weekStart: number;
  weekEnd: number;
  color: string;
  /** 学分：仅学生课表（student_course）返回，教师课表（teacher_course）无此字段 */
  credit?: number;
  remark?: string;
  /** 授课班级：仅教师课表（teacher_course）返回 */
  className?: string;
}
