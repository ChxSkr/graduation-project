<template>
  <el-container class="layout">
    <!-- 侧边栏 -->
    <el-aside width="220px" class="aside">
      <div class="brand">
        <span class="brand-icon">🎓</span>
        <span class="brand-text">智慧校园后台</span>
      </div>
      <el-menu :default-active="activeMenu" router class="menu">
        <el-menu-item index="/dashboard">
          <el-icon><DataAnalysis /></el-icon>
          <span>仪表盘</span>
        </el-menu-item>
        <el-menu-item index="/users">
          <el-icon><UserFilled /></el-icon>
          <span>用户管理</span>
        </el-menu-item>
        <el-menu-item index="/news">
          <el-icon><Document /></el-icon>
          <span>公告管理</span>
        </el-menu-item>
        <el-menu-item index="/courses">
          <el-icon><Calendar /></el-icon>
          <span>课表管理</span>
        </el-menu-item>
        <el-menu-item index="/classes">
          <el-icon><School /></el-icon>
          <span>班级管理</span>
        </el-menu-item>
        <el-menu-item index="/clubs">
          <el-icon><Promotion /></el-icon>
          <span>社团管理</span>
        </el-menu-item>
        <el-menu-item index="/attendance" disabled>
          <el-icon><Timer /></el-icon>
          <span>考勤管理</span>
          <span class="menu-tag">功能未开发</span>
        </el-menu-item>
        <el-menu-item index="/library" disabled>
          <el-icon><Reading /></el-icon>
          <span>图书馆管理</span>
          <span class="menu-tag">功能未开发</span>
        </el-menu-item>
        <el-menu-item index="/messages" disabled>
          <el-icon><Message /></el-icon>
          <span>消息中心</span>
          <span class="menu-tag">功能未开发</span>
        </el-menu-item>
        <el-menu-item index="/homework" disabled>
          <el-icon><Notebook /></el-icon>
          <span>作业管理</span>
          <span class="menu-tag">功能未开发</span>
        </el-menu-item>
        <el-menu-item index="/posts" disabled>
          <el-icon><ChatDotRound /></el-icon>
          <span>校园广场</span>
          <span class="menu-tag">功能未开发</span>
        </el-menu-item>
        <el-menu-item index="/logs">
          <el-icon><Tickets /></el-icon>
          <span>操作日志</span>
        </el-menu-item>
      </el-menu>
      <div class="aside-footer">v1.0.0</div>
    </el-aside>

    <el-container>
      <!-- 顶栏 -->
      <el-header class="header">
        <div class="header-title">{{ route.meta.title || '' }}</div>
        <div class="header-right">
          <el-icon color="#606266"><UserFilled /></el-icon>
          <span class="admin-name">{{ adminName }}</span>
          <el-button link type="danger" @click="doLogout">退出登录</el-button>
        </div>
      </el-header>

      <!-- 内容区 -->
      <el-main class="main">
        <router-view />
      </el-main>
    </el-container>
  </el-container>
</template>

<script setup>
import { computed } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { ElMessageBox, ElMessage } from 'element-plus'
import { Calendar, ChatDotRound, DataAnalysis, Document, Message, Notebook, Promotion, Reading, School, Tickets, Timer, UserFilled } from '@element-plus/icons-vue'
import { getUserInfo, logout } from '../stores/auth'

const route = useRoute()
const router = useRouter()

const activeMenu = computed(() => route.path)
const adminName = computed(() => getUserInfo()?.name || '管理员')

function doLogout() {
  ElMessageBox.confirm('确定退出登录吗？', '提示', { type: 'warning' })
    .then(() => {
      logout()
      ElMessage.success('已退出登录')
      router.push('/login')
    })
    .catch(() => {})
}
</script>

<style scoped>
.layout {
  height: 100%;
}

.aside {
  display: flex;
  flex-direction: column;
  background: #1f2d3d;
}

.brand {
  display: flex;
  align-items: center;
  gap: 8px;
  padding: 20px 20px 16px;
  color: #fff;
  font-size: 17px;
  font-weight: 600;
}

.brand-icon {
  font-size: 22px;
}

.menu {
  flex: 1;
  border-right: none;
  background: transparent;
}

.menu-tag {
  margin-left: 6px;
  padding: 0 6px;
  border: 1px solid rgba(255, 255, 255, 0.25);
  border-radius: 8px;
  font-size: 11px;
  color: rgba(255, 255, 255, 0.45);
}

.aside-footer {
  padding: 14px 20px;
  color: rgba(255, 255, 255, 0.35);
  font-size: 12px;
}

.header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  background: #fff;
  border-bottom: 1px solid #e4e7ed;
}

.header-title {
  font-size: 16px;
  font-weight: 600;
  color: #1f2d3d;
}

.header-right {
  display: flex;
  align-items: center;
  gap: 8px;
}

.admin-name {
  font-size: 14px;
  color: #606266;
}

.main {
  background: #f5f7fa;
  overflow-y: auto;
}
</style>

<style>
/* 侧边菜单深色主题 */
.layout .el-menu {
  background-color: #1f2d3d;
}

.layout .el-menu-item {
  color: rgba(255, 255, 255, 0.7);
}

.layout .el-menu-item:hover {
  background-color: #263445;
  color: #fff;
}

.layout .el-menu-item.is-active {
  background-color: #1890ff;
  color: #fff;
}
</style>
