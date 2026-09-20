<template>
  <div v-loading="loading">
    <!-- 账号统计卡片 -->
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
      <el-col :span="8">
        <el-card shadow="never" class="h-full">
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

      <!-- 校园卡收支 -->
      <el-col :span="10">
        <el-card shadow="never" class="h-full">
          <template #header>
            <div class="card-header">
              <span>校园卡收支</span>
              <span class="card-header-extra">共 {{ num(biz.cardTxnCount) }} 笔交易</span>
            </div>
          </template>
          <div class="kv-row">
            <div class="kv">
              <div class="kv-value up">{{ money(biz.cardRechargeAmount) }}</div>
              <div class="kv-label">累计充值</div>
            </div>
            <div class="kv">
              <div class="kv-value down">{{ money(biz.cardConsumeAmount) }}</div>
              <div class="kv-label">累计消费</div>
            </div>
            <div class="kv">
              <div class="kv-value">{{ money(balance) }}</div>
              <div class="kv-label">净流入</div>
            </div>
          </div>
        </el-card>
      </el-col>

      <!-- 快捷操作 -->
      <el-col :span="6">
        <el-card shadow="never" class="h-full">
          <template #header>快捷操作</template>
          <div class="quick-actions">
            <el-button type="primary" @click="$router.push('/users')">用户管理</el-button>
            <el-button @click="$router.push('/users')">批量导入</el-button>
            <el-button @click="$router.push('/news')">发布公告</el-button>
          </div>
          <el-alert
            v-if="stats && stats.pendingChangePwdCount > 0"
            :title="`${stats.pendingChangePwdCount} 个账号待首次改密`"
            type="warning"
            show-icon
            :closable="false"
            class="mt8"
          />
          <el-alert
            v-if="stats && stats.disabledCount > 0"
            :title="`${stats.disabledCount} 个账号已被禁用`"
            type="info"
            show-icon
            :closable="false"
            class="mt8"
          />
        </el-card>
      </el-col>
    </el-row>

    <!-- 校园卡月度趋势 -->
    <el-row :gutter="16" class="mt">
      <el-col :span="14">
        <el-card shadow="never">
          <template #header>
            <div class="card-header">
              <span>校园卡近 6 个月收支趋势</span>
              <span class="legend">
                <i class="dot recharge"></i>充值
                <i class="dot consume"></i>消费
              </span>
            </div>
          </template>
          <svg class="trend-chart" viewBox="0 0 640 200" preserveAspectRatio="none">
            <!-- y 轴刻度与网格线 -->
            <g v-for="(tick, i) in axisTicks" :key="i">
              <line :x1="44" :y1="tick.y" :x2="624" :y2="tick.y" stroke="#ebeef5" stroke-width="1" />
              <text x="38" :y="tick.y + 4" text-anchor="end" class="axis-text">{{ tick.label }}</text>
            </g>
            <!-- 柱状 -->
            <g v-for="(point, i) in cardTrend" :key="point.label">
              <rect
                :x="groupX(i)"
                :y="barY(point.recharge)"
                :width="26"
                :height="barHeight(point.recharge)"
                rx="3"
                fill="#f56c6c"
              >
                <title>{{ point.label }} 充值 {{ money(point.recharge) }}</title>
              </rect>
              <rect
                :x="groupX(i) + 32"
                :y="barY(point.consume)"
                :width="26"
                :height="barHeight(point.consume)"
                rx="3"
                fill="#67c23a"
              >
                <title>{{ point.label }} 消费 {{ money(point.consume) }}</title>
              </rect>
              <text :x="groupX(i) + 29" y="172" text-anchor="middle" class="axis-text">
                {{ point.label.slice(5) }}月
              </text>
            </g>
            <!-- x 轴 -->
            <line x1="44" y1="152" x2="624" y2="152" stroke="#dcdfe6" stroke-width="1" />
          </svg>
          <div v-if="trendIsEmpty" class="chart-empty">近 6 个月暂无校园卡交易流水</div>
        </el-card>
      </el-col>

      <!-- 图书借阅排行 -->
      <el-col :span="10">
        <el-card shadow="never">
          <template #header>
            <div class="card-header">
              <span>图书借阅排行 Top5</span>
              <span class="card-header-extra">累计借阅 {{ num(biz.borrowTotal) }} 次</span>
            </div>
          </template>
          <div v-if="topBooks.length" class="rank-list">
            <div v-for="(book, i) in topBooks" :key="book.name" class="rank-row">
              <span class="rank-index" :class="`rank-${i + 1}`">{{ i + 1 }}</span>
              <span class="rank-name" :title="book.name">{{ book.name }}</span>
              <span class="rank-bar">
                <i :style="{ width: rankWidth(book.count) }"></i>
              </span>
              <span class="rank-count">{{ book.count }} 次</span>
            </div>
          </div>
          <div v-else class="chart-empty">暂无借阅记录</div>
        </el-card>
      </el-col>
    </el-row>

    <!-- 业务明细 -->
    <el-row :gutter="16" class="mt">
      <el-col :span="8" v-for="group in businessGroups" :key="group.title">
        <el-card shadow="never" class="h-full">
          <template #header>
            <div class="card-header">
              <span>{{ group.title }}</span>
              <span class="card-header-extra">{{ group.extra }}</span>
            </div>
          </template>
          <div class="metric-grid">
            <div v-for="item in group.items" :key="item.label" class="metric">
              <div class="metric-value" :class="item.tone">{{ item.value }}</div>
              <div class="metric-label">{{ item.label }}</div>
            </div>
          </div>
        </el-card>
      </el-col>
    </el-row>
  </div>
</template>

<script setup>
import { computed, onMounted, ref } from 'vue'
import { ElMessage } from 'element-plus'
import { getBusinessStats, getUserStats } from '../api/admin'

const loading = ref(false)
const stats = ref(null)
const biz = ref({})
const cardTrend = ref([])
const topBooks = ref([])

// 图表尺寸常量，与 viewBox 保持一致
const CHART_TOP = 12
const CHART_BOTTOM = 152
const CHART_LEFT = 44
const CHART_WIDTH = 580
const GROUP_WIDTH = CHART_WIDTH / 6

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

/** 净流入 = 充值 - 消费 */
const balance = computed(() => Number(biz.value.cardRechargeAmount || 0) - Number(biz.value.cardConsumeAmount || 0))

const trendIsEmpty = computed(() =>
  cardTrend.value.every((p) => Number(p.recharge || 0) === 0 && Number(p.consume || 0) === 0)
)

/** y 轴上限：取各月最大值向上取整，全为 0 时用 1 兜底避免除零 */
const trendMax = computed(() => {
  const values = cardTrend.value.flatMap((p) => [Number(p.recharge || 0), Number(p.consume || 0)])
  const max = Math.max(...values, 0)
  return max > 0 ? max : 1
})

const axisTicks = computed(() => {
  const max = trendMax.value
  return [1, 0.5, 0].map((ratio) => ({
    y: CHART_BOTTOM - ratio * (CHART_BOTTOM - CHART_TOP),
    label: money(max * ratio, 0)
  }))
})

function groupX(index) {
  return CHART_LEFT + index * GROUP_WIDTH + (GROUP_WIDTH - 58) / 2
}

function barHeight(value) {
  const ratio = Math.min(Number(value || 0) / trendMax.value, 1)
  return Math.max(ratio * (CHART_BOTTOM - CHART_TOP), Number(value || 0) > 0 ? 2 : 0)
}

function barY(value) {
  return CHART_BOTTOM - barHeight(value)
}

function rankWidth(count) {
  const max = Math.max(...topBooks.value.map((b) => Number(b.count || 0)), 1)
  return `${Math.max((Number(count || 0) / max) * 100, 6)}%`
}

/** 业务明细分组 */
const businessGroups = computed(() => {
  const b = biz.value
  return [
    {
      title: '图书借阅',
      extra: `在借 ${num(b.borrowBorrowing)} 本`,
      items: [
        { label: '累计借阅', value: num(b.borrowTotal) },
        { label: '在借中', value: num(b.borrowBorrowing) },
        { label: '已逾期', value: num(b.borrowOverdue), tone: Number(b.borrowOverdue) > 0 ? 'down' : '' },
        { label: '已归还', value: num(b.borrowReturned) }
      ]
    },
    {
      title: '缴费',
      extra: `已缴 ${num(b.paymentPaidCount)} 笔`,
      items: [
        { label: '应收总额', value: money(b.paymentTotalAmount, 0) },
        { label: '已缴金额', value: money(b.paymentPaidAmount, 0) },
        { label: '待缴笔数', value: num(b.paymentPendingCount), tone: Number(b.paymentPendingCount) > 0 ? 'warn' : '' },
        { label: '缴费类型', value: num((b.paymentByType || []).length) }
      ]
    },
    {
      title: '失物招领',
      extra: `进行中 ${num(b.lostFoundActiveCount)} 条`,
      items: [
        { label: '寻物', value: num(b.lostFoundLostCount) },
        { label: '招领', value: num(b.lostFoundFoundCount) },
        { label: '已完结', value: num(b.lostFoundCompletedCount) },
        { label: '进行中', value: num(b.lostFoundActiveCount) }
      ]
    },
    {
      title: '活动与报名',
      extra: `报名 ${num(b.activityRegistrationCount)} 人次`,
      items: [
        { label: '活动数', value: num(b.activityCount) },
        { label: '报名人次', value: num(b.activityRegistrationCount) },
        { label: '已签到', value: num(b.activityCheckedInCount) },
        { label: '签到率', value: signRate }
      ]
    },
    {
      title: '请假审批',
      extra: `共 ${num(b.leaveTotal)} 条申请`,
      items: [
        { label: '待审批', value: num(b.leavePendingCount), tone: Number(b.leavePendingCount) > 0 ? 'warn' : '' },
        { label: '已通过', value: num(b.leaveApprovedCount) },
        { label: '已驳回', value: num(b.leaveRejectedCount) },
        { label: '通过率', value: approveRate }
      ]
    },
    {
      title: '资源与内容',
      extra: `公告 ${num(b.newsPublished)} / ${num(b.newsTotal)} 篇上架`,
      items: [
        { label: '课程', value: num(b.courseCount) },
        { label: '图书（可借）', value: `${num(b.bookTotalCount)} / ${num(b.bookAvailableCount)}` },
        { label: '社团', value: num(b.clubCount) },
        { label: '座位预约', value: num(b.seatReservationCount) }
      ]
    }
  ]
})

const signRate = computed(() => {
  const total = Number(biz.value.activityRegistrationCount || 0)
  if (!total) return '-'
  return `${Math.round((Number(biz.value.activityCheckedInCount || 0) / total) * 100)}%`
})

const approveRate = computed(() => {
  const total = Number(biz.value.leaveTotal || 0)
  if (!total) return '-'
  return `${Math.round((Number(biz.value.leaveApprovedCount || 0) / total) * 100)}%`
})

function num(value) {
  return value === undefined || value === null ? '-' : String(value)
}

/** 金额格式化：digits 为 0 时省略小数，用于坐标轴等紧凑场景 */
function money(value, digits = 2) {
  const n = Number(value || 0)
  return '¥' + n.toFixed(digits)
}

onMounted(async () => {
  loading.value = true
  try {
    const [userStats, business] = await Promise.all([getUserStats(), getBusinessStats()])
    stats.value = userStats
    biz.value = business || {}
    cardTrend.value = business?.cardTrend || []
    topBooks.value = business?.topBooks || []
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

.mt8 {
  margin-top: 8px;
}

.h-full {
  height: 100%;
}

.card-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
}

.card-header-extra {
  font-size: 12px;
  font-weight: 400;
  color: #909399;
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

.kv-row {
  display: flex;
  gap: 10px;
}

.kv {
  flex: 1;
  padding: 14px 8px;
  background: #fafbfc;
  border-radius: 8px;
  text-align: center;
}

.kv-value {
  font-size: 19px;
  font-weight: 700;
  color: #1f2d3d;
}

/* 涨跌沿用国内习惯：红涨绿跌 */
.kv-value.up {
  color: #f56c6c;
}

.kv-value.down {
  color: #67c23a;
}

.kv-label {
  font-size: 12px;
  color: #909399;
  margin-top: 4px;
}

.quick-actions {
  display: flex;
  flex-wrap: wrap;
  gap: 8px;
}

.quick-actions .el-button {
  margin-left: 0;
}

.trend-chart {
  width: 100%;
  height: 200px;
}

.axis-text {
  font-size: 11px;
  fill: #909399;
}

.legend {
  display: flex;
  align-items: center;
  gap: 6px;
  font-size: 12px;
  font-weight: 400;
  color: #909399;
}

.dot {
  display: inline-block;
  width: 8px;
  height: 8px;
  border-radius: 2px;
}

.dot.recharge {
  background: #f56c6c;
}

.dot.consume {
  background: #67c23a;
}

.chart-empty {
  text-align: center;
  color: #c0c4cc;
  font-size: 13px;
  padding: 24px 0;
}

.rank-list {
  display: flex;
  flex-direction: column;
  gap: 14px;
}

.rank-row {
  display: flex;
  align-items: center;
  gap: 10px;
}

.rank-index {
  width: 20px;
  height: 20px;
  line-height: 20px;
  text-align: center;
  border-radius: 4px;
  font-size: 12px;
  color: #fff;
  background: #c0c4cc;
}

.rank-1 {
  background: #f56c6c;
}

.rank-2 {
  background: #e6a23c;
}

.rank-3 {
  background: #909399;
}

.rank-name {
  width: 130px;
  font-size: 13px;
  color: #303133;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.rank-bar {
  flex: 1;
  height: 8px;
  background: #f0f2f5;
  border-radius: 4px;
  overflow: hidden;
}

.rank-bar i {
  display: block;
  height: 100%;
  background: #409eff;
  border-radius: 4px;
}

.rank-count {
  width: 44px;
  text-align: right;
  font-size: 12px;
  color: #606266;
}

.metric-grid {
  display: grid;
  grid-template-columns: repeat(2, 1fr);
  gap: 10px;
}

.metric {
  padding: 12px 8px;
  background: #fafbfc;
  border-radius: 8px;
  text-align: center;
}

.metric-value {
  font-size: 17px;
  font-weight: 700;
  color: #1f2d3d;
  word-break: break-all;
}

.metric-value.warn {
  color: #e6a23c;
}

.metric-value.down {
  color: #f56c6c;
}

.metric-label {
  font-size: 12px;
  color: #909399;
  margin-top: 4px;
}
</style>
