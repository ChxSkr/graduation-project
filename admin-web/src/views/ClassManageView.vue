<template>
  <div>
    <!-- 工具栏 -->
    <div class="toolbar">
      <div class="search-area">
        <el-input v-model="grade" placeholder="年级，如 2021级" class="type-select" clearable @keyup.enter="search" />
        <el-input v-model="major" placeholder="专业，如 软件工程" class="type-select" clearable @keyup.enter="search" />
        <el-input
          v-model="keyword"
          placeholder="按班级名称 / 专业 / 年级 / 辅导员搜索"
          clearable
          class="search-input"
          @keyup.enter="search"
          @clear="search"
        >
          <template #prefix><el-icon><Search /></el-icon></template>
        </el-input>
        <el-button type="primary" @click="search">搜索</el-button>
        <el-button @click="resetSearch">重置</el-button>
      </div>
      <div class="tool-actions">
        <el-button type="success" @click="openCreate">
          <el-icon class="mr4"><Plus /></el-icon>新增班级
        </el-button>
      </div>
    </div>

    <el-alert
      title="班级是学生与教师的共同组织维度：学生归属班级（可查看同班同学），教师按授课班级关联（可查看所教班级学生名单）"
      type="info"
      show-icon
      :closable="false"
      class="mb12"
    />

    <!-- 班级表格 -->
    <el-table :data="records" v-loading="loading" border stripe class="class-table">
      <el-table-column prop="id" label="ID" width="64" />
      <el-table-column prop="className" label="班级名称" min-width="160" show-overflow-tooltip />
      <el-table-column prop="grade" label="年级" width="100" />
      <el-table-column prop="major" label="专业" width="150" show-overflow-tooltip />
      <el-table-column prop="college" label="所属学院" min-width="170" show-overflow-tooltip />
      <el-table-column label="辅导员" width="100">
        <template #default="{ row }">{{ row.counselor || '-' }}</template>
      </el-table-column>
      <el-table-column label="人数" width="82">
        <template #default="{ row }">
          <el-tag :type="row.studentCount > 0 ? 'success' : 'info'" effect="light">
            {{ row.studentCount ?? 0 }} 人
          </el-tag>
        </template>
      </el-table-column>
      <el-table-column label="任课课程" width="96">
        <template #default="{ row }">{{ row.courseCount ?? 0 }} 门</template>
      </el-table-column>
      <el-table-column label="操作" width="248" fixed="right">
        <template #default="{ row }">
          <el-button link type="primary" @click="openStudents(row)">查看学生</el-button>
          <el-button link type="primary" @click="openAssign(row)">学生分班</el-button>
          <el-button link type="primary" @click="openEdit(row)">编辑</el-button>
          <el-button link type="danger" @click="doDelete(row)">删除</el-button>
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

    <!-- 新增 / 编辑班级 -->
    <el-dialog v-model="formVisible" :title="form.id ? '编辑班级' : '新增班级'" width="480px">
      <el-form :model="form" label-width="88px">
        <el-form-item label="班级名称" required>
          <el-input v-model="form.className" placeholder="如 2021级软件工程1班" />
        </el-form-item>
        <el-form-item label="年级" required>
          <el-input v-model="form.grade" placeholder="如 2021级" />
        </el-form-item>
        <el-form-item label="专业" required>
          <el-input v-model="form.major" placeholder="如 软件工程" />
        </el-form-item>
        <el-form-item label="所属学院">
          <el-input v-model="form.college" placeholder="如 计算机与软件工程学院" />
        </el-form-item>
        <el-form-item label="辅导员">
          <el-input v-model="form.counselor" placeholder="选填" />
        </el-form-item>
        <el-form-item label="备注">
          <el-input v-model="form.remark" type="textarea" :rows="2" placeholder="选填" />
        </el-form-item>
      </el-form>
      <el-alert
        v-if="form.id"
        title="修改班级名称后，教师课表中记录的班级名称会同步更新"
        type="warning"
        :closable="false"
        class="mt8"
      />
      <template #footer>
        <el-button @click="formVisible = false">取消</el-button>
        <el-button type="primary" :loading="saving" @click="saveForm">保存</el-button>
      </template>
    </el-dialog>

    <!-- 班级学生名单 -->
    <el-drawer v-model="studentsVisible" :title="studentDrawerTitle" size="560px">
      <div class="drawer-toolbar">
        <el-button type="primary" size="small" @click="openAssign(currentClass)">学生分班</el-button>
        <span class="drawer-tip">共 {{ students.length }} 人</span>
      </div>
      <el-table :data="students" v-loading="studentsLoading" border stripe size="small">
        <el-table-column prop="studentId" label="学号" width="120" />
        <el-table-column prop="name" label="姓名" width="90" show-overflow-tooltip />
        <el-table-column label="手机号" width="130">
          <template #default="{ row }">{{ row.phone || '-' }}</template>
        </el-table-column>
        <el-table-column label="邮箱" min-width="180" show-overflow-tooltip>
          <template #default="{ row }">{{ row.email || '-' }}</template>
        </el-table-column>
        <el-table-column label="操作" width="80" fixed="right">
          <template #default="{ row }">
            <el-button link type="danger" @click="doRemoveStudent(row)">移出</el-button>
          </template>
        </el-table-column>
      </el-table>
      <el-empty v-if="!studentsLoading && students.length === 0" description="该班级暂无学生，可通过「学生分班」添加" />
    </el-drawer>

    <!-- 学生分班 -->
    <el-dialog v-model="assignVisible" :title="assignTitle" width="680px">
      <el-alert
        title="候选为与班级同年级、同专业的学生；已分到其他班级的学生会从原班级移出到本班"
        type="info"
        :closable="false"
        class="mb12"
      />
      <div class="assign-toolbar">
        <el-input
          v-model="assignKeyword"
          placeholder="按学号 / 姓名搜索"
          clearable
          class="search-input"
          @keyup.enter="loadCandidates"
          @clear="loadCandidates"
        >
          <template #prefix><el-icon><Search /></el-icon></template>
        </el-input>
        <el-button @click="loadCandidates">搜索</el-button>
      </div>
      <el-table
        ref="candidateTableRef"
        :data="candidates"
        v-loading="candidatesLoading"
        border
        stripe
        height="320"
        @selection-change="onCandidateChange"
      >
        <el-table-column type="selection" width="46" />
        <el-table-column prop="studentId" label="学号" width="120" />
        <el-table-column prop="name" label="姓名" width="100" show-overflow-tooltip />
        <el-table-column label="当前班级" min-width="170" show-overflow-tooltip>
          <template #default="{ row }">
            <span v-if="row.className">{{ row.className }}</span>
            <el-tag v-else type="warning" effect="light">未分班</el-tag>
          </template>
        </el-table-column>
        <el-table-column label="手机号" width="130">
          <template #default="{ row }">{{ row.phone || '-' }}</template>
        </el-table-column>
      </el-table>
      <el-empty v-if="!candidatesLoading && candidates.length === 0" description="没有可分配的学生" />
      <template #footer>
        <span class="footer-tip">已选 {{ candidateSelection.length }} 人</span>
        <el-button @click="assignVisible = false">取消</el-button>
        <el-button
          type="primary"
          :disabled="candidateSelection.length === 0"
          :loading="assigning"
          @click="doAssign"
        >
          确定分班
        </el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup>
import { computed, onMounted, reactive, ref } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { Plus, Search } from '@element-plus/icons-vue'
import {
  assignStudents,
  createClass,
  deleteClass,
  listAssignCandidates,
  listClassStudents,
  pageClasses,
  removeStudent,
  updateClass
} from '../api/class'

// ---------------- 列表 ----------------
const loading = ref(false)
const records = ref([])
const total = ref(0)
const current = ref(1)
const size = ref(10)
const keyword = ref('')
const grade = ref('')
const major = ref('')

async function load() {
  loading.value = true
  try {
    const page = await pageClasses({
      current: current.value,
      size: size.value,
      keyword: keyword.value.trim(),
      grade: grade.value.trim(),
      major: major.value.trim()
    })
    records.value = page.records || []
    total.value = page.total || 0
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

function resetSearch() {
  keyword.value = ''
  grade.value = ''
  major.value = ''
  search()
}

// ---------------- 新增 / 编辑 ----------------
const formVisible = ref(false)
const saving = ref(false)
const form = reactive({
  id: null,
  className: '',
  grade: '',
  major: '',
  college: '',
  counselor: '',
  remark: ''
})

function resetForm() {
  form.id = null
  form.className = ''
  form.grade = ''
  form.major = ''
  form.college = ''
  form.counselor = ''
  form.remark = ''
}

function openCreate() {
  resetForm()
  formVisible.value = true
}

function openEdit(row) {
  resetForm()
  form.id = row.id
  form.className = row.className || ''
  form.grade = row.grade || ''
  form.major = row.major || ''
  form.college = row.college || ''
  form.counselor = row.counselor || ''
  form.remark = row.remark || ''
  formVisible.value = true
}

async function saveForm() {
  if (!form.className.trim() || !form.grade.trim() || !form.major.trim()) {
    ElMessage.warning('班级名称、年级、专业为必填项')
    return
  }
  const payload = {
    className: form.className.trim(),
    grade: form.grade.trim(),
    major: form.major.trim(),
    college: form.college.trim(),
    counselor: form.counselor.trim(),
    remark: form.remark.trim()
  }
  saving.value = true
  try {
    if (form.id) {
      await updateClass(form.id, payload)
      ElMessage.success('班级已更新')
    } else {
      await createClass(payload)
      ElMessage.success('班级已创建')
    }
    formVisible.value = false
    load()
  } catch (e) {
    ElMessage.error(e.message)
  } finally {
    saving.value = false
  }
}

async function doDelete(row) {
  try {
    await ElMessageBox.confirm(
      `确定删除班级「${row.className}」吗？班内仍有学生时无法删除。`,
      '提示',
      { type: 'warning' }
    )
  } catch {
    return
  }
  try {
    await deleteClass(row.id)
    ElMessage.success('班级已删除')
    load()
  } catch (e) {
    ElMessage.error(e.message)
  }
}

// ---------------- 学生名单 ----------------
const studentsVisible = ref(false)
const studentsLoading = ref(false)
const students = ref([])
const currentClass = ref(null)

const studentDrawerTitle = computed(() =>
  currentClass.value ? `${currentClass.value.className} · 学生名单` : '学生名单'
)

async function openStudents(row) {
  currentClass.value = row
  studentsVisible.value = true
  await loadStudents()
}

async function loadStudents() {
  if (!currentClass.value) return
  studentsLoading.value = true
  try {
    students.value = await listClassStudents(currentClass.value.id)
  } catch (e) {
    ElMessage.error(e.message)
  } finally {
    studentsLoading.value = false
  }
}

async function doRemoveStudent(row) {
  try {
    await ElMessageBox.confirm(
      `确定将「${row.name}」移出班级？移出后该生将变为未分班状态。`,
      '提示',
      { type: 'warning' }
    )
  } catch {
    return
  }
  try {
    await removeStudent(currentClass.value.id, row.id)
    ElMessage.success('学生已移出班级')
    await loadStudents()
    load()
  } catch (e) {
    ElMessage.error(e.message)
  }
}

// ---------------- 学生分班 ----------------
const assignVisible = ref(false)
const candidatesLoading = ref(false)
const candidates = ref([])
const assignKeyword = ref('')
const candidateSelection = ref([])
const candidateTableRef = ref(null)
const assigning = ref(false)

const assignTitle = computed(() =>
  currentClass.value ? `学生分班 · ${currentClass.value.className}` : '学生分班'
)

function openAssign(row) {
  currentClass.value = row
  assignKeyword.value = ''
  candidateSelection.value = []
  assignVisible.value = true
  loadCandidates()
}

async function loadCandidates() {
  if (!currentClass.value) return
  candidatesLoading.value = true
  try {
    candidates.value = await listAssignCandidates(currentClass.value.id, assignKeyword.value.trim())
    candidateSelection.value = []
  } catch (e) {
    ElMessage.error(e.message)
  } finally {
    candidatesLoading.value = false
  }
}

function onCandidateChange(rows) {
  candidateSelection.value = rows
}

async function doAssign() {
  assigning.value = true
  try {
    const ids = candidateSelection.value.map((item) => item.id)
    const updated = await assignStudents(currentClass.value.id, ids)
    ElMessage.success(`已分班 ${updated} 名学生`)
    assignVisible.value = false
    await loadStudents()
    load()
  } catch (e) {
    ElMessage.error(e.message)
  } finally {
    assigning.value = false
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
  gap: 10px;
}

.search-input {
  width: 250px;
}

.type-select {
  width: 130px;
}

.tool-actions {
  display: flex;
  gap: 10px;
}

.class-table {
  background: #fff;
}

.pager {
  display: flex;
  justify-content: flex-end;
  margin-top: 14px;
}

.drawer-toolbar {
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin-bottom: 12px;
}

.drawer-tip {
  font-size: 13px;
  color: #909399;
}

.assign-toolbar {
  display: flex;
  gap: 10px;
  margin-bottom: 12px;
}

.footer-tip {
  float: left;
  font-size: 13px;
  color: #909399;
  line-height: 32px;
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
</style>
