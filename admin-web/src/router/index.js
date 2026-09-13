import { createRouter, createWebHistory } from 'vue-router'
import { isAdminLoggedIn } from '../stores/auth'

// 路由：登录页 + 管理后台主布局（仪表盘/用户管理）
const routes = [
  {
    path: '/login',
    name: 'Login',
    component: () => import('../views/LoginView.vue')
  },
  {
    path: '/',
    component: () => import('../layout/AdminLayout.vue'),
    redirect: '/dashboard',
    children: [
      {
        path: 'dashboard',
        name: 'Dashboard',
        component: () => import('../views/DashboardView.vue'),
        meta: { title: '仪表盘' }
      },
      {
        path: 'users',
        name: 'UserManage',
        component: () => import('../views/UserManageView.vue'),
        meta: { title: '用户管理' }
      }
    ]
  },
  { path: '/:pathMatch(.*)*', redirect: '/dashboard' }
]

const router = createRouter({
  history: createWebHistory(),
  routes
})

// 全局前置守卫：未登录（非管理员）一律跳登录页
router.beforeEach((to) => {
  if (to.path !== '/login' && !isAdminLoggedIn()) {
    return { path: '/login', query: { redirect: to.fullPath } }
  }
})

export default router
