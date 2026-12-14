import { http } from './request'

/**
 * 社团管理 API 封装
 * 后端前缀：/api/admin/club（需管理员登录态）
 * 学生提交「社团创建申请」（含指导教师）后由管理员审核，通过后自动成立社团并把申请人设为社长。
 */

/** 社团列表（查看当前已有社团，含停用社团；keyword 匹配名称，status 可选：1-正常 / 0-停用） */
export function listClubs(keyword, status) {
  const params = new URLSearchParams()
  if (keyword) params.set('keyword', keyword)
  if (status !== undefined && status !== null && status !== '') params.set('status', status)
  const query = params.toString()
  return http.get(`/admin/club/list${query ? '?' + query : ''}`)
}

/** 社团创建申请列表（status 可选：pending / approved / rejected，缺省全部） */
export function listClubCreations(status) {
  const params = new URLSearchParams()
  if (status) params.set('status', status)
  const query = params.toString()
  return http.get(`/admin/club/creation/list${query ? '?' + query : ''}`)
}

/** 审核社团创建申请（approved=true 通过，false 驳回；通过后自动成立社团） */
export function reviewClubCreation(id, approved, remark) {
  return http.put(`/admin/club/creation/${id}/review`, { approved, remark: remark || '' })
}
