<template>
  <div>
    <el-tabs v-model="activeTab">
      <!-- ==================== 课表导入 ==================== -->
      <el-tab-pane label="课表导入" name="import">
        <el-alert
          title="按班级导入课表：填写年级与专业定位班级，粘贴该班级课表，系统为学生生成学生课表，并按授课教师姓名生成教师课表"
          type="info"
          show-icon
          :closable="false"
          class="mb12"
        />

        <div class="class-form">
          <el-input v-model="grade" placeholder="年级，如 2021级" class="w180" />
          <el-input v-model="major" placeholder="专业，如 软件工程" class="w180" />
          <el-input v-model="className" placeholder="班级名称（选填，默认 年级+专业）" class="w260" />
          <el-checkbox v-model="overwrite">覆盖该班级原有课表</el-checkbox>
        </div>

        <el-alert
          title="每行一门课程，英文逗号分隔：课程名称, 授课教师, 教室, 星期(1-7), 开始节次, 结束节次, 起始周, 结束周, 学分, 颜色, 备注（后三项可选）"
          type="info"
          :closable="false"
          class="mb12 mt8"
        />
        <el-input
          v-model="importText"
          type="textarea"
          :rows="7"
          placeholder="示例：&#10;数据结构,王教授,教1-201,1,1,2,1,16,4,#0A59F7,专业必修课&#10;计算机网络,李教授,教2-305,1,5,6,1,16,3"
        />
        <div class="import-actions">
          <el-button @click="parseImport">解析预览</el-button>
          <el-button
            type="primary"
            :disabled="parsedCourses.length === 0"
            :loading="importing"
            @click="doImport"
          >
            导入 {{ parsedCourses.length ? `（${parsedCourses.length} 门）` : '' }}
          </el-button>
        </div>

        <el-table v-if="parsedCourses.length" :data="parsedCourses" border max-height="260" class="mt8">
          <el-table-column prop="name" label="课程名称" min-width="140" />
          <el-table-column label="授课教师" width="100">
            <template #default="{ row }">{{ row.teacher || '-' }}</template>
          </el-table-column>
          <el-table-column label="教室" width="110">
            <template #default="{ row }">{{ row.classroom || '-' }}</template>
          </el-table-column>
          <el-table-column label="星期" width="70">
            <template #default="{ row }">{{ weekDayText(row.dayOfWeek) }}</template>
          </el-table-column>
          <el-table-column label="节次" width="90">
            <template #default="{ row }">第{{ row.startSection }}-{{ row.endSection }}节</template>
          </el-table-column>
          <el-table-column label="周次" width="100">
            <template #default="{ row }">第{{ row.weekStart }}-{{ row.weekEnd }}周</template>
          </el-table-column>
          <el-table-column label="学分" width="70">
            <template #default="{ row }">{{ row.credit ?? '-' }}</template>
          </el-table-column>
        </el-table>

        <el-result
          v-if="importResult"
          :icon="importResult.studentCourseCount + importResult.teacherCourseCount > 0 ? 'success' : 'warning'"
          class="mt12"
          :title="`导入完成：学生课表 ${importResult.studentCourseCount} 条，教师课表 ${importResult.teacherCourseCount} 条`"
          :sub-title="`命中学生 ${importResult.studentCount} 人，教师 ${importResult.teacherCount} 人，课程 ${importResult.courseCount} 门`"
        />
        <el-alert
          v-if="importResult && importResult.messages && importResult.messages.length"
          type="warning"
          :closable="false"
          class="mt8"
        >
          <div v-for="(msg, i) in importResult.messages" :key="i">{{ msg }}</div>
        </el-alert>

        <el-divider />

        <div class="class-form">
          <span class="section-title">班级课表查询</span>
          <el-input v-model="queryGrade" placeholder="年级，如 2021级" class="w180" />
          <el-input v-model="queryMajor" placeholder="专业，如 软件工程" class="w180" />
          <el-button type="primary" :loading="querying" @click="loadClassCourses">查询</el-button>
        </div>
        <el-table :data="classCourses" v-loading="querying" border stripe>
          <el-table-column prop="name" label="课程名称" min-width="140" />
          <el-table-column label="授课教师" width="110">
            <template #default="{ row }">{{ row.teacher || '-' }}</template>
          </el-table-column>
          <el-table-column label="教室" width="120">
            <template #default="{ row }">{{ row.classroom || '-' }}</template>
          </el-table-column>
          <el-table-column label="上课时间" width="150">
            <template #default="{ row }">
              {{ timeText(row.dayOfWeek, row.startSection, row.endSection) }}
            </template>
          </el-table-column>
          <el-table-column label="起止周" width="120">
            <template #default="{ row }">第{{ row.weekStart }}-{{ row.weekEnd }}周</template>
          </el-table-column>
          <el-table-column label="学分" width="80">
            <template #default="{ row }">{{ row.credit ?? '-' }}</template>
          </el-table-column>
        </el-table>
      </el-tab-pane>

      <!-- ==================== 调课审批 ==================== -->
      <el-tab-pane label="调课审批" name="approval">
        <div class="toolbar">
          <div class="search-area">
            <el-select v-model="changeStatus" class="type-select" @change="loadChanges">
              <el-option label="全部状态" value="" />
              <el-option label="待审批" value="pending" />
              <el-option label="已通过" value="approved" />
              <el-option label="已驳回" value="rejected" />
            </el-select>
            <el-button :loading="loadingChanges" @click="loadChanges">刷新</el-button>
          </div>
        </div>

        <el-table :data="changes" v-loading="loadingChanges" border stripe>
          <el-table-column prop="courseName" label="课程" min-width="130" show-overflow-tooltip />
          <el-table-column label="申请教师" width="100">
            <template #default="{ row }">{{ row.teacherName || '-' }}</template>
          </el-table-column>
          <el-table-column label="原上课时间 / 地点" min-width="180">
            <template #default="{ row }">
              <div>{{ timeText(row.oldDayOfWeek, row.oldStartSection, row.oldEndSection) }}</div>
              <div class="text-muted">{{ row.oldClassroom || '未设置' }}</div>
            </template>
          </el-table-column>
          <el-table-column label="新上课时间 / 地点" min-width="180">
            <template #default="{ row }">
              <div class="text-primary">{{ timeText(row.newDayOfWeek, row.newStartSection, row.newEndSection) }}</div>
              <div class="text-primary">{{ row.newClassroom || '未设置' }}</div>
            </template>
          </el-table-column>
          <el-table-column prop="reason" label="调课理由" min-width="160" show-overflow-tooltip />
          <el-table-column label="状态" width="96">
            <template #default="{ row }">
              <el-tag :type="statusTagType(row.status)">{{ statusText(row.status) }}</el-tag>
            </template>
          </el-table-column>
          <el-table-column label="提交时间" width="160">
            <template #default="{ row }">{{ formatTime(row.createTime) }}</template>
          </el-table-column>
          <el-table-column label="操作" width="150" fixed="right">
            <template #default="{ row }">
              <template v-if="row.status === 'pending'">
                <el-button link type="success" :loading="reviewing === row.id" @click="doReview(row, true)">通过</el-button>
                <el-button link type="danger" :loading="reviewing === row.id" @click="doReview(row, false)">驳回</el-button>
              </template>
              <span v-else class="text-muted">{{ row.approverName ? '审批人：' + row.approverName : '—' }}</span>
            </template>
          </el-table-column>
        </el-table>
      </el-tab-pane>
    </el-tabs>
  </div>
</template>

<script setup>
import { onMounted, ref } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import {
  importCourses,
  listClassCourses as listClassCoursesApi,
  listCourseChanges,
  reviewCourseChange
} from '../api/course'
import { formatTime } from '../utils/format'

const WEEK_DAYS = ['一', '二', '三', '四', '五', '六', '日']

const activeTab = ref('import')

// ---------- 课表导入 ----------
const grade = ref('')
const major = ref('')
const className = ref('')
const overwrite = ref(true)
const importText = ref('')
const parsedCourses = ref([])
const importing = ref(false)
const importResult = ref(null)

// ---------- 班级课表查询 ----------
const queryGrade = ref('')
const queryMajor = ref('')
const classCourses = ref([])
const querying = ref(false)

// ---------- 调课审批 ----------
const changeStatus = ref('pending')
const changes = ref([])
const loadingChanges = ref(false)
const reviewing = ref(null)

function weekDayText(day) {
  if (!day || day < 1 || day > 7) return '-'
  return '周' + WEEK_DAYS[day - 1]
}

function timeText(day, start, end) {
  if (!start || !end) return '-'
  return weekDayText(day) + ' 第' + start + '-' + end + '节'
}

function statusText(status) {
  return { pending: '待审批', approved: '已通过', rejected: '已驳回' }[status] || status
}

function statusTagType(status) {
  return { pending: 'warning', approved: 'success', rejected: 'danger' }[status] || 'info'
}

/** 解析粘贴文本为课程数组（课程名称,授课教师,教室,星期,开始节次,结束节次,起始周,结束周,学分,颜色,备注） */
function parseImport() {
  importResult.value = null
  parsedCourses.value = []
  const lines = importText.value.split('\n').map((l) => l.trim()).filter(Boolean)
  if (lines.length === 0) {
    ElMessage.warning('请先粘贴课表数据')
    return
  }
  const courses = []
  const errors = []
  lines.forEach((line, i) => {
    const cols = line.split(/[,，\t]/).map((c) => c.trim())
    const name = cols[0]
    if (!name) {
      errors.push(`第 ${i + 1} 行：缺少课程名称`)
      return
    }
    const dayOfWeek = Number(cols[3])
    const startSection = Number(cols[4])
    const endSection = Number(cols[5])
    const weekStart = Number(cols[6])
    const weekEnd = Number(cols[7])
    if (!(dayOfWeek >= 1 && dayOfWeek <= 7)) {
      errors.push(`第 ${i + 1} 行（${name}）：星期需为 1-7`)
      return
    }
    if (!(startSection >= 1 && startSection <= 12) || !(endSection >= 1 && endSection <= 12)) {
      errors.push(`第 ${i + 1} 行（${name}）：节次需为 1-12`)
      return
    }
    if (startSection > endSection) {
      errors.push(`第 ${i + 1} 行（${name}）：开始节次不能大于结束节次`)
      return
    }
    if (!(weekStart >= 1) || !(weekEnd >= 1) || weekStart > weekEnd) {
      errors.push(`第 ${i + 1} 行（${name}）：周次不合法`)
      return
    }
    courses.push({
      name,
      teacher: cols[1] || undefined,
      classroom: cols[2] || undefined,
      dayOfWeek,
      startSection,
      endSection,
      weekStart,
      weekEnd,
      credit: cols[8] !== undefined && cols[8] !== '' ? Number(cols[8]) : undefined,
      color: cols[9] || undefined,
      remark: cols[10] || undefined
    })
  })
  if (errors.length) {
    ElMessage.error(errors[0] + (errors.length > 1 ? ` 等 ${errors.length} 处问题` : ''))
  }
  if (courses.length === 0) return
  parsedCourses.value = courses
  ElMessage.success(`解析成功 ${courses.length} 门课程${errors.length ? `，${errors.length} 行有问题` : ''}`)
}

async function doImport() {
  if (!grade.value.trim() || !major.value.trim()) {
    ElMessage.warning('请先填写年级与专业')
    return
  }
  importing.value = true
  try {
    importResult.value = await importCourses({
      grade: grade.value.trim(),
      major: major.value.trim(),
      className: className.value.trim() || undefined,
      overwrite: overwrite.value,
      courses: parsedCourses.value
    })
    ElMessage.success(`导入完成：学生课表 ${importResult.value.studentCourseCount} 条，教师课表 ${importResult.value.teacherCourseCount} 条`)
    parsedCourses.value = []
    importText.value = ''
    if (queryGrade.value.trim() && queryMajor.value.trim()) {
      loadClassCourses()
    }
  } catch (e) {
    ElMessage.error(e.message)
  } finally {
    importing.value = false
  }
}

async function loadClassCourses() {
  if (!queryGrade.value.trim() || !queryMajor.value.trim()) {
    ElMessage.warning('请填写年级与专业')
    return
  }
  querying.value = true
  try {
    classCourses.value = await listClassCoursesApi(queryGrade.value.trim(), queryMajor.value.trim())
    if (classCourses.value.length === 0) {
      ElMessage.info('未查询到该班级课表')
    }
  } catch (e) {
    ElMessage.error(e.message)
  } finally {
    querying.value = false
  }
}

async function loadChanges() {
  loadingChanges.value = true
  try {
    changes.value = await listCourseChanges(changeStatus.value || undefined)
  } catch (e) {
    ElMessage.error(e.message)
  } finally {
    loadingChanges.value = false
  }
}

async function doReview(row, approved) {
  const action = approved ? '通过' : '驳回'
  let remark = ''
  try {
    const { value } = await ElMessageBox.prompt(
      `确定${action}「${row.courseName}」的调课申请吗？${approved ? '通过后将自动更新课表。' : ''}`,
      `${action}调课申请`,
      {
        type: 'warning',
        inputPlaceholder: '审批备注（选填）',
        inputValue: '',
        confirmButtonText: `确认${action}`,
        cancelButtonText: '取消'
      }
    )
    remark = value || ''
  } catch {
    return
  }
  reviewing.value = row.id
  try {
    await reviewCourseChange(row.id, approved, remark)
    ElMessage.success(approved ? '已通过，课表已更新' : '已驳回')
    loadChanges()
  } catch (e) {
    ElMessage.error(e.message)
  } finally {
    reviewing.value = null
  }
}

onMounted(loadChanges)
</script>

<style scoped>
.class-form {
  display: flex;
  align-items: center;
  gap: 10px;
  flex-wrap: wrap;
  margin-bottom: 10px;
}

.w180 {
  width: 180px;
}

.w260 {
  width: 260px;
}

.section-title {
  font-size: 15px;
  font-weight: 600;
  color: #1f2d3d;
}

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

.type-select {
  width: 140px;
}

.import-actions {
  display: flex;
  gap: 10px;
  margin-top: 10px;
}

.mb12 {
  margin-bottom: 12px;
}

.mt8 {
  margin-top: 8px;
}

.mt12 {
  margin-top: 12px;
}

.text-muted {
  color: #909399;
  font-size: 12px;
}

.text-primary {
  color: #1890ff;
  font-size: 12px;
}
</style>
