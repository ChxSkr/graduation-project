import { http } from './request'

/**
 * 班级管理 API 封装
 * 后端前缀：/api/admin/class（需管理员登录态，经 AdminGuard 校验）
 * 班级是学生与教师的共同组织维度：学生归属班级（student.class_id），
 * 教师通过课表关联所授班级（teacher_course.class_id）。
 */

/** 分页查询班级（keyword 匹配班级名/专业/年级/辅导员） */
export function pageClasses({ current = 1, size = 10, keyword = '', grade = '', major = '' } = {}) {
  const params = new URLSearchParams({ current, size })
  if (keyword) params.set('keyword', keyword)
  if (grade) params.set('grade', grade)
  if (major) params.set('major', major)
  return http.get(`/admin/class?${params.toString()}`)
}

/** 全部班级（不分页，供下拉使用） */
export function listAllClasses() {
  return http.get('/admin/class/all')
}

/** 班级详情 */
export function getClassDetail(id) {
  return http.get(`/admin/class/${id}`)
}

/** 新增班级 */
export function createClass(payload) {
  return http.post('/admin/class', payload)
}

/** 编辑班级 */
export function updateClass(id, payload) {
  return http.put(`/admin/class/${id}`, payload)
}

/** 删除班级（逻辑删除；班内仍有学生时后端会拒绝） */
export function deleteClass(id) {
  return http.delete(`/admin/class/${id}`)
}

/** 班级学生名单 */
export function listClassStudents(id) {
  return http.get(`/admin/class/${id}/students`)
}

/** 可分班学生候选（同年级同专业，且尚未在本班） */
export function listAssignCandidates(id, keyword) {
  const params = new URLSearchParams()
  if (keyword) params.set('keyword', keyword)
  const query = params.toString()
  return http.get(`/admin/class/${id}/candidates${query ? '?' + query : ''}`)
}

/** 批量将学生分入班级（已在其他班的学生会被移动） */
export function assignStudents(id, studentIds) {
  return http.post(`/admin/class/${id}/students`, { studentIds })
}

/** 将学生移出班级 */
export function removeStudent(id, studentId) {
  return http.delete(`/admin/class/${id}/students/${studentId}`)
}
