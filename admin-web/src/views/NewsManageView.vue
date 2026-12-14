<template>
  <div>
    <!-- 工具栏 -->
    <div class="toolbar">
      <div class="search-area">
        <el-select v-model="categoryCode" class="type-select" @change="search">
          <el-option label="全部分类" value="" />
          <el-option
            v-for="cat in categories"
            :key="cat.code"
            :label="cat.name"
            :value="cat.code"
          />
        </el-select>
        <el-select v-model="status" class="type-select" @change="search">
          <el-option label="全部状态" value="" />
          <el-option label="已上架" :value="1" />
          <el-option label="已下架" :value="0" />
        </el-select>
        <el-input
          v-model="keyword"
          placeholder="按标题 / 摘要搜索"
          clearable
          class="search-input"
          @keyup.enter="search"
          @clear="search"
        >
          <template #prefix><el-icon><Search /></el-icon></template>
        </el-input>
        <el-button type="primary" @click="search">搜索</el-button>
      </div>
      <el-button type="success" @click="openCreate">
        <el-icon class="mr4"><Plus /></el-icon>新增公告
      </el-button>
    </div>

    <!-- 公告表格 -->
    <el-table :data="records" v-loading="loading" border stripe class="news-table">
      <el-table-column prop="id" label="ID" width="64" />
      <el-table-column prop="title" label="标题" min-width="240" show-overflow-tooltip />
      <el-table-column label="分类" width="100">
        <template #default="{ row }">
          <el-tag effect="light" type="info">{{ categoryName(row.categoryCode) }}</el-tag>
        </template>
      </el-table-column>
      <el-table-column prop="author" label="作者" width="110" show-overflow-tooltip>
        <template #default="{ row }">{{ row.author || '-' }}</template>
      </el-table-column>
      <el-table-column label="阅读量" width="90" align="right">
        <template #default="{ row }">{{ row.views ?? 0 }}</template>
      </el-table-column>
      <el-table-column label="状态" width="90">
        <template #default="{ row }">
          <el-tag :type="row.status === 1 ? 'success' : 'info'">
            {{ row.status === 1 ? '已上架' : '已下架' }}
          </el-tag>
        </template>
      </el-table-column>
      <el-table-column label="发布时间" width="160">
        <template #default="{ row }">{{ formatTime(row.publishTime) }}</template>
      </el-table-column>
      <el-table-column label="操作" width="230" fixed="right">
        <template #default="{ row }">
          <el-button link type="primary" @click="openPreview(row)">预览</el-button>
          <el-button link type="primary" @click="openEdit(row)">编辑</el-button>
          <el-button
            link
            :type="row.status === 1 ? 'warning' : 'success'"
            @click="toggleStatus(row)"
          >
            {{ row.status === 1 ? '下架' : '上架' }}
          </el-button>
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

    <!-- 新增 / 编辑弹窗 -->
    <el-dialog
      v-model="editorVisible"
      :title="editorMode === 'create' ? '新增公告' : '编辑公告'"
      width="760px"
      top="5vh"
    >
      <el-form ref="formRef" :model="form" :rules="rules" label-width="90px">
        <el-form-item label="标题" prop="title">
          <el-input v-model="form.title" maxlength="100" show-word-limit placeholder="请输入公告标题" />
        </el-form-item>
        <el-row :gutter="12">
          <el-col :span="12">
            <el-form-item label="分类" prop="categoryCode">
              <el-select v-model="form.categoryCode" class="full" placeholder="请选择分类">
                <el-option
                  v-for="cat in categories"
                  :key="cat.code"
                  :label="cat.name"
                  :value="cat.code"
                />
              </el-select>
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="作者" prop="author">
              <el-input v-model="form.author" maxlength="32" placeholder="留空则记为当前管理员" />
            </el-form-item>
          </el-col>
        </el-row>
        <el-row :gutter="12">
          <el-col :span="12">
            <el-form-item label="发布时间" prop="publishTime">
              <el-date-picker
                v-model="form.publishTime"
                type="datetime"
                class="full"
                placeholder="留空则取当前时间"
                value-format="YYYY-MM-DD HH:mm:ss"
              />
            </el-form-item>
          </el-col>
          <el-col :span="12">
            <el-form-item label="状态" prop="status">
              <el-radio-group v-model="form.status">
                <el-radio :value="1">上架</el-radio>
                <el-radio :value="0">下架</el-radio>
              </el-radio-group>
            </el-form-item>
          </el-col>
        </el-row>
        <el-form-item label="摘要" prop="summary">
          <el-input v-model="form.summary" maxlength="255" show-word-limit placeholder="列表页展示的简短摘要（可选）" />
        </el-form-item>
        <el-form-item label="封面图" prop="coverImage">
          <el-input v-model="form.coverImage" placeholder="图片 URL（可选）" />
        </el-form-item>
        <el-form-item label="正文" prop="content">
          <el-input
            v-model="form.content"
            type="textarea"
            :rows="10"
            placeholder="请输入公告正文"
          />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="editorVisible = false">取消</el-button>
        <el-button type="primary" :loading="saving" @click="doSave">保存</el-button>
      </template>
    </el-dialog>

    <!-- 预览弹窗 -->
    <el-dialog v-model="previewVisible" :title="preview?.title || '公告预览'" width="720px" top="6vh">
      <div v-if="preview" class="preview">
        <div class="preview-meta">
          <el-tag effect="light" type="info">{{ categoryName(preview.categoryCode) }}</el-tag>
          <span>{{ preview.author || '-' }}</span>
          <span>{{ formatTime(preview.publishTime) }}</span>
          <span>阅读 {{ preview.views ?? 0 }}</span>
        </div>
        <p v-if="preview.summary" class="preview-summary">{{ preview.summary }}</p>
        <div class="preview-content">{{ preview.content }}</div>
      </div>
      <template #footer>
        <el-button @click="previewVisible = false">关闭</el-button>
        <el-button type="primary" @click="openEdit(preview)">编辑</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup>
import { onMounted, ref } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { Plus, Search } from '@element-plus/icons-vue'
import {
  createNews,
  getNewsCategories,
  getNewsDetail,
  pageNews,
  removeNews,
  updateNews,
  updateNewsStatus
} from '../api/admin'
import { formatTime } from '../utils/format'

const loading = ref(false)
const records = ref([])
const total = ref(0)
const current = ref(1)
const size = ref(10)
const keyword = ref('')
const categoryCode = ref('')
const status = ref('')
const categories = ref([])

// 新增 / 编辑
const editorVisible = ref(false)
const editorMode = ref('create')
const editingId = ref(null)
const formRef = ref(null)
const saving = ref(false)
const form = ref(emptyForm())
const rules = {
  title: [{ required: true, message: '标题不能为空', trigger: 'blur' }],
  categoryCode: [{ required: true, message: '请选择公告分类', trigger: 'change' }],
  content: [{ required: true, message: '正文不能为空', trigger: 'blur' }]
}

// 预览
const previewVisible = ref(false)
const preview = ref(null)

function emptyForm() {
  return {
    title: '',
    summary: '',
    content: '',
    categoryCode: '',
    coverImage: '',
    author: '',
    status: 1,
    publishTime: ''
  }
}

/** 分类编码 → 名称（分类接口只返回启用中的分类，缺失时回退显示编码） */
function categoryName(code) {
  return categories.value.find((c) => c.code === code)?.name || code || '-'
}

async function loadCategories() {
  try {
    categories.value = await getNewsCategories()
  } catch (e) {
    ElMessage.error(e.message)
  }
}

async function load() {
  loading.value = true
  try {
    const page = await pageNews(
      current.value,
      size.value,
      categoryCode.value || undefined,
      keyword.value.trim() || undefined,
      status.value
    )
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

// ---------- 新增 / 编辑 ----------
function openCreate() {
  editorMode.value = 'create'
  editingId.value = null
  form.value = emptyForm()
  editorVisible.value = true
}

async function openEdit(row) {
  if (!row) return
  try {
    const data = await getNewsDetail(row.id)
    editorMode.value = 'edit'
    editingId.value = data.id
    form.value = {
      title: data.title || '',
      summary: data.summary || '',
      content: data.content || '',
      categoryCode: data.categoryCode || '',
      coverImage: data.coverImage || '',
      author: data.author || '',
      status: data.status ?? 1,
      publishTime: data.publishTime || ''
    }
    previewVisible.value = false
    editorVisible.value = true
  } catch (e) {
    ElMessage.error(e.message)
  }
}

async function doSave() {
  try {
    await formRef.value.validate()
  } catch {
    return // 校验未通过
  }
  saving.value = true
  try {
    const payload = { ...form.value }
    // 空字符串在日期时间字段上会被后端判为非法，统一转为 undefined
    if (!payload.publishTime) payload.publishTime = undefined
    if (editorMode.value === 'create') {
      await createNews(payload)
      ElMessage.success('公告已发布')
    } else {
      await updateNews(editingId.value, payload)
      ElMessage.success('公告已更新')
    }
    editorVisible.value = false
    load()
  } catch (e) {
    ElMessage.error(e.message || '保存失败')
  } finally {
    saving.value = false
  }
}

// ---------- 预览 ----------
async function openPreview(row) {
  try {
    preview.value = await getNewsDetail(row.id)
    previewVisible.value = true
  } catch (e) {
    ElMessage.error(e.message)
  }
}

// ---------- 上下架 ----------
async function toggleStatus(row) {
  const next = row.status === 1 ? 0 : 1
  const action = next === 1 ? '上架' : '下架'
  try {
    await ElMessageBox.confirm(`确定${action}公告「${row.title}」吗？`, '提示', { type: 'warning' })
  } catch {
    return
  }
  try {
    await updateNewsStatus(row.id, next)
    ElMessage.success(`已${action}`)
    load()
  } catch (e) {
    ElMessage.error(e.message || `${action}失败`)
  }
}

// ---------- 删除 ----------
async function doDelete(row) {
  try {
    await ElMessageBox.confirm(`确定删除公告「${row.title}」吗？删除后前台将不可见。`, '删除确认', {
      type: 'warning',
      confirmButtonText: '确认删除'
    })
  } catch {
    return
  }
  try {
    await removeNews(row.id)
    ElMessage.success('公告已删除')
    load()
  } catch (e) {
    ElMessage.error(e.message || '删除失败')
  }
}

onMounted(async () => {
  await loadCategories()
  load()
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
}

.search-input {
  width: 250px;
}

.type-select {
  width: 130px;
}

.news-table {
  background: #fff;
}

.pager {
  display: flex;
  justify-content: flex-end;
  margin-top: 14px;
}

.full {
  width: 100%;
}

.mr4 {
  margin-right: 4px;
}

.preview-meta {
  display: flex;
  align-items: center;
  gap: 12px;
  font-size: 13px;
  color: #909399;
  margin-bottom: 12px;
}

.preview-summary {
  padding: 10px 12px;
  background: #f5f7fa;
  border-radius: 6px;
  color: #606266;
  font-size: 14px;
  margin: 0 0 12px;
}

.preview-content {
  white-space: pre-wrap;
  line-height: 1.75;
  color: #303133;
  font-size: 14px;
}
</style>
