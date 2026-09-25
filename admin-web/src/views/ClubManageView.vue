<template>
  <div>
    <el-tabs v-model="activeTab">
      <!-- ==================== 社团列表 ==================== -->
      <el-tab-pane label="社团列表" name="clubs">
        <el-alert
          title="当前平台已成立的社团信息；状态「停用」的社团不会在学生端展示。"
          type="info"
          show-icon
          :closable="false"
          class="mb12"
        />

        <div class="toolbar">
          <div class="search-area">
            <el-input
              v-model="keyword"
              placeholder="搜索社团名称"
              class="w200"
              clearable
              @keyup.enter="loadClubs"
              @clear="loadClubs"
            />
            <el-select v-model="clubStatus" class="type-select" @change="loadClubs">
              <el-option label="全部状态" value="" />
              <el-option label="正常" :value="1" />
              <el-option label="停用" :value="0" />
            </el-select>
            <el-button :loading="loadingClubs" @click="loadClubs">查询</el-button>
          </div>
          <span class="text-muted">共 {{ clubs.length }} 个社团</span>
        </div>

        <el-table :data="clubs" v-loading="loadingClubs" border stripe>
          <el-table-column prop="name" label="社团名称" min-width="150" show-overflow-tooltip />
          <el-table-column label="分类" width="110">
            <template #default="{ row }">{{ row.category || '-' }}</template>
          </el-table-column>
          <el-table-column label="社长" width="110">
            <template #default="{ row }">{{ row.presidentName || '未设置' }}</template>
          </el-table-column>
          <el-table-column label="指导教师" width="110">
            <template #default="{ row }">{{ row.teacherName || '-' }}</template>
          </el-table-column>
          <el-table-column label="成员数" width="90">
            <template #default="{ row }">{{ row.memberCount ?? 0 }}</template>
          </el-table-column>
          <el-table-column label="简介" min-width="200" show-overflow-tooltip>
            <template #default="{ row }">{{ row.description || '-' }}</template>
          </el-table-column>
          <el-table-column label="状态" width="90">
            <template #default="{ row }">
              <el-tag :type="row.status === 1 ? 'success' : 'info'">
                {{ row.status === 1 ? '正常' : '停用' }}
              </el-tag>
            </template>
          </el-table-column>
          <el-table-column label="创建时间" width="160">
            <template #default="{ row }">{{ formatTime(row.createTime) }}</template>
          </el-table-column>
        </el-table>
      </el-tab-pane>

      <!-- ==================== 创建申请审核 ==================== -->
      <el-tab-pane label="创建申请审核" name="creation">
        <el-alert
          title="学生提交社团创建申请（含指导教师）后在此审核；审核通过后自动成立社团，并将申请人设为社长。"
          type="info"
          show-icon
          :closable="false"
          class="mb12"
        />

        <div class="toolbar">
          <div class="search-area">
            <el-select v-model="status" class="type-select" @change="loadCreations">
              <el-option label="全部状态" value="" />
              <el-option label="待审核" value="pending" />
              <el-option label="已通过" value="approved" />
              <el-option label="已驳回" value="rejected" />
            </el-select>
            <el-button :loading="loading" @click="loadCreations">刷新</el-button>
          </div>
        </div>

        <el-table :data="creations" v-loading="loading" border stripe>
          <el-table-column prop="clubName" label="拟成立社团" min-width="150" show-overflow-tooltip />
          <el-table-column label="分类" width="110">
            <template #default="{ row }">{{ row.category || '-' }}</template>
          </el-table-column>
          <el-table-column label="指导教师" width="110">
            <template #default="{ row }">{{ row.teacherName || '-' }}</template>
          </el-table-column>
          <el-table-column label="申请人" width="110">
            <template #default="{ row }">{{ row.applicantName || '-' }}</template>
          </el-table-column>
          <el-table-column label="申请理由" min-width="180" show-overflow-tooltip>
            <template #default="{ row }">{{ row.reason || '-' }}</template>
          </el-table-column>
          <el-table-column label="申请时间" width="160">
            <template #default="{ row }">{{ formatTime(row.createTime) }}</template>
          </el-table-column>
          <el-table-column label="状态" width="96">
            <template #default="{ row }">
              <el-tag :type="statusTagType(row.status)">{{ statusText(row.status) }}</el-tag>
            </template>
          </el-table-column>
          <el-table-column label="操作" width="150" fixed="right">
            <template #default="{ row }">
              <template v-if="row.status === 'pending'">
                <el-button link type="success" :loading="reviewing === row.id" @click="doReview(row, true)">通过</el-button>
                <el-button link type="danger" :loading="reviewing === row.id" @click="doReview(row, false)">驳回</el-button>
              </template>
              <span v-else class="text-muted">{{ row.reviewerName ? '审核人：' + row.reviewerName : '—' }}</span>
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
import { listClubs, listClubCreations, reviewClubCreation } from '../api/club'
import { formatTime } from '../utils/format'

const activeTab = ref('clubs')

// ---------- 社团列表 ----------
const keyword = ref('')
const clubStatus = ref('')
const clubs = ref([])
const loadingClubs = ref(false)

// ---------- 创建申请审核 ----------
const status = ref('pending')
const creations = ref([])
const loading = ref(false)
const reviewing = ref(null)

function statusText(value) {
  return { pending: '待审核', approved: '已通过', rejected: '已驳回' }[value] || value
}

function statusTagType(value) {
  return { pending: 'warning', approved: 'success', rejected: 'danger' }[value] || 'info'
}

async function loadClubs() {
  loadingClubs.value = true
  try {
    clubs.value = await listClubs(keyword.value.trim(), clubStatus.value)
  } catch (e) {
    ElMessage.error(e.message)
  } finally {
    loadingClubs.value = false
  }
}

async function loadCreations() {
  loading.value = true
  try {
    creations.value = await listClubCreations(status.value || undefined)
  } catch (e) {
    ElMessage.error(e.message)
  } finally {
    loading.value = false
  }
}

async function doReview(row, approved) {
  const action = approved ? '通过' : '驳回'
  let remark = ''
  try {
    const { value } = await ElMessageBox.prompt(
      `确定${action}「${row.clubName}」的创建申请吗？${approved ? '通过后该社团正式成立，申请人成为社长。' : ''}`,
      `${action}社团创建申请`,
      {
        type: 'warning',
        inputPlaceholder: '审核备注（选填）',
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
    await reviewClubCreation(row.id, approved, remark)
    ElMessage.success(approved ? '已通过，社团已成立' : '已驳回')
    loadCreations()
    // 审核通过会新增社团，同步刷新社团列表
    if (approved) loadClubs()
  } catch (e) {
    ElMessage.error(e.message)
  } finally {
    reviewing.value = null
  }
}

onMounted(() => {
  loadClubs()
  loadCreations()
})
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
  align-items: center;
}

.type-select {
  width: 140px;
}

.w200 {
  width: 200px;
}

.mb12 {
  margin-bottom: 12px;
}

.text-muted {
  color: #909399;
  font-size: 12px;
}
</style>
