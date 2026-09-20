/**
 * 时间展示工具
 *
 * 后端 LocalDateTime 经 Jackson 默认以 ISO 形式返回（如 2026-07-14T13:04:10），
 * 直接渲染会带上字母 T；此处仅在展示层转为「YYYY-MM-DD HH:mm:ss」，
 * 不改动后端全局序列化，避免影响 App 端既有解析逻辑。
 */
export function formatTime(value) {
  if (!value) return '-'
  return String(value).replace('T', ' ').slice(0, 19)
}
