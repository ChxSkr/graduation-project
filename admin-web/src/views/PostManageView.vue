<template>
  <div>
    <el-alert
      title="校园广场全部动态（学生 / 教师分表存储，主键会撞号故需切换身份查看）。匿名动态在此展示真实发布者，用于内容治理；前台其他用户只能看到「匿名用户」。本页只读，不做修改。"
      type="info"
      show-icon
      :closable="false"
      class="mb12"
    />

    <div class="toolbar">
      <div class="search-area">
        <el-select v-model="userType" class="type-select" @change="reload">
          <el-option label="学生动态" value="STUDENT" />
          <el-option label="教师动态" value="TEACHER" />
        </el-select>
        <el-input
          v-model="keyword"
          placeholder="搜索内容或话题"
          class="w200"
          clearable
          @keyup.enter="reload"
          @clear="reload"
        />
        <el-select v-model="anonymous" class="type-select" @change="reload">
          <el-option label="全部动态" value="" />
          <el-option label="仅匿名" :value="1" />
          <el-option label="仅实名" :value="0" />
        </el-select>
        <el-button :loading="loading" @click="reload">查询</el-button>
      </div>
      <span class="text-muted">共 {{ total }} 条</span>
    </div>

    <el-table :data="records" v-loading="loading" border stripe>
      <el-table-column prop="id" label="ID" width="70" />
      <el-table-column label="发布者" width="180">
        <template #default="{ row }">
          <div class="author-line">
            <span>{{ row.authorName || '未知' }}</span>
            <el-tag v-if="row.anonymous" type="warning" size="small" effect="light">匿名</el-tag>
          </div>
          <div class="text-muted">{{ row.authorAccount || '-' }}</div>
        </template>
      </el-table-column>
      <el-table-column label="内容" min-width="220" show-overflow-tooltip>
        <template #default="{ row }">{{ row.content || '-' }}</template>
      </el-table-column>
      <el-table-column label="话题" width="110">
        <template #default="{ row }">{{ row.topic || '-' }}</template>
      </el-table-column>
      <el-table-column label="配图" width="70" align="center">
        <template #default="{ row }">{{ (row.images || []).length }}</template>
      </el-table-column>
      <el-table-column prop="likeCount" label="点赞" width="70" align="center" />
      <el-table-column prop="commentCount" label="评论" width="70" align="center" />
      <el-table-column label="状态" width="90">
        <template #default="{ row }">
          <el-tag :type="row.status === 1 ? 'success' : 'info'" effect="light">
            {{ row.status === 1 ? '正常' : '已隐藏' }}
          </el-tag>
        </template>
      </el-table-column>
      <el-table-column label="发布时间" width="160">
        <template #default="{ row }">{{ formatTime(row.createTime) }}</template>
      </el-table-column>
      <el-table-column label="操作" width="96" fixed="right">
        <template #default="{ row }">
          <el-button link type="primary" @click="openDetail(row)">查看详情</el-button>
        </template>
      </el-table-column>
    </el-table>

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

    <!-- 动态详情抽屉 -->
    <el-drawer v-model="detailVisible" title="动态详情" size="540px">
      <div v-loading="detailLoading">
        <template v-if="detail">
          <el-descriptions :column="1" border size="small">
            <el-descriptions-item label="动态ID">{{ detail.id }}</el-descriptions-item>
            <el-descriptions-item label="发布者">
              <span class="strong">{{ detail.authorName || '未知' }}</span>
              <span class="text-muted">（{{ detail.authorAccount || '-' }}）</span>
              <el-tag v-if="detail.anonymous" type="warning" size="small" effect="light" class="ml6">
                匿名发布
              </el-tag>
            </el-descriptions-item>
            <el-descriptions-item label="身份">
              <el-tag :type="detail.userType === 'TEACHER' ? 'success' : 'primary'" effect="light">
                {{ detail.userType === 'TEACHER' ? '教师' : '学生' }}
              </el-tag>
            </el-descriptions-item>
            <el-descriptions-item label="话题">{{ detail.topic || '无' }}</el-descriptions-item>
            <el-descriptions-item label="状态">
              <el-tag :type="detail.status === 1 ? 'success' : 'info'" effect="light">
                {{ detail.status === 1 ? '正常' : '已隐藏' }}
              </el-tag>
            </el-descriptions-item>
            <el-descriptions-item label="点赞 / 评论">
              {{ detail.likeCount || 0 }} / {{ detail.commentCount || 0 }}
            </el-descriptions-item>
            <el-descriptions-item label="发布时间">{{ formatTime(detail.createTime) }}</el-descriptions-item>
          </el-descriptions>

          <div class="section-title">动态内容</div>
          <div class="content-box">{{ detail.content || '（无内容）' }}</div>

          <template v-if="(detail.images || []).length">
            <div class="section-title">配图（{{ detail.images.length }}）</div>
            <div class="image-grid">
              <el-image
                v-for="(img, i) in detail.images"
                :key="i"
                :src="imageUrl(img)"
                :preview-src-list="previewList"
                :initial-index="i"
                fit="cover"
                class="thumb"
                preview-teleported
              >
                <template #error>
                  <div class="thumb-error">加载失败</div>
                </template>
              </el-image>
            </div>
          </template>

          <div class="section-title">评论（{{ (detail.comments || []).length }}）</div>
          <el-empty v-if="!(detail.comments || []).length" description="暂无评论" :image-size="70" />
          <div v-else class="comment-list">
            <div v-for="c in detail.comments" :key="c.id" class="comment-item">
              <div class="comment-head">
                <span class="strong">{{ c.authorName || '未知' }}</span>
                <span class="text-muted">{{ c.authorAccount || '-' }}</span>
                <span class="text-muted comment-time">{{ formatTime(c.createTime) }}</span>
              </div>
              <div class="comment-content">{{ c.content }}</div>
            </div>
          </div>
        </template>
      </div>
      <template #footer>
        <el-button @click="detailVisible = false">关闭</el-button>
      </template>
    </el-drawer>
  </div>
</template>

<script setup>
import { computed, onMounted, ref } from 'vue'
import { ElMessage } from 'element-plus'
import { getPostDetail, pagePosts } from '../api/post'
import { formatTime } from '../utils/format'

// ---------- 列表 ----------
const userType = ref('STUDENT')
const keyword = ref('')
const anonymous = ref('')
const records = ref([])
const total = ref(0)
const current = ref(1)
const size = ref(10)
const loading = ref(false)

// ---------- 详情 ----------
const detailVisible = ref(false)
const detailLoading = ref(false)
const detail = ref(null)

/** 后端返回相对地址（/uploads/post/xxx）；context-path 为 /api，故补 /api 前缀即可访问 */
function imageUrl(path) {
  if (!path) return ''
  if (/^https?:\/\//.test(path)) return path
  return '/api' + path
}

const previewList = computed(() => (detail.value?.images || []).map(imageUrl))

async function load() {
  loading.value = true
  try {
    const page = await pagePosts(current.value, size.value, {
      userType: userType.value,
      keyword: keyword.value.trim(),
      anonymous: anonymous.value
    })
    records.value = page.records || []
    total.value = Number(page.total || 0)
  } catch (e) {
    ElMessage.error(e.message)
  } finally {
    loading.value = false
  }
}

/** 条件变化后回到第一页再查，避免停留在越界页码 */
function reload() {
  current.value = 1
  load()
}

async function openDetail(row) {
  detailVisible.value = true
  detailLoading.value = true
  detail.value = null
  try {
    // 身份必须原样带上：两套表主键会撞号，同一个 id 在学生表与教师表可能是两条不同动态
    detail.value = await getPostDetail(row.id, userType.value)
  } catch (e) {
    ElMessage.error(e.message)
    detailVisible.value = false
  } finally {
    detailLoading.value = false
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
  align-items: center;
}

.type-select {
  width: 130px;
}

.w200 {
  width: 200px;
}

.mb12 {
  margin-bottom: 12px;
}

.ml6 {
  margin-left: 6px;
}

.text-muted {
  color: #909399;
  font-size: 12px;
}

.strong {
  font-weight: 600;
  color: #1f2d3d;
}

.author-line {
  display: flex;
  align-items: center;
  gap: 6px;
}

.pager {
  display: flex;
  justify-content: flex-end;
  margin-top: 14px;
}

.section-title {
  margin: 16px 0 8px;
  font-size: 14px;
  font-weight: 600;
  color: #1f2d3d;
}

.content-box {
  padding: 12px;
  background: #f5f7fa;
  border-radius: 8px;
  font-size: 14px;
  line-height: 1.7;
  color: #303133;
  white-space: pre-wrap;
  word-break: break-word;
}

.image-grid {
  display: flex;
  flex-wrap: wrap;
  gap: 8px;
}

.thumb {
  width: 96px;
  height: 96px;
  border-radius: 8px;
  background: #f5f7fa;
  cursor: pointer;
}

.thumb-error {
  display: flex;
  align-items: center;
  justify-content: center;
  height: 100%;
  font-size: 12px;
  color: #909399;
}

.comment-list {
  border: 1px solid #ebeef5;
  border-radius: 8px;
  overflow: hidden;
}

.comment-item {
  padding: 10px 12px;
}

.comment-item + .comment-item {
  border-top: 1px solid #ebeef5;
}

.comment-head {
  display: flex;
  align-items: center;
  gap: 8px;
  margin-bottom: 4px;
}

.comment-time {
  margin-left: auto;
}

.comment-content {
  font-size: 13px;
  line-height: 1.6;
  color: #303133;
  word-break: break-word;
}
</style>
