<template>
  <div class="login-page">
    <div class="login-card">
      <div class="login-header">
        <div class="logo">🎓</div>
        <h1>智慧校园 · 管理后台</h1>
        <p>仅限系统管理员登录</p>
      </div>
      <el-form :model="form" @keyup.enter="doLogin">
        <el-form-item>
          <el-input v-model="form.studentId" placeholder="管理员账号" size="large" clearable>
            <template #prefix><el-icon><User /></el-icon></template>
          </el-input>
        </el-form-item>
        <el-form-item>
          <el-input v-model="form.password" type="password" placeholder="密码" size="large" show-password>
            <template #prefix><el-icon><Lock /></el-icon></template>
          </el-input>
        </el-form-item>
        <el-button type="primary" size="large" class="login-btn" :loading="loading" @click="doLogin">
          登 录
        </el-button>
      </el-form>
    </div>
  </div>
</template>

<script setup>
import { reactive, ref } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import { ElMessage } from 'element-plus'
import { User, Lock } from '@element-plus/icons-vue'
import { login } from '../api/admin'
import { saveLogin } from '../stores/auth'

const router = useRouter()
const route = useRoute()

const form = reactive({ studentId: '', password: '' })
const loading = ref(false)

async function doLogin() {
  if (!form.studentId.trim()) {
    ElMessage.warning('请输入管理员账号')
    return
  }
  if (!form.password) {
    ElMessage.warning('请输入密码')
    return
  }
  loading.value = true
  try {
    const data = await login(form.studentId.trim(), form.password)
    if (data.userInfo?.role !== 'ADMIN') {
      ElMessage.error('该账号不是管理员，无法登录后台')
      return
    }
    saveLogin(data.token, data.userInfo)
    ElMessage.success('登录成功')
    router.push(route.query.redirect || '/dashboard')
  } catch (e) {
    ElMessage.error(e.message || '登录失败')
  } finally {
    loading.value = false
  }
}
</script>

<style scoped>
.login-page {
  height: 100%;
  display: flex;
  align-items: center;
  justify-content: center;
  background: linear-gradient(135deg, #1e3c72 0%, #2a5298 60%, #1a7f8e 100%);
}

.login-card {
  width: 400px;
  padding: 40px 36px 32px;
  background: #fff;
  border-radius: 16px;
  box-shadow: 0 16px 48px rgba(0, 0, 0, 0.25);
}

.login-header {
  text-align: center;
  margin-bottom: 28px;
}

.logo {
  font-size: 48px;
  margin-bottom: 8px;
}

.login-header h1 {
  font-size: 20px;
  color: #1f2d3d;
  margin-bottom: 6px;
}

.login-header p {
  font-size: 13px;
  color: #909399;
}

.login-btn {
  width: 100%;
  margin-top: 4px;
}
</style>
