import { http } from './request'

/**
 * 课表管理 API 封装
 * 后端前缀：/api/admin/course（需管理员登录态）
 * 课表由管理员按班级统一导入；教师的调课申请由管理员审批，通过后自动更新课表。
 */

// ---------------- 课表导入 ----------------

/** 按班级导入课表（grade/major 定位班级，courses 为课程列表） */
export function importCourses(payload) {
  return http.post('/admin/course/import', payload)
}

/** 查看指定班级的课表 */
export function listClassCourses(grade, major) {
  const params = new URLSearchParams({ grade, major })
  return http.get(`/admin/course/list?${params.toString()}`)
}

// ---------------- 调课审批 ----------------

/** 调课申请列表（status 可选：pending / approved / rejected，缺省全部） */
export function listCourseChanges(status) {
  const params = new URLSearchParams()
  if (status) params.set('status', status)
  const query = params.toString()
  return http.get(`/admin/course/change/list${query ? '?' + query : ''}`)
}

/** 审批调课申请（approved=true 通过，false 驳回；通过后自动更新课表） */
export function reviewCourseChange(id, approved, remark) {
  return http.put(`/admin/course/change/${id}/review`, { approved, remark: remark || '' })
}
