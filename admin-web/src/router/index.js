import { createRouter, createWebHistory } from 'vue-router'
import { isAdminLoggedIn } from '../stores/auth'

// 路由：登录页 + 管理后台主布局（仪表盘/用户管理/公告管理/操作日志）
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
      },
      {
        path: 'news',
        name: 'NewsManage',
        component: () => import('../views/NewsManageView.vue'),
        meta: { title: '公告管理' }
      },
      {
        path: 'courses',
        name: 'CourseManage',
        component: () => import('../views/CourseManageView.vue'),
        meta: { title: '课表管理' }
      },
      {
        path: 'classes',
        name: 'ClassManage',
        component: () => import('../views/ClassManageView.vue'),
        meta: { title: '班级管理' }
      },
      {
        path: 'clubs',
        name: 'ClubManage',
        component: () => import('../views/ClubManageView.vue'),
        meta: { title: '社团管理' }
      },
      {
        path: 'posts',
        name: 'PostManage',
        component: () => import('../views/PostManageView.vue'),
        meta: { title: '校园广场' }
      },
      {
        path: 'logs',
        name: 'OperationLog',
        component: () => import('../views/OperationLogView.vue'),
        meta: { title: '操作日志' }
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
