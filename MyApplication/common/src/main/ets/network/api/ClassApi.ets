import { HttpClient } from '../HttpClient';
import { ClassInfo, ClassMember } from '../../models/ClassInfo';

/**
 * 班级相关 API
 *
 * 学生：myClass() 取本班信息、myClassmates() 取同班同学（手机号/邮箱已脱敏）
 * 教师：myTeachingClasses() 取所教班级列表
 * 双方共用：classStudents(classId) 取班级学生名单（后端按身份校验可见范围）
 */
export class ClassApi {
  /** 学生：我的班级（未分班时后端返回 2003） */
  static myClass(): Promise<ClassInfo> {
    return HttpClient.get<ClassInfo>('/class/my');
  }

  /** 学生：同班同学（含本人，isSelf=true） */
  static myClassmates(): Promise<ClassMember[]> {
    return HttpClient.get<ClassMember[]>('/class/my/students');
  }

  /** 教师：我所教的班级 */
  static myTeachingClasses(): Promise<ClassInfo[]> {
    return HttpClient.get<ClassInfo[]>('/class/teacher/mine');
  }

  /** 班级学生名单（学生限本班、教师限所授班级） */
  static classStudents(classId: number): Promise<ClassMember[]> {
    return HttpClient.get<ClassMember[]>(`/class/${classId}/students`);
  }
}
