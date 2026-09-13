import { http } from './request'

/**
 * 管理后台 API 封装
 */

/** 登录（复用 /auth/login，前端校验 ADMIN 角色） */
export function login(studentId, password) {
  return http.post('/auth/login', { studentId, password })
}

/** 用户统计 */
export function getUserStats() {
  return http.get('/admin/users/stats')
}

/** 分页用户列表 */
export function pageUsers(current, size, keyword) {
  const query = `current=${current}&size=${size}` + (keyword ? `&keyword=${encodeURIComponent(keyword)}` : '')
  return http.get(`/admin/users?${query}`)
}

/** 批量导入用户 */
export function importUsers(users) {
  return http.post('/admin/users/import', { users })
}

/** 重置用户密码（重置后用户首次登录须改密） */
export function resetPassword(userId, password) {
  return http.put(`/admin/users/${userId}/password`, { password })
}

/** 启用/禁用账号 */
export function updateUserStatus(userId, status) {
  return http.put(`/admin/users/${userId}/status`, { status })
}
