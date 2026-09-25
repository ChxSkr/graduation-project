/**
 * 班级模型
 * 对应后端 class_info 表（/api/class、/api/admin/class）
 */

/** 班级信息 */
export interface ClassInfo {
  id: number;
  /** 班级名称，如 2021级软件工程 */
  className: string;
  /** 年级 */
  grade: string;
  /** 专业 */
  major: string;
  /** 所属学院 */
  college?: string;
  /** 辅导员姓名 */
  counselor?: string;
  /** 备注 */
  remark?: string;
  /** 班级人数 */
  studentCount?: number;
  /** 班级课表课程门数（教师视角） */
  courseCount?: number;
  createTime?: string;
}

/** 班级成员（学生） */
export interface ClassMember {
  /** 学生主键 */
  id: number;
  /** 学号 */
  studentId: string;
  name: string;
  college?: string;
  major?: string;
  grade?: string;
  avatar?: string;
  /** 当前所属班级名称 */
  className?: string;
  /** 手机号（同学视角已脱敏，形如 138****8888） */
  phone?: string;
  /** 邮箱（同学视角已脱敏） */
  email?: string;
  /** 是否为当前登录用户本人 */
  isSelf?: boolean;
}
