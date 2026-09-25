import { http } from './request'

/**
 * 管理后台 API 封装
 * 后端前缀：/api/admin（需管理员登录态）
 */

/** 登录（复用 /auth/login，前端校验 ADMIN 角色） */
export function login(account, password) {
  return http.post('/auth/login', { account, password })
}

// ---------------- 统计 ----------------

/** 用户统计（仪表盘） */
export function getUserStats() {
  return http.get('/admin/users/stats')
}

/** 业务数据统计（业务看板） */
export function getBusinessStats() {
  return http.get('/admin/stats/business')
}

// ---------------- 用户管理 ----------------

/** 分页用户列表（userType/status 可选：STUDENT / TEACHER / ADMIN、0 禁用 / 1 正常；college/major 仅对学生的学院/专业字段生效） */
export function pageUsers(current, size, keyword, userType, status, college, major) {
  const params = new URLSearchParams({ current, size })
  if (keyword) params.set('keyword', keyword)
  if (userType) params.set('userType', userType)
  if (status !== undefined && status !== null && status !== '') params.set('status', status)
  if (college) params.set('college', college)
  if (major) params.set('major', major)
  return http.get(`/admin/users?${params.toString()}`)
}

/** 批量导入用户（userType 为请求级角色，缺省由后端按 STUDENT 处理） */
export function importUsers(users, userType) {
  return http.post('/admin/users/import', userType ? { users, userType } : { users })
}

/** 用户详情 */
export function getUserDetail(userId, userType) {
  return http.get(`/admin/users/${userId}${typeQuery(userType)}`)
}

/** 编辑用户资料（账号与密码不在本接口范围内） */
export function updateUser(userId, payload, userType) {
  return http.put(`/admin/users/${userId}${typeQuery(userType)}`, payload)
}

/** 删除用户（逻辑删除） */
export function deleteUser(userId, userType) {
  return http.delete(`/admin/users/${userId}${typeQuery(userType)}`)
}

/** 重置用户密码（重置后用户首次登录须改密） */
export function resetPassword(userId, password, userType) {
  return http.put(`/admin/users/${userId}/password${typeQuery(userType)}`, { password })
}

/** 启用/禁用账号 */
export function updateUserStatus(userId, status, userType) {
  return http.put(`/admin/users/${userId}/status${typeQuery(userType)}`, { status })
}

/** 批量启用/禁用账号（必须指定 userType，避免三表主键撞号误操作） */
export function batchUpdateUserStatus(ids, status, userType) {
  return http.put('/admin/users/batch/status', { ids, status, userType })
}

/** 导出用户列表 CSV（blob + 文件名）；筛选口径与 pageUsers 一致 */
export function exportUsers(keyword, userType, status, college, major) {
  const params = new URLSearchParams()
  if (keyword) params.set('keyword', keyword)
  if (userType) params.set('userType', userType)
  if (status !== undefined && status !== null && status !== '') params.set('status', status)
  if (college) params.set('college', college)
  if (major) params.set('major', major)
  const query = params.toString()
  return http.download(`/admin/users/export${query ? '?' + query : ''}`)
}

// ---------------- 公告管理 ----------------

/** 公告分页（含已下架） */
export function pageNews(current, size, categoryCode, keyword, status) {
  const params = new URLSearchParams({ current, size })
  if (categoryCode) params.set('categoryCode', categoryCode)
  if (keyword) params.set('keyword', keyword)
  if (status !== undefined && status !== null && status !== '') params.set('status', status)
  return http.get(`/admin/news?${params.toString()}`)
}

/** 公告分类列表 */
export function getNewsCategories() {
  return http.get('/admin/news/categories')
}

/** 公告详情（不增加阅读量） */
export function getNewsDetail(id) {
  return http.get(`/admin/news/${id}`)
}

/** 新增公告 */
export function createNews(payload) {
  return http.post('/admin/news', payload)
}

/** 编辑公告 */
export function updateNews(id, payload) {
  return http.put(`/admin/news/${id}`, payload)
}

/** 上架 / 下架 */
export function updateNewsStatus(id, status) {
  return http.put(`/admin/news/${id}/status?status=${status}`)
}

/** 删除公告 */
export function removeNews(id) {
  return http.delete(`/admin/news/${id}`)
}

/** 拼接可选的 userType 查询串 */
function typeQuery(userType) {
  return userType ? `?userType=${encodeURIComponent(userType)}` : ''
}

// ---------------- 操作日志 ----------------

/** 操作日志分页（keyword 匹配操作描述/操作人/请求方法；result：0-失败 1-成功） */
export function pageOperationLogs(current, size, { keyword, module, result, startTime, endTime } = {}) {
  const params = new URLSearchParams({ current, size })
  if (keyword) params.set('keyword', keyword)
  if (module) params.set('module', module)
  if (result !== undefined && result !== null && result !== '') params.set('result', result)
  if (startTime) params.set('startTime', startTime)
  if (endTime) params.set('endTime', endTime)
  return http.get(`/admin/logs?${params.toString()}`)
}

/** 日志模块列表（供筛选下拉） */
export function getOperationLogModules() {
  return http.get('/admin/logs/modules')
}

/**
 * 清理操作日志
 * @param {{before?: string, all?: boolean}} options before 为 'YYYY-MM-DD HH:mm:ss'；all=true 清空全部
 */
export function clearOperationLogs({ before, all } = {}) {
  const params = new URLSearchParams()
  if (before) params.set('before', before)
  if (all) params.set('all', 'true')
  return http.delete(`/admin/logs?${params.toString()}`)
}
