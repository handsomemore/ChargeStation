<template>
  <div id="app">
    <el-container>
      <el-aside width="240px" class="aside">
        <div class="aside-header">
          <div class="logo-container">
            <div class="logo-icon">
              <el-icon :size="28"><Lightning /></el-icon>
            </div>
            <div class="logo-text">
              <span class="logo-title">桩云管家</span>
              <span class="logo-subtitle">智能充电运维平台</span>
            </div>
          </div>
        </div>
        
        <div class="aside-user">
          <div class="user-avatar">
            <el-icon :size="24"><User /></el-icon>
          </div>
          <div class="user-info">
            <div class="user-name">管理员</div>
            <div class="user-role">
              <el-tag size="small" type="success">在线</el-tag>
            </div>
          </div>
        </div>

        <div class="aside-stats">
          <div class="stat-item">
            <el-icon><Clock /></el-icon>
            <span>{{ currentTime }}</span>
          </div>
        </div>

        <el-menu :default-active="$route.path" router class="aside-menu">
          <el-menu-item index="/tasks">
            <div class="menu-item-content">
              <div class="menu-icon">
                <el-icon :size="20"><List /></el-icon>
              </div>
              <div class="menu-text">
                <span class="menu-title">维修任务清单</span>
                <span class="menu-desc">任务管理与派发</span>
              </div>
            </div>
          </el-menu-item>
          
          <el-menu-item index="/dispatch">
            <div class="menu-item-content">
              <div class="menu-icon dispatch">
                <el-icon :size="20"><Position /></el-icon>
              </div>
              <div class="menu-text">
                <span class="menu-title">智能派单</span>
                <span class="menu-desc">AI智能推荐</span>
              </div>
            </div>
          </el-menu-item>
          
          <el-menu-item index="/dashboard">
            <div class="menu-item-content">
              <div class="menu-icon dashboard">
                <el-icon :size="20"><DataAnalysis /></el-icon>
              </div>
              <div class="menu-text">
                <span class="menu-title">可视化大屏</span>
                <span class="menu-desc">运营数据监控</span>
              </div>
            </div>
          </el-menu-item>
        </el-menu>

        <div class="aside-footer">
          <div class="footer-item">
            <el-icon><Setting /></el-icon>
            <span>系统设置</span>
          </div>
          <div class="footer-item">
            <el-icon><QuestionFilled /></el-icon>
            <span>帮助中心</span>
          </div>
          <div class="footer-version">
            <span>版本 v1.0.0</span>
          </div>
        </div>
      </el-aside>
      <el-main class="main-content">
        <router-view />
      </el-main>
    </el-container>
  </div>
</template>

<script setup>
import { ref, onMounted, onUnmounted } from 'vue'
import { 
  List, Position, DataAnalysis, Lightning, User, Clock, 
  Setting, QuestionFilled
} from '@element-plus/icons-vue'

const currentTime = ref('')
let timeTimer = null

const updateTime = () => {
  const now = new Date()
  currentTime.value = now.toLocaleString('zh-CN', {
    hour: '2-digit',
    minute: '2-digit',
    second: '2-digit'
  })
}

onMounted(() => {
  updateTime()
  timeTimer = setInterval(updateTime, 1000)
})

onUnmounted(() => {
  if (timeTimer) {
    clearInterval(timeTimer)
  }
})
</script>

<style>
* {
  margin: 0;
  padding: 0;
  box-sizing: border-box;
}

#app {
  font-family: 'Microsoft YaHei', 'Noto Sans SC', sans-serif;
  height: 100vh;
  overflow: hidden;
}

.aside {
  background: linear-gradient(180deg, #1a1a2e 0%, #16213e 50%, #0f0f23 100%);
  display: flex;
  flex-direction: column;
  position: relative;
  overflow: hidden;
}

.aside::before {
  content: '';
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: 
    radial-gradient(circle at 20% 20%, rgba(102, 126, 234, 0.1) 0%, transparent 50%),
    radial-gradient(circle at 80% 80%, rgba(118, 75, 162, 0.1) 0%, transparent 50%);
  pointer-events: none;
}

.aside-header {
  padding: 20px 16px;
  border-bottom: 1px solid rgba(255, 255, 255, 0.06);
  position: relative;
  z-index: 1;
}

.logo-container {
  display: flex;
  align-items: center;
  gap: 12px;
}

.logo-icon {
  width: 44px;
  height: 44px;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  border-radius: 12px;
  display: flex;
  align-items: center;
  justify-content: center;
  color: #fff;
  box-shadow: 0 4px 16px rgba(102, 126, 234, 0.4);
}

.logo-text {
  display: flex;
  flex-direction: column;
}

.logo-title {
  font-size: 18px;
  font-weight: 700;
  color: #fff;
  letter-spacing: 1px;
}

.logo-subtitle {
  font-size: 10px;
  color: rgba(255, 255, 255, 0.4);
  margin-top: 2px;
}

.aside-user {
  display: flex;
  align-items: center;
  gap: 12px;
  padding: 16px;
  margin: 12px;
  background: rgba(255, 255, 255, 0.03);
  border: 1px solid rgba(255, 255, 255, 0.06);
  border-radius: 12px;
  position: relative;
  z-index: 1;
}

.user-avatar {
  width: 40px;
  height: 40px;
  background: linear-gradient(135deg, #3b82f6 0%, #60a5fa 100%);
  border-radius: 10px;
  display: flex;
  align-items: center;
  justify-content: center;
  color: #fff;
}

.user-info {
  flex: 1;
}

.user-name {
  font-size: 14px;
  font-weight: 600;
  color: #fff;
}

.user-role {
  margin-top: 4px;
}

.aside-stats {
  padding: 0 16px 12px;
  position: relative;
  z-index: 1;
}

.stat-item {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 8px;
  padding: 8px 12px;
  background: rgba(102, 126, 234, 0.1);
  border: 1px solid rgba(102, 126, 234, 0.2);
  border-radius: 8px;
  color: rgba(255, 255, 255, 0.7);
  font-size: 12px;
  font-family: 'Monaco', 'Consolas', monospace;
}

.aside-menu {
  flex: 1;
  background: transparent;
  border-right: none;
  padding: 8px;
  position: relative;
  z-index: 1;
}

.aside-menu .el-menu-item {
  height: auto;
  padding: 0;
  margin-bottom: 6px;
  border-radius: 12px;
  background: transparent;
  border: 1px solid transparent;
  transition: all 0.3s ease;
}

.aside-menu .el-menu-item:hover {
  background: rgba(255, 255, 255, 0.05);
  border-color: rgba(255, 255, 255, 0.08);
}

.aside-menu .el-menu-item.is-active {
  background: linear-gradient(135deg, rgba(102, 126, 234, 0.2) 0%, rgba(118, 75, 162, 0.2) 100%);
  border-color: rgba(102, 126, 234, 0.4);
}

.aside-menu .el-menu-item.is-active .menu-icon {
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  color: #fff;
  box-shadow: 0 4px 12px rgba(102, 126, 234, 0.4);
}

.aside-menu .el-menu-item.is-active .menu-title {
  color: #fff;
}

.aside-menu .el-menu-item.is-active .menu-desc {
  color: rgba(255, 255, 255, 0.5);
}

.menu-item-content {
  display: flex;
  align-items: center;
  gap: 14px;
  padding: 14px 16px;
}

.menu-icon {
  width: 40px;
  height: 40px;
  background: rgba(255, 255, 255, 0.08);
  border-radius: 10px;
  display: flex;
  align-items: center;
  justify-content: center;
  color: rgba(255, 255, 255, 0.6);
  transition: all 0.3s ease;
}

.menu-icon.dispatch {
  background: rgba(245, 158, 11, 0.15);
  color: #f59e0b;
}

.menu-icon.dashboard {
  background: rgba(16, 185, 129, 0.15);
  color: #10b981;
}

.menu-text {
  flex: 1;
  display: flex;
  flex-direction: column;
}

.menu-title {
  font-size: 14px;
  font-weight: 500;
  color: rgba(255, 255, 255, 0.85);
  transition: color 0.3s ease;
}

.menu-desc {
  font-size: 11px;
  color: rgba(255, 255, 255, 0.4);
  margin-top: 2px;
  transition: color 0.3s ease;
}

.aside-footer {
  padding: 16px;
  border-top: 1px solid rgba(255, 255, 255, 0.06);
  position: relative;
  z-index: 1;
}

.footer-item {
  display: flex;
  align-items: center;
  gap: 10px;
  padding: 10px 12px;
  color: rgba(255, 255, 255, 0.5);
  font-size: 13px;
  cursor: pointer;
  border-radius: 8px;
  transition: all 0.2s ease;
}

.footer-item:hover {
  background: rgba(255, 255, 255, 0.05);
  color: rgba(255, 255, 255, 0.8);
}

.footer-version {
  text-align: center;
  margin-top: 12px;
  font-size: 11px;
  color: rgba(255, 255, 255, 0.25);
}

.main-content {
  padding: 0;
  background: #0f0f23;
  overflow-y: auto;
}
</style>
