<template>
  <div>
    <!-- 工具栏 -->
    <div class="toolbar">
      <div class="search-area">
        <el-input
          v-model="keyword"
          placeholder="按学号 / 姓名搜索"
          clearable
          class="search-input"
          @keyup.enter="search"
          @clear="search"
        >
          <template #prefix><el-icon><Search /></el-icon></template>
        </el-input>
        <el-button type="primary" @click="search">搜索</el-button>
      </div>
      <el-button type="success" @click="openImportDialog">
        <el-icon class="mr4"><Upload /></el-icon>批量导入用户
      </el-button>
    </div>

    <!-- 用户表格 -->
    <el-table :data="records" v-loading="loading" border stripe class="user-table">
      <el-table-column prop="id" label="ID" width="70" />
      <el-table-column prop="studentId" label="学号/账号" width="130" />
      <el-table-column prop="name" label="姓名" width="100" />
      <el-table-column label="角色" width="90">
        <template #default="{ row }">
          <el-tag :type="roleTagType(row.role)" effect="light">{{ roleText(row.role) }}</el-tag>
        </template>
      </el-table-column>
      <el-table-column label="学院 / 专业" min-width="180" show-overflow-tooltip>
        <template #default="{ row }">
          {{ row.college || '-' }}{{ row.major ? ' / ' + row.major : '' }}
        </template>
      </el-table-column>
      <el-table-column prop="phone" label="手机号" width="125">
        <template #default="{ row }">{{ row.phone || '-' }}</template>
      </el-table-column>
      <el-table-column label="状态" width="90">
        <template #default="{ row }">
          <el-tag :type="row.status === 1 ? 'success' : 'danger'">
            {{ row.status === 1 ? '正常' : '禁用' }}
          </el-tag>
        </template>
      </el-table-column>
      <el-table-column label="待改密" width="90">
        <template #default="{ row }">
          <el-tag v-if="row.mustChangePwd === 1" type="warning">首次登录</el-tag>
          <span v-else class="text-muted">—</span>
        </template>
      </el-table-column>
      <el-table-column prop="createTime" label="创建时间" width="165" />
      <el-table-column label="操作" width="200" fixed="right">
        <template #default="{ row }">
          <el-button link type="primary" @click="openResetDialog(row)">重置密码</el-button>
          <el-button
            v-if="row.role !== 'ADMIN'"
            link
            :type="row.status === 1 ? 'danger' : 'success'"
            @click="toggleStatus(row)"
          >
            {{ row.status === 1 ? '禁用' : '启用' }}
          </el-button>
        </template>
      </el-table-column>
    </el-table>

    <!-- 分页 -->
    <div class="pager">
      <el-pagination
        v-model:current-page="current"
        v-model:page-size="size"
        :total="total"
        :page-sizes="[10, 20, 50]"
        layout="total, sizes, prev, pager, next, jumper"
        @size-change="load"
        @current-change="load"
      />
    </div>

    <!-- 批量导入弹窗 -->
    <el-dialog v-model="importVisible" title="批量导入用户" width="760px" top="6vh">
      <el-alert
        title="每行一个用户，字段用英文逗号分隔：学号, 密码, 姓名, 学院, 专业, 年级（后三项可选，密码 6-32 位）"
        type="info"
        show-icon
        :closable="false"
        class="mb12"
      />
      <el-input
        v-model="importText"
        type="textarea"
        :rows="7"
        placeholder="示例：&#10;20260001,abc123456,王小明,计算机学院,软件工程,2026级&#10;20260002,xyz987654,李小红,外国语学院,英语,2026级"
      />
      <div class="import-actions">
        <el-button @click="parseImport">解析预览</el-button>
        <el-button type="primary" :disabled="parsedUsers.length === 0" :loading="importing" @click="doImport">
          导入 {{ parsedUsers.length ? `（${parsedUsers.length} 人）` : '' }}
        </el-button>
      </div>

      <el-table v-if="parsedUsers.length" :data="parsedUsers" border max-height="260" class="mt8">
        <el-table-column prop="studentId" label="学号" width="120" />
        <el-table-column prop="password" label="密码" width="110" />
        <el-table-column prop="name" label="姓名" width="90" />
        <el-table-column prop="college" label="学院" min-width="120" />
        <el-table-column prop="major" label="专业" min-width="100" />
        <el-table-column prop="grade" label="年级" width="90" />
      </el-table>

      <!-- 导入结果 -->
      <el-result
        v-if="importResult"
        :icon="importResult.failCount === 0 ? 'success' : 'warning'"
        :title="`导入完成：成功 ${importResult.successCount} 人，失败 ${importResult.failCount} 人`"
      />
      <el-alert
        v-if="importResult && importResult.errors.length"
        type="error"
        :closable="false"
        class="mt8"
      >
        <div v-for="(err, i) in importResult.errors" :key="i">{{ err }}</div>
      </el-alert>
    </el-dialog>

    <!-- 重置密码弹窗 -->
    <el-dialog v-model="resetVisible" :title="`重置密码 — ${resetTarget?.name}（${resetTarget?.studentId}）`" width="440px">
      <el-alert
        title="重置后该用户首次登录须修改密码"
        type="warning"
        show-icon
        :closable="false"
        class="mb12"
      />
      <el-form label-width="90px">
        <el-form-item label="新密码">
          <el-input v-model="resetPassword" type="password" placeholder="6-32 位" show-password />
        </el-form-item>
        <el-form-item label="确认密码">
          <el-input v-model="resetConfirm" type="password" placeholder="再次输入新密码" show-password />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="resetVisible = false">取消</el-button>
        <el-button type="primary" :loading="resetting" @click="doReset">确认重置</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup>
import { onMounted, ref } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { Search, Upload } from '@element-plus/icons-vue'
import { importUsers, pageUsers, resetPassword as resetPasswordApi, updateUserStatus } from '../api/admin'

// 列表状态
const loading = ref(false)
const records = ref([])
const total = ref(0)
const current = ref(1)
const size = ref(10)
const keyword = ref('')

// 导入状态
const importVisible = ref(false)
const importText = ref('')
const parsedUsers = ref([])
const importing = ref(false)
const importResult = ref(null)

// 重置密码状态
const resetVisible = ref(false)
const resetTarget = ref(null)
const resetPassword = ref('')
const resetConfirm = ref('')
const resetting = ref(false)

function roleText(role) {
  return { STUDENT: '学生', TEACHER: '教师', ADMIN: '管理员' }[role] || role
}

function roleTagType(role) {
  return { STUDENT: '', TEACHER: 'warning', ADMIN: 'danger' }[role] || 'info'
}

async function load() {
  loading.value = true
  try {
    const page = await pageUsers(current.value, size.value, keyword.value.trim() || undefined)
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

// ---------- 批量导入 ----------
function openImportDialog() {
  importVisible.value = true
  importResult.value = null
}

/** 解析粘贴文本为用户数组（学号,密码,姓名,学院,专业,年级） */
function parseImport() {
  importResult.value = null
  parsedUsers.value = []
  const lines = importText.value.split('\n').map((l) => l.trim()).filter(Boolean)
  if (lines.length === 0) {
    ElMessage.warning('请先粘贴导入数据')
    return
  }
  const users = []
  const errors = []
  lines.forEach((line, i) => {
    const cols = line.split(/[,，\t]/).map((c) => c.trim())
    if (cols.length < 3 || !cols[0] || !cols[1] || !cols[2]) {
      errors.push(`第 ${i + 1} 行：字段不足（至少需要 学号,密码,姓名）`)
      return
    }
    if (cols[1].length < 6 || cols[1].length > 32) {
      errors.push(`第 ${i + 1} 行（${cols[0]}）：密码长度需在 6-32 位之间`)
      return
    }
    users.push({
      studentId: cols[0],
      password: cols[1],
      name: cols[2],
      college: cols[3] || undefined,
      major: cols[4] || undefined,
      grade: cols[5] || undefined
    })
  })
  if (errors.length) {
    ElMessage.error(errors[0] + (errors.length > 1 ? ` 等 ${errors.length} 处问题` : ''))
  }
  if (users.length === 0) return
  parsedUsers.value = users
  ElMessage.success(`解析成功 ${users.length} 人${errors.length ? `，${errors.length} 行有问题` : ''}`)
}

async function doImport() {
  importing.value = true
  try {
    importResult.value = await importUsers(parsedUsers.value)
    if (importResult.value.failCount === 0) {
      ElMessage.success(`全部导入成功（${importResult.value.successCount} 人）`)
    } else {
      ElMessage.warning(`成功 ${importResult.value.successCount} 人，失败 ${importResult.value.failCount} 人`)
    }
    parsedUsers.value = []
    importText.value = ''
    load()
  } catch (e) {
    ElMessage.error(e.message)
  } finally {
    importing.value = false
  }
}

// ---------- 重置密码 ----------
function openResetDialog(row) {
  resetTarget.value = row
  resetPassword.value = ''
  resetConfirm.value = ''
  resetVisible.value = true
}

async function doReset() {
  if (resetPassword.value.length < 6 || resetPassword.value.length > 32) {
    ElMessage.warning('密码长度需在 6-32 位之间')
    return
  }
  if (resetPassword.value !== resetConfirm.value) {
    ElMessage.warning('两次输入的密码不一致')
    return
  }
  resetting.value = true
  try {
    await resetPasswordApi(resetTarget.value.id, resetPassword.value)
    ElMessage.success('密码重置成功')
    resetVisible.value = false
    load()
  } catch (e) {
    ElMessage.error(e.message)
  } finally {
    resetting.value = false
  }
}

// ---------- 启用/禁用 ----------
async function toggleStatus(row) {
  const action = row.status === 1 ? '禁用' : '启用'
  try {
    await ElMessageBox.confirm(`确定${action}账号「${row.name}（${row.studentId}）」吗？`, '提示', { type: 'warning' })
    await updateUserStatus(row.id, row.status === 1 ? 0 : 1)
    ElMessage.success(`已${action}`)
    load()
  } catch {
    /* 取消操作 */
  }
}

onMounted(load)
</script>

<style scoped>
.toolbar {
  display: flex;
  justify-content: space-between;
  margin-bottom: 14px;
}

.search-area {
  display: flex;
  gap: 10px;
}

.search-input {
  width: 260px;
}

.user-table {
  background: #fff;
}

.pager {
  display: flex;
  justify-content: flex-end;
  margin-top: 14px;
}

.import-actions {
  display: flex;
  gap: 10px;
  margin-top: 10px;
}

.mr4 {
  margin-right: 4px;
}

.mb12 {
  margin-bottom: 12px;
}

.mt8 {
  margin-top: 8px;
}

.text-muted {
  color: #c0c4cc;
}
</style>
