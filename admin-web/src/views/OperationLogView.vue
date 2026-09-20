<template>
  <div>
    <!-- 工具栏 -->
    <div class="toolbar">
      <div class="search-area">
        <el-select v-model="module" class="type-select" placeholder="全部模块" @change="search">
          <el-option label="全部模块" value="" />
          <el-option v-for="item in modules" :key="item" :label="item" :value="item" />
        </el-select>
        <el-select v-model="result" class="type-select" @change="search">
          <el-option label="全部结果" value="" />
          <el-option label="成功" :value="1" />
          <el-option label="失败" :value="0" />
        </el-select>
        <el-date-picker
          v-model="timeRange"
          type="datetimerange"
          class="range-picker"
          range-separator="至"
          start-placeholder="开始时间"
          end-placeholder="结束时间"
          value-format="YYYY-MM-DD HH:mm:ss"
          :default-time="defaultTime"
          @change="search"
        />
        <el-input
          v-model="keyword"
          placeholder="按操作描述 / 操作人 / 请求方法搜索"
          clearable
          class="search-input"
          @keyup.enter="search"
          @clear="search"
        >
          <template #prefix><el-icon><Search /></el-icon></template>
        </el-input>
        <el-button type="primary" @click="search">查询</el-button>
        <el-button @click="resetQuery">重置</el-button>
      </div>
      <el-button v-if="isSuperAdmin" type="danger" plain @click="openClearDialog">
        <el-icon class="mr4"><Delete /></el-icon>清理日志
      </el-button>
    </div>

    <!-- 日志表格 -->
    <el-table :data="records" v-loading="loading" border stripe class="log-table">
      <el-table-column label="时间" width="160">
        <template #default="{ row }">{{ formatTime(row.createTime) }}</template>
      </el-table-column>
      <el-table-column label="操作人" width="120" show-overflow-tooltip>
        <template #default="{ row }">{{ row.username || '-' }}</template>
      </el-table-column>
      <el-table-column label="模块" width="110">
        <template #default="{ row }">
          <el-tag effect="light" type="info">{{ row.module || '-' }}</el-tag>
        </template>
      </el-table-column>
      <el-table-column prop="operation" label="操作" min-width="150" show-overflow-tooltip />
      <el-table-column prop="method" label="请求方法" min-width="180" show-overflow-tooltip>
        <template #default="{ row }">
          <span class="mono">{{ row.method || '-' }}</span>
        </template>
      </el-table-column>
      <el-table-column label="IP" width="130" show-overflow-tooltip>
        <template #default="{ row }">
          <span class="mono">{{ row.ip || '-' }}</span>
        </template>
      </el-table-column>
      <el-table-column label="结果" width="88">
        <template #default="{ row }">
          <el-tag :type="row.result === 1 ? 'success' : 'danger'">
            {{ row.result === 1 ? '成功' : '失败' }}
          </el-tag>
        </template>
      </el-table-column>
      <el-table-column label="耗时" width="90" align="right">
        <template #default="{ row }">{{ row.costTime ?? 0 }} ms</template>
      </el-table-column>
      <el-table-column label="操作" width="80" fixed="right">
        <template #default="{ row }">
          <el-button link type="primary" @click="openDetail(row)">详情</el-button>
        </template>
      </el-table-column>
    </el-table>

    <!-- 分页 -->
    <div class="pager">
      <el-pagination
        v-model:current-page="current"
        v-model:page-size="size"
        :total="total"
        :page-sizes="[10, 20, 50, 100]"
        layout="total, sizes, prev, pager, next, jumper"
        @size-change="load"
        @current-change="load"
      />
    </div>

    <!-- 详情抽屉 -->
    <el-drawer v-model="detailVisible" title="操作日志详情" size="520px">
      <el-descriptions v-if="detail" :column="1" border>
        <el-descriptions-item label="时间">{{ formatTime(detail.createTime) }}</el-descriptions-item>
        <el-descriptions-item label="操作人">{{ detail.username || '-' }}</el-descriptions-item>
        <el-descriptions-item label="模块">{{ detail.module || '-' }}</el-descriptions-item>
        <el-descriptions-item label="操作">{{ detail.operation || '-' }}</el-descriptions-item>
        <el-descriptions-item label="请求方法">
          <span class="mono">{{ detail.method || '-' }}</span>
        </el-descriptions-item>
        <el-descriptions-item label="IP">
          <span class="mono">{{ detail.ip || '-' }}</span>
        </el-descriptions-item>
        <el-descriptions-item label="结果">
          <el-tag :type="detail.result === 1 ? 'success' : 'danger'">
            {{ detail.result === 1 ? '成功' : '失败' }}
          </el-tag>
        </el-descriptions-item>
        <el-descriptions-item label="耗时">{{ detail.costTime ?? 0 }} ms</el-descriptions-item>
      </el-descriptions>

      <div v-if="detail" class="detail-block">
        <div class="detail-title">请求参数</div>
        <pre class="detail-pre">{{ prettyJson(detail.params) || '（无参数）' }}</pre>
      </div>

      <div v-if="detail && detail.errorMsg" class="detail-block">
        <div class="detail-title">失败原因</div>
        <pre class="detail-pre error">{{ detail.errorMsg }}</pre>
      </div>
    </el-drawer>

    <!-- 清理弹窗 -->
    <el-dialog v-model="clearVisible" title="清理操作日志" width="460px">
      <el-alert
        title="日志清理不可恢复，仅支持按时间清理或整体清空"
        type="warning"
        show-icon
        :closable="false"
        class="mb12"
      />
      <el-radio-group v-model="clearMode" class="clear-mode">
        <el-radio value="retain">保留最近</el-radio>
        <el-radio value="all">清空全部</el-radio>
      </el-radio-group>
      <div v-if="clearMode === 'retain'" class="retain-row">
        <el-select v-model="retainDays" class="type-select">
          <el-option label="7 天" :value="7" />
          <el-option label="30 天" :value="30" />
          <el-option label="90 天" :value="90" />
          <el-option label="180 天" :value="180" />
        </el-select>
        <span class="retain-tip">之前的日志将被删除，即截止 {{ clearBefore }}</span>
      </div>
      <template #footer>
        <el-button @click="clearVisible = false">取消</el-button>
        <el-button type="danger" :loading="clearing" @click="doClear">确认清理</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup>
import { computed, onMounted, ref } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { Delete, Search } from '@element-plus/icons-vue'
import { clearOperationLogs, getOperationLogModules, pageOperationLogs } from '../api/admin'
import { getUserInfo } from '../stores/auth'
import { formatTime } from '../utils/format'

const loading = ref(false)
const records = ref([])
const total = ref(0)
const current = ref(1)
const size = ref(20)
const keyword = ref('')
const module = ref('')
const result = ref('')
const timeRange = ref([])
const modules = ref([])

// el-date-picker 默认时间：起始 00:00:00、结束 23:59:59，避免选天后漏掉当天数据
const defaultTime = [new Date(2000, 0, 1, 0, 0, 0), new Date(2000, 0, 1, 23, 59, 59)]

// 详情抽屉
const detailVisible = ref(false)
const detail = ref(null)

// 清理
const clearVisible = ref(false)
const clearMode = ref('retain')
const retainDays = ref(30)
const clearing = ref(false)

/** 清理功能仅对内置 admin 账号开放，避免误操作 */
const isSuperAdmin = computed(() => getUserInfo()?.account === 'admin')

/** 按「保留最近 N 天」换算出的清理截止时间 */
const clearBefore = computed(() => {
  const date = new Date(Date.now() - retainDays.value * 24 * 60 * 60 * 1000)
  return toDateTime(date)
})

function toDateTime(date) {
  const pad = (n) => String(n).padStart(2, '0')
  return `${date.getFullYear()}-${pad(date.getMonth() + 1)}-${pad(date.getDate())} `
    + `${pad(date.getHours())}:${pad(date.getMinutes())}:${pad(date.getSeconds())}`
}

async function loadModules() {
  try {
    modules.value = await getOperationLogModules()
  } catch (e) {
    ElMessage.error(e.message)
  }
}

async function load() {
  loading.value = true
  try {
    const page = await pageOperationLogs(current.value, size.value, {
      keyword: keyword.value.trim() || undefined,
      module: module.value || undefined,
      result: result.value,
      startTime: timeRange.value?.[0] || undefined,
      endTime: timeRange.value?.[1] || undefined
    })
    records.value = page.records || []
    total.value = Number(page.total || 0)
  } catch (e) {
    ElMessage.error(e.message)
  } finally {
    loading.value = false
  }
}

function search() {
  current.value = 1
  load()
}

function resetQuery() {
  keyword.value = ''
  module.value = ''
  result.value = ''
  timeRange.value = []
  search()
}

function openDetail(row) {
  detail.value = row
  detailVisible.value = true
}

/** 参数体美化展示（后端已截断/脱敏） */
function prettyJson(text) {
  if (!text) return ''
  try {
    return JSON.stringify(JSON.parse(text), null, 2)
  } catch {
    return text
  }
}

// ---------- 清理 ----------
function openClearDialog() {
  clearMode.value = 'retain'
  retainDays.value = 30
  clearVisible.value = true
}

async function doClear() {
  const isAll = clearMode.value === 'all'
  try {
    await ElMessageBox.confirm(
      isAll
        ? '确定清空全部操作日志吗？该操作不可恢复。'
        : `确定清理 ${clearBefore.value} 之前的操作日志吗？该操作不可恢复。`,
      '清理确认',
      { type: 'warning', confirmButtonText: '确认清理' }
    )
  } catch {
    return
  }
  clearing.value = true
  try {
    const deleted = await clearOperationLogs(isAll ? { all: true } : { before: clearBefore.value })
    ElMessage.success(`已清理 ${deleted ?? 0} 条日志`)
    clearVisible.value = false
    await loadModules()
    search()
  } catch (e) {
    ElMessage.error(e.message || '清理失败')
  } finally {
    clearing.value = false
  }
}

onMounted(async () => {
  await loadModules()
  load()
})
</script>

<style scoped>
.toolbar {
  display: flex;
  justify-content: space-between;
  align-items: flex-start;
  flex-wrap: wrap;
  gap: 10px;
  margin-bottom: 14px;
}

.search-area {
  display: flex;
  flex-wrap: wrap;
  gap: 10px;
}

.search-input {
  width: 220px;
}

.type-select {
  width: 130px;
}

.range-picker {
  width: 360px;
}

.log-table {
  background: #fff;
}

.pager {
  display: flex;
  justify-content: flex-end;
  margin-top: 14px;
}

.mono {
  font-family: Consolas, Monaco, monospace;
  font-size: 12px;
  color: #606266;
}

.detail-block {
  margin-top: 16px;
}

.detail-title {
  font-size: 13px;
  font-weight: 600;
  color: #303133;
  margin-bottom: 6px;
}

.detail-pre {
  margin: 0;
  padding: 10px 12px;
  background: #f5f7fa;
  border-radius: 6px;
  font-family: Consolas, Monaco, monospace;
  font-size: 12px;
  line-height: 1.6;
  color: #303133;
  white-space: pre-wrap;
  word-break: break-all;
  max-height: 320px;
  overflow: auto;
}

.detail-pre.error {
  background: #fef0f0;
  color: #f56c6c;
}

.mr4 {
  margin-right: 4px;
}

.mb12 {
  margin-bottom: 12px;
}

.clear-mode {
  margin-bottom: 12px;
}

.retain-row {
  display: flex;
  align-items: center;
  gap: 10px;
}

.retain-tip {
  font-size: 12px;
  color: #909399;
}
</style>
