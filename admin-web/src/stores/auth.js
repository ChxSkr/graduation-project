const TOKEN_KEY = 'admin_token'
const USER_KEY = 'admin_user'

/**
 * 管理员登录态管理（localStorage 持久化）
 */

export function saveLogin(token, userInfo) {
  localStorage.setItem(TOKEN_KEY, token)
  localStorage.setItem(USER_KEY, JSON.stringify(userInfo))
}

export function getToken() {
  return localStorage.getItem(TOKEN_KEY) || ''
}

export function getUserInfo() {
  try {
    return JSON.parse(localStorage.getItem(USER_KEY) || 'null')
  } catch {
    return null
  }
}

/** 是否已登录且为管理员 */
export function isAdminLoggedIn() {
  const user = getUserInfo()
  return !!getToken() && !!user && user.role === 'ADMIN'
}

export function logout() {
  localStorage.removeItem(TOKEN_KEY)
  localStorage.removeItem(USER_KEY)
}
