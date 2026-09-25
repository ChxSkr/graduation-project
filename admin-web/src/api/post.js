import { http } from './request'

/**
 * 校园广场动态管理 API 封装
 * 后端前缀：/api/admin/post（需管理员登录态）
 *
 * 动态分存 student_post / teacher_post 两套表，且两表主键各自自增会撞号，
 * 因此列表与详情都必须带 userType（STUDENT / TEACHER）指明查哪套表。
 * 管理端不做匿名脱敏：匿名动态在此展示真实作者（姓名 + 学号/工号）。
 */

/**
 * 动态分页列表
 * @param {number} current 页码
 * @param {number} size 每页条数
 * @param {object} options { userType, keyword, anonymous }
 *        anonymous：1-只看匿名，0-只看实名，''-全部
 */
export function pagePosts(current, size, { userType = 'STUDENT', keyword = '', anonymous = '' } = {}) {
  const params = new URLSearchParams({ current, size, userType })
  if (keyword) params.set('keyword', keyword)
  if (anonymous !== '' && anonymous !== null && anonymous !== undefined) {
    params.set('anonymous', anonymous)
  }
  return http.get(`/admin/post/list?${params.toString()}`)
}

/** 动态详情（完整内容 + 配图 + 评论列表，展示真实作者） */
export function getPostDetail(id, userType = 'STUDENT') {
  return http.get(`/admin/post/${id}?userType=${encodeURIComponent(userType)}`)
}
