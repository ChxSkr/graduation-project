import { getToken, logout } from '../stores/auth'
import { ElMessage } from 'element-plus'

/**
 * 统一请求封装（fetch）
 * - 自动注入 Authorization: Bearer <token>
 * - 统一解析后端 Result<T> 结构（code 200/201 视为成功）
 * - 401 自动清除登录态并跳转登录页
 */

/** 发起原始请求，返回未解析的 Response（供下载等场景复用） */
async function rawRequest(method, path, body) {
  const headers = { 'Content-Type': 'application/json' }
  const token = getToken()
  if (token) {
    headers['Authorization'] = 'Bearer ' + token
  }

  const options = { method, headers }
  if (body !== undefined) {
    options.body = JSON.stringify(body)
  }

  let resp
  try {
    resp = await fetch('/api' + path, options)
  } catch {
    throw new Error('网络连接失败，请检查后端服务是否启动')
  }

  if (resp.status === 401) {
    logout()
    ElMessage.error('登录已过期，请重新登录')
    window.location.href = '/login'
    throw new Error('未登录或登录已过期')
  }
  return resp
}

async function request(method, path, body) {
  const resp = await rawRequest(method, path, body)

  let result
  try {
    result = await resp.json()
  } catch {
    throw new Error(`请求失败 (${resp.status})`)
  }

  if (result.code !== 200 && result.code !== 201) {
    throw new Error(result.message || '业务处理失败')
  }
  return result.data
}

/**
 * 下载接口：后端出错时仍返回 JSON，此处按内容类型分流，保证错误信息可见
 * @returns {Promise<{blob: Blob, filename: string}>}
 */
async function download(path) {
  const resp = await rawRequest('GET', path)
  const contentType = resp.headers.get('Content-Type') || ''

  if (contentType.includes('application/json')) {
    let result
    try {
      result = await resp.json()
    } catch {
      throw new Error(`导出失败 (${resp.status})`)
    }
    throw new Error(result.message || '导出失败')
  }
  if (!resp.ok) {
    throw new Error(`导出失败 (${resp.status})`)
  }

  const disposition = resp.headers.get('Content-Disposition') || ''
  const matched = /filename="?([^";]+)"?/.exec(disposition)
  return {
    blob: await resp.blob(),
    filename: matched ? matched[1] : 'export.csv'
  }
}

export const http = {
  get: (path) => request('GET', path),
  post: (path, body) => request('POST', path, body),
  put: (path, body) => request('PUT', path, body),
  delete: (path) => request('DELETE', path),
  download
}
