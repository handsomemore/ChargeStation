<template>
  <div class="dispatch-container">
    <div class="dispatch-header">
      <div class="header-content">
        <div class="header-icon">
          <el-icon :size="32"><Promotion /></el-icon>
        </div>
        <div class="header-text">
          <h1>智能派单</h1>
          <p>AI智能推荐最优维修人员</p>
        </div>
      </div>
    </div>

    <el-card class="task-select-card" shadow="never">
      <div class="task-select-wrapper">
        <div class="select-label">
          <el-icon><List /></el-icon>
          选择任务
        </div>
        <div class="task-select-content">
          <el-select 
            v-model="taskId" 
            placeholder="请选择待派单任务" 
            filterable 
            class="task-select"
            @change="onTaskChange"
          >
            <el-option
              v-for="t in pendingTasks"
              :key="t.id"
              :label="`${t.taskNo} - ${t.stationName}`"
              :value="t.id"
            >
              <div class="task-option">
                <span class="task-no">{{ t.taskNo }}</span>
                <span class="task-station">{{ t.stationName }}</span>
                <el-tag size="small" :type="getFaultLevelType(t.faultLevel)">{{ t.faultLevel }}级</el-tag>
              </div>
            </el-option>
          </el-select>
          <el-button 
            type="primary" 
            class="recommend-btn"
            :disabled="!taskId" 
            @click="loadRecommend"
          >
            <el-icon><MagicStick /></el-icon>
            获取推荐
          </el-button>
        </div>
      </div>
    </el-card>

    <el-card class="recommend-card" shadow="never" v-if="showRecommend">
      <div class="recommend-header">
        <div class="recommend-title">
          <el-icon><Trophy /></el-icon>
          推荐员工列表
        </div>
        <div class="recommend-tip">根据距离、技能匹配度、任务紧迫度智能推荐</div>
      </div>
      
      <div class="recommend-list">
        <div 
          v-for="(item, index) in recommendList" 
          :key="item.employeeId"
          class="recommend-item"
          :class="{ 'top-ranked': index < 3 }"
        >
          <div class="rank-badge" v-if="index < 3">
            <span v-if="index === 0" class="medal gold">🥇</span>
            <span v-else-if="index === 1" class="medal silver">🥈</span>
            <span v-else class="medal bronze">🥉</span>
          </div>
          <div class="rank-number" v-else>{{ index + 1 }}</div>
          
          <div class="employee-info">
            <el-avatar :size="48" :style="getAvatarStyle(item.employeeName)">
              {{ item.employeeName?.charAt(0) }}
            </el-avatar>
            <div class="employee-detail">
              <div class="employee-name">{{ item.employeeName }}</div>
              <div class="employee-skills">
                <el-tag 
                  v-for="skill in (item.skills || '').split(',').slice(0, 3)" 
                  :key="skill"
                  size="small"
                  type="info"
                >
                  {{ skill.trim() }}
                </el-tag>
              </div>
            </div>
          </div>
          
          <div class="score-section">
            <div class="total-score" :class="getScoreClass(item.score)">
              <span class="score-label">综合得分</span>
              <span class="score-value">{{ item.score?.toFixed(1) }}</span>
            </div>
            <div class="score-details">
              <div class="score-item">
                <span class="score-item-label">技能匹配</span>
                <div class="score-bar-wrapper">
                  <div class="score-bar" :style="{ width: `${item.skillMatchScore}%` }"></div>
                </div>
                <span class="score-item-value">{{ item.skillMatchScore?.toFixed(0) }}</span>
              </div>
              <div class="score-item">
                <span class="score-item-label">距离得分</span>
                <div class="score-bar-wrapper">
                  <div class="score-bar" :style="{ width: `${item.distanceScore}%` }"></div>
                </div>
                <span class="score-item-value">{{ item.distanceScore?.toFixed(0) }}</span>
              </div>
              <div class="score-item">
                <span class="score-item-label">时间衰减</span>
                <div class="score-bar-wrapper">
                  <div class="score-bar" :style="{ width: `${item.timeDecayScore}%` }"></div>
                </div>
                <span class="score-item-value">{{ item.timeDecayScore?.toFixed(0) }}</span>
              </div>
              <div class="score-item">
                <span class="score-item-label">故障等级</span>
                <div class="score-bar-wrapper">
                  <div class="score-bar" :style="{ width: `${item.faultLevelScore}%` }"></div>
                </div>
                <span class="score-item-value">{{ item.faultLevelScore?.toFixed(0) }}</span>
              </div>
            </div>
          </div>
          
          <div class="distance-info">
            <el-icon><Location /></el-icon>
            <span class="distance-value">{{ item.distanceKm?.toFixed(1) }}</span>
            <span class="distance-unit">km</span>
          </div>
          
          <div class="action-section">
            <el-button type="primary" class="assign-btn" @click="assign(item.employeeId)">
              <el-icon><Check /></el-icon>
              确认派单
            </el-button>
          </div>
        </div>
      </div>
    </el-card>

    <el-card class="employee-card" shadow="never" v-else>
      <div class="employee-header">
        <div class="employee-title">
          <el-icon><User /></el-icon>
          全部员工列表
        </div>
        <div class="employee-tip">选择任务后点击"获取推荐"查看智能推荐</div>
      </div>
      
      <div class="employee-list">
        <div 
          v-for="(item, index) in allEmployees" 
          :key="item.id"
          class="employee-item"
        >
          <div class="employee-info">
            <el-avatar :size="48" :style="getAvatarStyle(item.name)">
              {{ item.name?.charAt(0) }}
            </el-avatar>
            <div class="employee-detail">
              <div class="employee-name">{{ item.name }}</div>
              <div class="employee-skills">
                <el-tag 
                  v-for="skill in (item.skills || '').split(',').slice(0, 3)" 
                  :key="skill"
                  size="small"
                  :type="getSkillTagType(skill)"
                >
                  {{ skill.trim() }}
                </el-tag>
              </div>
            </div>
          </div>
          
          <div class="employee-location">
            <el-icon><Location /></el-icon>
            <span>{{ item.longitude?.toFixed(3) }}, {{ item.latitude?.toFixed(3) }}</span>
          </div>
          
          <div class="employee-status">
            <el-tag :type="item.status === 'IDLE' ? 'success' : 'warning'" effect="dark">
              {{ item.status === 'IDLE' ? '空闲' : '忙碌' }}
            </el-tag>
          </div>
        </div>
      </div>
    </el-card>

    <div v-loading="loading" class="loading-wrapper"></div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { ElMessage } from 'element-plus'
import { getTaskList } from '@/api/task'
import { getRecommend, assignTask, getAllEmployees } from '@/api/dispatch'
import { Promotion, List, MagicStick, Trophy, Location, Check, Refresh, User } from '@element-plus/icons-vue'

const taskId = ref(null)
const pendingTasks = ref([])
const recommendList = ref([])
const allEmployees = ref([])
const loading = ref(false)
const hasSearched = ref(false)

const showRecommend = computed(() => {
  return hasSearched.value && recommendList.value.length > 0
})

const getFaultLevelType = (level) => {
  const types = ['', 'success', 'primary', 'warning', 'danger', 'danger']
  return types[level] || 'info'
}

const getAvatarStyle = (name) => {
  const colors = ['#409EFF', '#67C23A', '#E6A23C', '#F56C6C', '#909399']
  const index = name ? name.charCodeAt(0) % colors.length : 0
  return { backgroundColor: colors[index] }
}

const getScoreClass = (score) => {
  if (score >= 80) return 'excellent'
  if (score >= 60) return 'good'
  return 'normal'
}

const getSkillTagType = (skill) => {
  if (!skill) return 'info'
  if (skill.includes('充电')) return 'warning'
  if (skill.includes('网络')) return 'primary'
  if (skill.includes('显示')) return 'success'
  return 'info'
}

const loadPendingTasks = async () => {
  const res = await getTaskList({ page: 1, size: 100, status: 'PENDING' })
  pendingTasks.value = res.list || []
}

const loadAllEmployees = async () => {
  allEmployees.value = await getAllEmployees()
}

const onTaskChange = () => {
  recommendList.value = []
  hasSearched.value = false
}

const loadRecommend = async () => {
  if (!taskId.value) return
  loading.value = true
  hasSearched.value = true
  try {
    recommendList.value = await getRecommend(taskId.value)
    if (recommendList.value.length === 0) {
      ElMessage.warning('暂无空闲员工')
    }
  } finally {
    loading.value = false
  }
}

const assign = async (employeeId) => {
  try {
    await assignTask(taskId.value, employeeId)
    ElMessage.success('派单成功')
    loadPendingTasks()
    recommendList.value = []
    hasSearched.value = false
  } catch (e) {
    ElMessage.error(e.message || '派单失败')
  }
}

onMounted(() => {
  loadPendingTasks()
  loadAllEmployees()
})
</script>

<style scoped>
@import url('https://fonts.googleapis.com/css2?family=Noto+Sans+SC:wght@300;400;500;700&display=swap');

.dispatch-container {
  padding: 24px;
  min-height: 100vh;
  font-family: 'Noto Sans SC', -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
  overflow-y: auto;
  height: calc(100vh);
}

.dispatch-header {
  margin-bottom: 24px;
  padding: 28px 32px;
  background: linear-gradient(135deg, #ff9a56 0%, #ff6b6b 100%);
  border-radius: 16px;
  box-shadow: 0 8px 32px rgba(255, 107, 107, 0.35);
  position: relative;
  overflow: hidden;
}

.dispatch-header::before {
  content: '';
  position: absolute;
  top: -30%;
  right: -10%;
  width: 300px;
  height: 300px;
  background: radial-gradient(circle, rgba(255,255,255,0.2) 0%, transparent 70%);
  animation: float 6s ease-in-out infinite;
}

@keyframes float {
  0%, 100% { transform: translateY(0) rotate(0deg); }
  50% { transform: translateY(-20px) rotate(5deg); }
}

.header-content {
  display: flex;
  align-items: center;
  gap: 20px;
  z-index: 1;
  position: relative;
}

.header-icon {
  width: 64px;
  height: 64px;
  background: rgba(255,255,255,0.2);
  border-radius: 16px;
  display: flex;
  align-items: center;
  justify-content: center;
  color: #fff;
  backdrop-filter: blur(10px);
  border: 1px solid rgba(255,255,255,0.3);
}

.header-text h1 {
  margin: 0;
  font-size: 26px;
  font-weight: 600;
  color: #fff;
  letter-spacing: 1px;
}

.header-text p {
  margin: 6px 0 0;
  font-size: 14px;
  color: rgba(255,255,255,0.85);
}

.task-select-card {
  border-radius: 16px;
  margin-bottom: 24px;
  border: none;
  box-shadow: 0 2px 16px rgba(0,0,0,0.06);
}

.task-select-card :deep(.el-card__body) {
  padding: 24px;
}

.task-select-wrapper {
  display: flex;
  align-items: center;
  gap: 20px;
}

.select-label {
  display: flex;
  align-items: center;
  gap: 8px;
  font-size: 15px;
  font-weight: 500;
  color: #303133;
}

.task-select-content {
  display: flex;
  gap: 16px;
  flex: 1;
}

.task-select {
  flex: 1;
  max-width: 500px;
}

.task-select :deep(.el-input__wrapper) {
  border-radius: 12px;
  box-shadow: 0 0 0 1px #dcdfe6 inset;
}

.task-select :deep(.el-input__wrapper:hover) {
  box-shadow: 0 0 0 1px #c0c4cc inset;
}

.task-select :deep(.el-input__wrapper.is-focus) {
  box-shadow: 0 0 0 1px #ff9a56 inset;
}

.task-option {
  display: flex;
  align-items: center;
  gap: 12px;
}

.task-no {
  font-family: 'Monaco', 'Consolas', monospace;
  color: #409EFF;
  font-weight: 500;
}

.task-station {
  flex: 1;
  color: #606266;
}

.recommend-btn {
  height: 42px;
  padding: 0 28px;
  font-size: 15px;
  font-weight: 500;
  border-radius: 12px;
  background: linear-gradient(135deg, #ff9a56 0%, #ff6b6b 100%);
  border: none;
  box-shadow: 0 4px 16px rgba(255, 107, 107, 0.3);
  transition: all 0.3s ease;
}

.recommend-btn:hover:not(:disabled) {
  transform: translateY(-2px);
  box-shadow: 0 6px 24px rgba(255, 107, 107, 0.4);
}

.recommend-btn:disabled {
  background: #c0c4cc;
  box-shadow: none;
}

.recommend-card {
  border-radius: 16px;
  border: none;
  box-shadow: 0 2px 16px rgba(0,0,0,0.06);
}

.recommend-card :deep(.el-card__body) {
  padding: 0;
}

.recommend-header {
  padding: 20px 24px;
  background: linear-gradient(135deg, #fff5f5 0%, #fff9f9 100%);
  border-bottom: 1px solid #f0f0f0;
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.recommend-title {
  display: flex;
  align-items: center;
  gap: 10px;
  font-size: 16px;
  font-weight: 600;
  color: #ff6b6b;
}

.recommend-tip {
  font-size: 13px;
  color: #909399;
}

.recommend-list {
  padding: 16px;
}

.recommend-item {
  display: flex;
  align-items: center;
  gap: 20px;
  padding: 20px;
  background: #fff;
  border: 1px solid #f0f0f0;
  border-radius: 16px;
  margin-bottom: 12px;
  transition: all 0.3s ease;
}

.recommend-item:last-child {
  margin-bottom: 0;
}

.recommend-item:hover {
  border-color: #ff9a56;
  box-shadow: 0 4px 20px rgba(255, 154, 86, 0.15);
}

.recommend-item.top-ranked {
  border-color: #ffd700;
  background: linear-gradient(135deg, #fffef5 0%, #fff9e6 100%);
}

.rank-badge {
  width: 40px;
  height: 40px;
  display: flex;
  align-items: center;
  justify-content: center;
}

.medal {
  font-size: 28px;
  filter: drop-shadow(0 2px 4px rgba(0,0,0,0.1));
}

.rank-number {
  width: 32px;
  height: 32px;
  background: #f5f7fa;
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  font-weight: 600;
  color: #909399;
}

.employee-info {
  display: flex;
  align-items: center;
  gap: 14px;
  min-width: 180px;
}

.employee-detail {
  display: flex;
  flex-direction: column;
  gap: 6px;
}

.employee-name {
  font-size: 16px;
  font-weight: 600;
  color: #303133;
}

.employee-skills {
  display: flex;
  gap: 6px;
  flex-wrap: wrap;
}

.score-section {
  flex: 1;
  display: flex;
  flex-direction: column;
  gap: 12px;
}

.total-score {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  padding: 12px 20px;
  border-radius: 12px;
  min-width: 100px;
}

.total-score.excellent {
  background: linear-gradient(135deg, #52c41a 0%, #73d13d 100%);
  color: #fff;
}

.total-score.good {
  background: linear-gradient(135deg, #faad14 0%, #ffc53d 100%);
  color: #fff;
}

.total-score.normal {
  background: #f5f5f5;
  color: #999;
}

.score-label {
  font-size: 12px;
  opacity: 0.9;
}

.score-value {
  font-size: 28px;
  font-weight: 700;
  line-height: 1.2;
}

.score-details {
  display: flex;
  gap: 16px;
  flex-wrap: wrap;
}

.score-item {
  display: flex;
  align-items: center;
  gap: 8px;
  flex: 1;
  min-width: 120px;
}

.score-item-label {
  font-size: 12px;
  color: #909399;
  white-space: nowrap;
}

.score-bar-wrapper {
  flex: 1;
  height: 6px;
  background: #f0f0f0;
  border-radius: 3px;
  overflow: hidden;
  max-width: 80px;
}

.score-bar {
  height: 100%;
  background: linear-gradient(90deg, #ff9a56 0%, #ff6b6b 100%);
  border-radius: 3px;
  transition: width 0.5s ease;
}

.score-item-value {
  font-size: 13px;
  font-weight: 600;
  color: #303133;
  min-width: 28px;
}

.distance-info {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 4px;
  padding: 12px 16px;
  background: #f5f7fa;
  border-radius: 12px;
  color: #409EFF;
}

.distance-value {
  font-size: 24px;
  font-weight: 700;
}

.distance-unit {
  font-size: 12px;
  color: #909399;
}

.action-section {
  min-width: 120px;
}

.assign-btn {
  width: 100%;
  height: 44px;
  border-radius: 12px;
  font-weight: 500;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  border: none;
  transition: all 0.3s ease;
}

.assign-btn:hover {
  transform: scale(1.02);
  box-shadow: 0 4px 20px rgba(102, 126, 234, 0.4);
}

.empty-card {
  border-radius: 16px;
  padding: 40px;
}

.empty-card :deep(.el-card__body) {
  display: flex;
  flex-direction: column;
  align-items: center;
}

.employee-card {
  border-radius: 16px;
}

.employee-card :deep(.el-card__body) {
  padding: 0;
}

.employee-header {
  padding: 20px 24px;
  border-bottom: 1px solid #f0f0f0;
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.employee-title {
  display: flex;
  align-items: center;
  gap: 10px;
  font-size: 16px;
  font-weight: 600;
  color: #303133;
}

.employee-tip {
  font-size: 13px;
  color: #909399;
}

.employee-list {
  max-height: 500px;
  overflow-y: auto;
  padding: 12px;
}

.employee-item {
  display: flex;
  align-items: center;
  gap: 16px;
  padding: 16px 20px;
  border-radius: 12px;
  margin-bottom: 8px;
  background: #fafafa;
  transition: all 0.3s ease;
}

.employee-item:hover {
  background: #f0f2f5;
  transform: translateX(4px);
}

.employee-item .employee-info {
  flex: 1;
  display: flex;
  align-items: center;
  gap: 14px;
}

.employee-item .employee-detail {
  flex: 1;
}

.employee-item .employee-name {
  font-size: 15px;
  font-weight: 600;
  color: #303133;
  margin-bottom: 6px;
}

.employee-item .employee-skills {
  display: flex;
  gap: 6px;
  flex-wrap: wrap;
}

.employee-location {
  display: flex;
  align-items: center;
  gap: 6px;
  color: #909399;
  font-size: 13px;
}

.employee-status {
  flex-shrink: 0;
}

.loading-wrapper {
  min-height: 200px;
}

:deep(.el-select-dropdown__item) {
  padding: 8px 12px;
}

:deep(.el-select-dropdown__item.hover),
:deep(.el-select-dropdown__item:hover) {
  background: #f5f7fa;
}

:deep(.el-select-dropdown__item.selected) {
  color: #ff6b6b;
  font-weight: 500;
}
</style>
