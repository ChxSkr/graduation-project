<template>
  <div>
    <!-- 工具栏 -->
    <div class="toolbar">
      <div class="search-area">
        <el-select v-model="userType" class="type-select" @change="onUserTypeChange">
          <el-option
            v-for="opt in userTypeOptions"
            :key="opt.value"
            :label="opt.label"
            :value="opt.value"
          />
        </el-select>
        <el-input
          v-if="userType === 'STUDENT'"
          v-model="college"
          placeholder="学院，如 计算机与软件工程学院"
          clearable
          class="filter-input"
          @keyup.enter="search"
          @clear="search"
        />
        <el-input
          v-if="userType === 'STUDENT'"
          v-model="major"
          placeholder="专业，如 软件工程"
          clearable
          class="filter-input"
          @keyup.enter="search"
          @clear="search"
        />
        <el-select v-model="status" class="type-select" @change="search">
          <el-option
            v-for="opt in statusOptions"
            :key="opt.value"
            :label="opt.label"
            :value="opt.value"
          />
        </el-select>
        <el-input
          v-model="keyword"
          placeholder="按学号/工号/账号 / 姓名搜索"
          clearable
          class="search-input"
          @keyup.enter="search"
          @clear="search"
        >
          <template #prefix><el-icon><Search /></el-icon></template>
        </el-input>
        <el-button type="primary" @click="search">搜索</el-button>
      </div>
      <div class="tool-actions">
        <el-button type="success" @click="openImportDialog">
          <el-icon class="mr4"><Upload /></el-icon>批量导入
        </el-button>
        <el-button :loading="exporting" @click="doExport">
          <el-icon class="mr4"><Download /></el-icon>导出 CSV
        </el-button>
      </div>
    </div>

    <!-- 批量操作条 -->
    <el-alert v-if="selection.length" type="info" :closable="false" class="mb12">
      <div class="batch-bar">
        <span class="batch-tip">已选 {{ selection.length }} 个账号{{ batchUserTypeLabel }}</span>
        <div>
          <el-button size="small" type="success" @click="doBatchStatus(1)">批量启用</el-button>
          <el-button size="small" type="danger" @click="doBatchStatus(0)">批量禁用</el-button>
          <el-button size="small" @click="clearSelection">取消选择</el-button>
        </div>
      </div>
    </el-alert>

    <!-- 用户表格 -->
    <el-table
      ref="tableRef"
      :data="records"
      v-loading="loading"
      border
      stripe
      class="user-table"
      @selection-change="onSelectionChange"
    >
      <el-table-column type="selection" :selectable="isSelectable" width="46" />
      <el-table-column prop="id" label="ID" width="64" />
      <el-table-column prop="account" label="账号/学号/工号" width="145" />
      <el-table-column prop="name" label="姓名" width="95" show-overflow-tooltip />
      <el-table-column label="角色" width="88">
        <template #default="{ row }">
          <el-tag :type="roleTagType(row.userType)" effect="light">{{ roleText(row.userType) }}</el-tag>
        </template>
      </el-table-column>
      <el-table-column label="学院 / 专业" min-width="170" show-overflow-tooltip>
        <template #default="{ row }">
          {{ row.college || '-' }}{{ row.major ? ' / ' + row.major : '' }}
        </template>
      </el-table-column>
      <el-table-column label="手机号" width="120">
        <template #default="{ row }">{{ row.phone || '-' }}</template>
      </el-table-column>
      <el-table-column label="状态" width="82">
        <template #default="{ row }">
          <el-tag :type="isEnabled(row) ? 'success' : 'danger'">
            {{ isEnabled(row) ? '正常' : '禁用' }}
          </el-tag>
        </template>
      </el-table-column>
      <el-table-column label="待改密" width="82">
        <template #default="{ row }">
          <el-tag v-if="row.mustChangePwd === 1" type="warning">首次登录</el-tag>
          <span v-else class="text-muted">—</span>
        </template>
      </el-table-column>
      <el-table-column label="创建时间" width="160">
        <template #default="{ row }">{{ formatTime(row.createTime) }}</template>
      </el-table-column>
      <el-table-column label="操作" width="252" fixed="right">
        <template #default="{ row }">
          <el-button link type="primary" @click="openDetail(row)">详情</el-button>
          <el-button link type="primary" @click="openEdit(row)">编辑</el-button>
          <el-button link type="warning" @click="openResetDialog(row)">重置密码</el-button>
          <el-button
            v-if="row.userType !== 'ADMIN'"
            link
            :type="isEnabled(row) ? 'danger' : 'success'"
            @click="toggleStatus(row)"
          >
            {{ isEnabled(row) ? '禁用' : '启用' }}
          </el-button>
          <el-button v-if="row.userType !== 'ADMIN'" link type="danger" @click="doDelete(row)">
            删除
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

    <!-- 用户详情抽屉 -->
    <el-drawer v-model="detailVisible" title="账号详情" size="420px">
      <el-descriptions v-if="detail" :column="1" border>
        <el-descriptions-item label="账号">{{ detail.account || '-' }}</el-descriptions-item>
        <el-descriptions-item label="姓名">{{ detail.name || '-' }}</el-descriptions-item>
        <el-descriptions-item label="角色">
          <el-tag :type="roleTagType(detail.userType)" effect="light">{{ roleText(detail.userType) }}</el-tag>
        </el-descriptions-item>
        <el-descriptions-item label="状态">
          <el-tag :type="isEnabled(detail) ? 'success' : 'danger'">{{ isEnabled(detail) ? '正常' : '禁用' }}</el-tag>
        </el-descriptions-item>
        <el-descriptions-item label="学院">{{ detail.college || '-' }}</el-descriptions-item>
        <el-descriptions-item label="专业">{{ detail.major || '-' }}</el-descriptions-item>
        <el-descriptions-item label="年级">{{ detail.grade || '-' }}</el-descriptions-item>
        <el-descriptions-item label="职称">{{ detail.title || '-' }}</el-descriptions-item>
        <el-descriptions-item label="手机号">{{ detail.phone || '-' }}</el-descriptions-item>
        <el-descriptions-item label="邮箱">{{ detail.email || '-' }}</el-descriptions-item>
        <el-descriptions-item label="待改密">
          {{ detail.mustChangePwd === 1 ? '是（首次登录需改密）' : '否' }}
        </el-descriptions-item>
        <el-descriptions-item label="创建时间">{{ formatTime(detail.createTime) }}</el-descriptions-item>
      </el-descriptions>
      <template #footer>
        <el-button @click="detailVisible = false">关闭</el-button>
        <el-button type="primary" @click="openEdit(detail)">编辑资料</el-button>
      </template>
    </el-drawer>

    <!-- 批量导入弹窗 -->
    <el-dialog v-model="importVisible" title="批量导入用户" width="760px" top="6vh">
      <el-alert
        title="每行一个用户，字段用英文逗号分隔：账号/学号/工号, 密码, 姓名, 学院, 专业, 年级（后三项可选，密码 6-32 位）"
        type="info"
        show-icon
        :closable="false"
        class="mb12"
      />
      <div class="import-role">
        <span class="import-role-label">导入角色：</span>
        <el-select v-model="importUserType" class="type-select">
          <el-option label="学生" value="STUDENT" />
          <el-option label="教师" value="TEACHER" />
        </el-select>
      </div>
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
        <el-table-column prop="account" label="账号/学号/工号" width="140" />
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

    <!-- 编辑资料弹窗 -->
    <el-dialog
      v-model="editVisible"
      :title="`编辑资料 — ${editTarget?.name || ''}（${editTarget?.account || ''}）`"
      width="480px"
    >
      <el-alert
        title="账号（学号/工号/管理账号）不可修改；修改密码请使用「重置密码」"
        type="info"
        show-icon
        :closable="false"
        class="mb12"
      />
      <el-form ref="editFormRef" :model="editForm" :rules="editRules" label-width="80px">
        <el-form-item label="姓名" prop="name">
          <el-input v-model="editForm.name" placeholder="请输入姓名" />
        </el-form-item>
        <el-form-item v-if="editUserType !== 'ADMIN'" label="学院" prop="college">
          <el-input v-model="editForm.college" placeholder="请输入学院" />
        </el-form-item>
        <el-form-item v-if="editUserType === 'STUDENT'" label="专业" prop="major">
          <el-input v-model="editForm.major" placeholder="请输入专业" />
        </el-form-item>
        <el-form-item v-if="editUserType === 'STUDENT'" label="年级" prop="grade">
          <el-input v-model="editForm.grade" placeholder="如 2021级" />
        </el-form-item>
        <el-form-item v-if="editUserType === 'TEACHER'" label="职称" prop="title">
          <el-input v-model="editForm.title" placeholder="如 副教授" />
        </el-form-item>
        <el-form-item label="手机号" prop="phone">
          <el-input v-model="editForm.phone" placeholder="请输入手机号" />
        </el-form-item>
        <el-form-item label="邮箱" prop="email">
          <el-input v-model="editForm.email" placeholder="请输入邮箱" />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="editVisible = false">取消</el-button>
        <el-button type="primary" :loading="editing" @click="doEdit">保存</el-button>
      </template>
    </el-dialog>

    <!-- 重置密码弹窗 -->
    <el-dialog v-model="resetVisible" :title="`重置密码 — ${resetTarget?.name}（${resetTarget?.account}）`" width="440px">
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
import { computed, onMounted, ref } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { Download, Search, Upload } from '@element-plus/icons-vue'
import {
  batchUpdateUserStatus,
  deleteUser,
  exportUsers,
  getUserDetail,
  importUsers,
  pageUsers,
  resetPassword as resetPasswordApi,
  updateUser,
  updateUserStatus
} from '../api/admin'
import { formatTime } from '../utils/format'

// 列表状态
const loading = ref(false)
const records = ref([])
const total = ref(0)
const current = ref(1)
const size = ref(10)
const keyword = ref('')
const userType = ref('')
const college = ref('')
const major = ref('')
const status = ref('')
const userTypeOptions = [
  { label: '全部角色', value: '' },
  { label: '学生', value: 'STUDENT' },
  { label: '教师', value: 'TEACHER' },
  { label: '管理员', value: 'ADMIN' }
]
const statusOptions = [
  { label: '全部状态', value: '' },
  { label: '正常', value: 1 },
  { label: '禁用', value: 0 }
]

// 表格多选
const tableRef = ref(null)
const selection = ref([])

// 详情抽屉
const detailVisible = ref(false)
const detail = ref(null)

// 编辑资料
const editVisible = ref(false)
const editTarget = ref(null)
const editUserType = ref('')
const editFormRef = ref(null)
const editForm = ref({ name: '', college: '', major: '', grade: '', title: '', phone: '', email: '' })
const editing = ref(false)
const editRules = {
  name: [{ required: true, message: '姓名不能为空', trigger: 'blur' }],
  email: [{ type: 'email', message: '邮箱格式不正确', trigger: 'blur' }],
  phone: [{ pattern: /^1[3-9]\d{9}$/, message: '手机号格式不正确', trigger: 'blur' }]
}

// 导入状态
const importVisible = ref(false)
const importText = ref('')
const importUserType = ref('STUDENT')
const parsedUsers = ref([])
const importing = ref(false)
const importResult = ref(null)

// 导出
const exporting = ref(false)

// 重置密码状态
const resetVisible = ref(false)
const resetTarget = ref(null)
const resetPassword = ref('')
const resetConfirm = ref('')
const resetting = ref(false)

/** userType：STUDENT / TEACHER / ADMIN */
function roleText(type) {
  return { STUDENT: '学生', TEACHER: '教师', ADMIN: '管理员' }[type] || type
}

function roleTagType(type) {
  return { STUDENT: '', TEACHER: 'warning', ADMIN: 'danger' }[type] || 'info'
}

/**
 * 账号是否启用：后端 status 1-正常 0-禁用
 * 仅 0 视为禁用，缺省按正常处理，避免字段缺失时误显示为「禁用」
 */
function isEnabled(row) {
  return row.status !== 0
}

/** 管理员账号不参与启禁用与删除，故不可勾选 */
function isSelectable(row) {
  return row.userType !== 'ADMIN'
}

/** 批量操作要求同角色：三张身份表主键会撞号，接口必须带 userType */
const batchUserTypeLabel = computed(() => {
  if (!selection.value.length) return ''
  const types = [...new Set(selection.value.map((r) => r.userType))]
  return types.length === 1 ? `（${roleText(types[0])}）` : '（角色不一致）'
})

async function load() {
  loading.value = true
  try {
    const page = await pageUsers(
      current.value,
      size.value,
      keyword.value.trim() || undefined,
      userType.value || undefined,
      status.value,
      // 学院/专业仅学生维度，非学生角色不参与筛选
      isStudentFilter() ? college.value.trim() || undefined : undefined,
      isStudentFilter() ? major.value.trim() || undefined : undefined
    )
    records.value = page.records || []
    total.value = Number(page.total || 0)
    clearSelection()
  } catch (e) {
    ElMessage.error(e.message)
  } finally {
    loading.value = false
  }
}

/** 是否处于学生维度的筛选（学院/专业输入仅在此时可见生效） */
function isStudentFilter() {
  return userType.value === 'STUDENT'
}

/** 切换角色：离开学生维度时清空学院/专业，避免隐藏条件残留影响结果 */
function onUserTypeChange() {
  if (!isStudentFilter()) {
    college.value = ''
    major.value = ''
  }
  search()
}

function search() {
  current.value = 1
  load()
}

function onSelectionChange(rows) {
  selection.value = rows
}

function clearSelection() {
  tableRef.value?.clearSelection()
  selection.value = []
}

// ---------- 详情 ----------
async function openDetail(row) {
  try {
    detail.value = await getUserDetail(row.id, row.userType)
    detailVisible.value = true
  } catch (e) {
    ElMessage.error(e.message)
  }
}

// ---------- 编辑资料 ----------
async function openEdit(row) {
  if (!row) return
  editTarget.value = row
  editUserType.value = row.userType
  try {
    const data = await getUserDetail(row.id, row.userType)
    editForm.value = {
      name: data.name || '',
      college: data.college || '',
      major: data.major || '',
      grade: data.grade || '',
      title: data.title || '',
      phone: data.phone || '',
      email: data.email || ''
    }
    editVisible.value = true
  } catch (e) {
    ElMessage.error(e.message)
  }
}

async function doEdit() {
  try {
    await editFormRef.value.validate()
  } catch {
    return // 校验未通过
  }
  editing.value = true
  try {
    await updateUser(editTarget.value.id, { ...editForm.value }, editTarget.value.userType)
    ElMessage.success('资料已更新')
    editVisible.value = false
    detailVisible.value = false
    load()
  } catch (e) {
    ElMessage.error(e.message)
  } finally {
    editing.value = false
  }
}

// ---------- 启用/禁用 ----------
async function toggleStatus(row) {
  const nextStatus = isEnabled(row) ? 0 : 1
  const action = nextStatus === 1 ? '启用' : '禁用'
  try {
    await ElMessageBox.confirm(`确定${action}账号「${row.name}（${row.account}）」吗？`, '提示', { type: 'warning' })
  } catch {
    return // 用户取消，不改动
  }
  try {
    await updateUserStatus(row.id, nextStatus, row.userType)
    ElMessage.success(`已${action}`)
    load()
  } catch (e) {
    // 接口失败必须显式提示，不能静默吞掉（否则表现为「点了没反应」）
    ElMessage.error(e.message || `${action}失败`)
  }
}

// ---------- 批量启用/禁用 ----------
async function doBatchStatus(targetStatus) {
  const action = targetStatus === 1 ? '启用' : '禁用'
  const types = [...new Set(selection.value.map((r) => r.userType))]
  if (types.length !== 1) {
    ElMessage.warning('所选账号角色不一致，请先按单一角色筛选后再批量操作')
    return
  }
  const userTypeValue = types[0]
  const ids = selection.value.map((r) => r.id)
  try {
    await ElMessageBox.confirm(`确定${action}所选 ${ids.length} 个账号吗？`, '批量操作确认', { type: 'warning' })
  } catch {
    return
  }
  try {
    await batchUpdateUserStatus(ids, targetStatus, userTypeValue)
    ElMessage.success(`已${action} ${ids.length} 个账号`)
    load()
  } catch (e) {
    ElMessage.error(e.message || `批量${action}失败`)
  }
}

// ---------- 删除 ----------
async function doDelete(row) {
  try {
    await ElMessageBox.confirm(
      `确定删除账号「${row.name}（${row.account}）」吗？删除后该账号将无法登录。`,
      '删除确认',
      { type: 'warning', confirmButtonText: '确认删除' }
    )
  } catch {
    return
  }
  try {
    await deleteUser(row.id, row.userType)
    ElMessage.success('账号已删除')
    load()
  } catch (e) {
    ElMessage.error(e.message || '删除失败')
  }
}

// ---------- 导出 ----------
async function doExport() {
  exporting.value = true
  try {
    const { blob, filename } = await exportUsers(
      keyword.value.trim() || undefined,
      userType.value || undefined,
      status.value,
      // 导出与列表口径保持一致：仅学生维度附带学院/专业
      isStudentFilter() ? college.value.trim() || undefined : undefined,
      isStudentFilter() ? major.value.trim() || undefined : undefined
    )
    const url = window.URL.createObjectURL(blob)
    const link = document.createElement('a')
    link.href = url
    link.download = filename
    document.body.appendChild(link)
    link.click()
    document.body.removeChild(link)
    window.URL.revokeObjectURL(url)
    ElMessage.success('已按当前筛选条件导出')
  } catch (e) {
    ElMessage.error(e.message || '导出失败')
  } finally {
    exporting.value = false
  }
}

// ---------- 批量导入 ----------
function openImportDialog() {
  importVisible.value = true
  importResult.value = null
}

/** 解析粘贴文本为用户数组（账号/学号/工号,密码,姓名,学院,专业,年级） */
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
      errors.push(`第 ${i + 1} 行：字段不足（至少需要 账号/学号/工号,密码,姓名）`)
      return
    }
    if (cols[1].length < 6 || cols[1].length > 32) {
      errors.push(`第 ${i + 1} 行（${cols[0]}）：密码长度需在 6-32 位之间`)
      return
    }
    users.push({
      account: cols[0],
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
    importResult.value = await importUsers(parsedUsers.value, importUserType.value)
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
    await resetPasswordApi(resetTarget.value.id, resetPassword.value, resetTarget.value.userType)
    ElMessage.success('密码重置成功')
    resetVisible.value = false
    load()
  } catch (e) {
    ElMessage.error(e.message)
  } finally {
    resetting.value = false
  }
}

onMounted(load)
</script>

<style scoped>
.toolbar {
  display: flex;
  justify-content: space-between;
  align-items: center;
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
  width: 250px;
}

.type-select {
  width: 130px;
}

.filter-input {
  width: 190px;
}

.tool-actions {
  display: flex;
  gap: 10px;
}

.batch-bar {
  display: flex;
  align-items: center;
  justify-content: space-between;
}

.batch-tip {
  font-size: 13px;
}

.import-role {
  display: flex;
  align-items: center;
  margin-bottom: 10px;
}

.import-role-label {
  font-size: 13px;
  color: #606266;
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
