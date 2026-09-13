<template>
  <div v-loading="loading">
    <!-- 统计卡片 -->
    <el-row :gutter="16">
      <el-col :span="6" v-for="card in cards" :key="card.label">
        <div class="stat-card">
          <div class="stat-icon" :style="{ background: card.bg }">{{ card.icon }}</div>
          <div class="stat-body">
            <div class="stat-value">{{ card.value }}</div>
            <div class="stat-label">{{ card.label }}</div>
          </div>
        </div>
      </el-col>
    </el-row>

    <el-row :gutter="16" class="mt">
      <!-- 角色分布 -->
      <el-col :span="12">
        <el-card shadow="never">
          <template #header>账号角色分布</template>
          <div class="role-bars">
            <div v-for="role in roles" :key="role.label" class="role-row">
              <span class="role-label">{{ role.label }}</span>
              <el-progress
                :percentage="role.percent"
                :color="role.color"
                :stroke-width="14"
                class="role-progress"
              />
              <span class="role-count">{{ role.count }} 人</span>
            </div>
          </div>
        </el-card>
      </el-col>

      <!-- 快捷操作 -->
      <el-col :span="12">
        <el-card shadow="never">
          <template #header>快捷操作</template>
          <div class="quick-actions">
            <el-button type="primary" size="large" @click="$router.push('/users')">
              📥 导入用户
            </el-button>
            <el-button size="large" @click="$router.push('/users')">
              👥 用户管理
            </el-button>
          </div>
          <el-alert
            v-if="stats && stats.pendingChangePwdCount > 0"
            :title="`有 ${stats.pendingChangePwdCount} 个账号待首次修改初始密码`"
            type="warning"
            show-icon
            :closable="false"
            class="mt"
          />
          <el-alert
            v-if="stats && stats.disabledCount > 0"
            :title="`有 ${stats.disabledCount} 个账号已被禁用`"
            type="info"
            show-icon
            :closable="false"
            class="mt"
          />
        </el-card>
      </el-col>
    </el-row>
  </div>
</template>

<script setup>
import { computed, onMounted, ref } from 'vue'
import { ElMessage } from 'element-plus'
import { getUserStats } from '../api/admin'

const loading = ref(false)
const stats = ref(null)

const cards = computed(() => {
  const s = stats.value || {}
  return [
    { label: '用户总数', value: s.totalUsers ?? '-', icon: '👥', bg: '#e6f4ff' },
    { label: '学生', value: s.studentCount ?? '-', icon: '🎓', bg: '#f6ffed' },
    { label: '教师', value: s.teacherCount ?? '-', icon: '📚', bg: '#fff7e6' },
    { label: '今日新增', value: s.todayNewCount ?? '-', icon: '📈', bg: '#f9f0ff' }
  ]
})

const roles = computed(() => {
  const s = stats.value
  if (!s) return []
  const total = Math.max(s.totalUsers, 1)
  return [
    { label: '学生', count: s.studentCount, color: '#1890ff', percent: Math.round((s.studentCount / total) * 100) },
    { label: '教师', count: s.teacherCount, color: '#faad14', percent: Math.round((s.teacherCount / total) * 100) },
    { label: '管理员', count: s.adminCount, color: '#722ed1', percent: Math.round((s.adminCount / total) * 100) }
  ]
})

onMounted(async () => {
  loading.value = true
  try {
    stats.value = await getUserStats()
  } catch (e) {
    ElMessage.error(e.message)
  } finally {
    loading.value = false
  }
})
</script>

<style scoped>
.stat-card {
  display: flex;
  align-items: center;
  gap: 16px;
  padding: 20px;
  background: #fff;
  border-radius: 10px;
  box-shadow: 0 1px 4px rgba(0, 0, 0, 0.06);
}

.stat-icon {
  width: 52px;
  height: 52px;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 26px;
  border-radius: 12px;
}

.stat-value {
  font-size: 26px;
  font-weight: 700;
  color: #1f2d3d;
}

.stat-label {
  font-size: 13px;
  color: #909399;
  margin-top: 2px;
}

.mt {
  margin-top: 16px;
}

.role-row {
  display: flex;
  align-items: center;
  gap: 12px;
  margin-bottom: 18px;
}

.role-row:last-child {
  margin-bottom: 0;
}

.role-label {
  width: 48px;
  font-size: 14px;
  color: #606266;
}

.role-progress {
  flex: 1;
}

.role-count {
  width: 60px;
  text-align: right;
  font-size: 14px;
  color: #1f2d3d;
}

.quick-actions {
  display: flex;
  gap: 12px;
}
</style>
