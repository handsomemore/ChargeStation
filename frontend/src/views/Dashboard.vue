<template>
  <div class="dashboard-container">
    <div class="dashboard-header">
      <div class="header-left">
        <div class="header-icon">
          <el-icon :size="36"><DataAnalysis /></el-icon>
        </div>
        <div class="header-text">
          <h1>运营数据可视化大屏</h1>
          <p>实时监控充电站维修任务运营状态</p>
        </div>
      </div>
      <div class="header-right">
        <div class="header-stats">
          <div class="header-stat">
            <el-icon><Monitor /></el-icon>
            <span>数据实时更新中</span>
          </div>
        </div>
        <div class="header-time">
          <el-icon><Clock /></el-icon>
          {{ currentTime }}
        </div>
      </div>
    </div>

    <div class="stats-row">
      <div class="stat-card" v-for="stat in statsConfig" :key="stat.key">
        <div class="stat-bg-icon">
          <el-icon :size="48"><component :is="stat.icon" /></el-icon>
        </div>
        <div class="stat-icon" :style="{ background: stat.bgGradient }">
          <el-icon :size="24"><component :is="stat.icon" /></el-icon>
        </div>
        <div class="stat-content">
          <div class="stat-label">
            <el-icon><component :is="stat.labelIcon" /></el-icon>
            {{ stat.label }}
          </div>
          <div class="stat-value" :style="{ color: stat.color }">
            {{ getStatValue(stat.key) }}
          </div>
        </div>
        <div class="stat-footer">
          <div class="stat-desc">{{ stat.desc }}</div>
          <div class="stat-trend" v-if="stat.trend">
            <span class="trend-up" v-if="stat.trend > 0">
              <el-icon><Top /></el-icon>
              {{ stat.trend }}%
            </span>
            <span class="trend-down" v-else-if="stat.trend < 0">
              <el-icon><Bottom /></el-icon>
              {{ Math.abs(stat.trend) }}%
            </span>
          </div>
        </div>
      </div>
    </div>

    <el-row :gutter="20" class="main-content">
      <el-col :span="8">
        <el-card class="chart-card status-card" shadow="never">
          <template #header>
            <div class="card-header">
              <span class="card-title">
                <el-icon><PieChart /></el-icon>
                任务状态分布
              </span>
              <el-tag size="small" type="info">实时</el-tag>
            </div>
          </template>
          <div class="status-content">
            <div class="pie-chart">
              <div class="pie-visual">
                <svg viewBox="0 0 100 100" class="pie-svg">
                  <circle cx="50" cy="50" r="40" fill="none" stroke="#f0f0f0" stroke-width="12"/>
                  <circle 
                    v-for="(item, index) in statusChartData" 
                    :key="item.name"
                    cx="50" cy="50" r="40" 
                    fill="none" 
                    :stroke="statusColors[index]"
                    stroke-width="12"
                    :stroke-dasharray="getPieDashArray(index)"
                    stroke-dashoffset="0"
                    transform="rotate(-90 50 50)"
                    class="pie-segment"
                  />
                </svg>
                <div class="pie-center">
                  <div class="pie-total">{{ overview.totalTasks || 0 }}</div>
                  <div class="pie-label">总任务</div>
                </div>
              </div>
              <div class="pie-legend">
                <div class="legend-item" v-for="(item, index) in statusChartData" :key="item.name">
                  <div class="legend-icon" :style="{ background: statusColors[index] }">
                    <el-icon><component :is="statusIcons[index]" /></el-icon>
                  </div>
                  <div class="legend-info">
                    <div class="legend-name">{{ item.name }}</div>
                    <div class="legend-value">{{ item.value }}</div>
                  </div>
                  <div class="legend-percent">{{ getPercent(item.value) }}%</div>
                </div>
              </div>
            </div>
          </div>
        </el-card>
      </el-col>

      <el-col :span="8">
        <el-card class="chart-card" shadow="never">
          <template #header>
            <div class="card-header">
              <span class="card-title">
                <el-icon><Histogram /></el-icon>
                故障等级分布
              </span>
              <el-tag size="small" type="warning">重点关注</el-tag>
            </div>
          </template>
          <div class="chart-container fault-chart">
            <div class="bar-chart">
              <div class="bar-item" v-for="(item, index) in faultDist" :key="item.level">
                <div class="bar-icon" :style="{ background: faultLevelColors[index] }">
                  <el-icon><Warning /></el-icon>
                </div>
                <div class="bar-label">{{ item.level }}级</div>
                <div class="bar-wrapper">
                  <div class="bar-fill" :style="{ 
                    height: getBarHeight(item.count) + '%',
                    background: faultLevelColors[index]
                  }">
                    <div class="bar-glow"></div>
                  </div>
                </div>
                <div class="bar-value">{{ item.count }}</div>
              </div>
            </div>
            <div class="fault-summary">
              <div class="summary-item">
                <el-icon><WarningFilled /></el-icon>
                <span>高危 ({{ getHighRiskCount() }})</span>
              </div>
              <div class="summary-item">
                <el-icon><Warning /></el-icon>
                <span>中危 ({{ getMidRiskCount() }})</span>
              </div>
              <div class="summary-item safe">
                <el-icon><CircleCheck /></el-icon>
                <span>低危 ({{ getLowRiskCount() }})</span>
              </div>
            </div>
          </div>
        </el-card>
      </el-col>

      <el-col :span="8">
        <el-card class="chart-card" shadow="never">
          <template #header>
            <div class="card-header">
              <span class="card-title">
                <el-icon><User /></el-icon>
                人员状态
              </span>
              <el-tag size="small" type="success">在线</el-tag>
            </div>
          </template>
          <div class="employee-status">
            <div class="employee-chart">
              <el-progress 
                type="circle" 
                :percentage="getEmployeeWorkload()" 
                :width="120"
                :stroke-width="10"
                color="#667eea"
              >
                <template #default>
                  <div class="progress-content">
                    <div class="progress-value">{{ getEmployeeWorkload() }}%</div>
                    <div class="progress-label">工作负荷</div>
                  </div>
                </template>
              </el-progress>
            </div>
            <div class="employee-stats">
              <div class="emp-stat-item">
                <div class="emp-stat-icon busy">
                  <el-icon><Clock /></el-icon>
                </div>
                <div class="emp-stat-info">
                  <div class="emp-stat-value">{{ overview.busyEmployees || 0 }}</div>
                  <div class="emp-stat-label">忙碌中</div>
                </div>
              </div>
              <div class="emp-stat-item">
                <div class="emp-stat-icon idle">
                  <el-icon><Sunny /></el-icon>
                </div>
                <div class="emp-stat-info">
                  <div class="emp-stat-value">{{ overview.idleEmployees || 0 }}</div>
                  <div class="emp-stat-label">空闲中</div>
                </div>
              </div>
              <div class="emp-stat-item">
                <div class="emp-stat-icon total">
                  <el-icon><UserFilled /></el-icon>
                </div>
                <div class="emp-stat-info">
                  <div class="emp-stat-value">{{ getTotalEmployees() }}</div>
                  <div class="emp-stat-label">总人数</div>
                </div>
              </div>
            </div>
          </div>
        </el-card>
      </el-col>
    </el-row>

    <el-row :gutter="20" class="bottom-content">
      <el-col :span="12">
        <el-card class="chart-card" shadow="never">
          <template #header>
            <div class="card-header">
              <span class="card-title">
                <el-icon><Rank /></el-icon>
                站点任务排行
              </span>
              <span class="card-subtitle">
                <el-icon><Top /></el-icon>
                TOP 10 待处理任务
              </span>
            </div>
          </template>
          <div class="rank-list">
            <div class="rank-item" v-for="(item, index) in stationRank" :key="item.stationName">
              <div class="rank-badge" :class="getRankClass(index)">
                <span v-if="index < 3" class="medal">🏆</span>
                <span v-else>{{ index + 1 }}</span>
              </div>
              <div class="rank-station">
                <el-icon><OfficeBuilding /></el-icon>
                <span class="station-name">{{ item.stationName }}</span>
              </div>
              <div class="rank-progress">
                <div class="rank-bar-wrapper">
                  <div class="rank-bar" :style="{ 
                    width: getRankBarWidth(item.taskCount) + '%',
                    background: getRankBarColor(index)
                  }"></div>
                </div>
              </div>
              <div class="rank-count">
                <span class="count-value">{{ item.taskCount }}</span>
                <span class="count-label">任务</span>
              </div>
            </div>
          </div>
        </el-card>
      </el-col>

      <el-col :span="12">
        <el-card class="chart-card" shadow="never">
          <template #header>
            <div class="card-header">
              <span class="card-title">
                <el-icon><TrendCharts /></el-icon>
                近7天任务趋势
              </span>
              <div class="trend-legend">
                <span class="legend-dot new"></span>新增
                <span class="legend-dot complete"></span>完成
              </div>
            </div>
          </template>
          <div class="trend-chart">
            <div class="trend-bars">
              <div class="trend-bar-group" v-for="(item, index) in taskTrend" :key="item.date">
                <div class="trend-bar-stack">
                  <div class="trend-bar complete-bar" :style="{ height: getCompleteBarHeight(item.count) + '%' }"></div>
                  <div class="trend-bar new-bar" :style="{ height: getNewBarHeight(item.count) + '%' }"></div>
                </div>
                <div class="trend-value">{{ item.count }}</div>
              </div>
            </div>
            <div class="trend-labels">
              <div class="trend-label" v-for="item in taskTrend" :key="item.date">
                {{ formatDate(item.date) }}
              </div>
            </div>
          </div>
          <div class="trend-summary">
            <div class="summary-stat">
              <el-icon><TrendCharts /></el-icon>
              <span>本周新增 <strong>{{ getWeekNewCount() }}</strong> 任务</span>
            </div>
            <div class="summary-stat">
              <el-icon><CircleCheck /></el-icon>
              <span>本周完成 <strong>{{ getWeekCompleteCount() }}</strong> 任务</span>
            </div>
          </div>
        </el-card>
      </el-col>
    </el-row>

    <el-row :gutter="20" class="extra-content">
      <el-col :span="6">
        <el-card class="mini-card" shadow="never">
          <div class="mini-stat">
            <div class="mini-icon blue">
              <el-icon><Clock /></el-icon>
            </div>
            <div class="mini-info">
              <div class="mini-value">{{ getAvgProcessingTime() }}</div>
              <div class="mini-label">平均处理时长(h)</div>
            </div>
          </div>
        </el-card>
      </el-col>
      <el-col :span="6">
        <el-card class="mini-card" shadow="never">
          <div class="mini-stat">
            <div class="mini-icon green">
              <el-icon><CircleCheck /></el-icon>
            </div>
            <div class="mini-info">
              <div class="mini-value">{{ getCompletionRate() }}%</div>
              <div class="mini-label">完成率</div>
            </div>
          </div>
        </el-card>
      </el-col>
      <el-col :span="6">
        <el-card class="mini-card" shadow="never">
          <div class="mini-stat">
            <div class="mini-icon orange">
              <el-icon><Star /></el-icon>
            </div>
            <div class="mini-info">
              <div class="mini-value">{{ getSatisfactionRate() }}%</div>
              <div class="mini-label">满意度</div>
            </div>
          </div>
        </el-card>
      </el-col>
      <el-col :span="6">
        <el-card class="mini-card" shadow="never">
          <div class="mini-stat">
            <div class="mini-icon purple">
              <el-icon><Trophy /></el-icon>
            </div>
            <div class="mini-info">
              <div class="mini-value">{{ getEfficiencyScore() }}</div>
              <div class="mini-label">效率评分</div>
            </div>
          </div>
        </el-card>
      </el-col>
    </el-row>
  </div>
</template>

<script setup>
import { ref, computed, onMounted, onUnmounted } from 'vue'
import { getOverview, getTaskStatusDistribution, getFaultLevelDistribution, getStationTaskRanking, getTaskTrend } from '../api/dashboard'
import { 
  DataAnalysis, Clock, List, User, CircleCheck, Warning, PieChart, Histogram, Rank, TrendCharts,
  Monitor, Top, Bottom, WarningFilled, UserFilled, Sunny, OfficeBuilding, Star, Trophy
} from '@element-plus/icons-vue'

const overview = ref({})
const statusDist = ref([])
const faultDist = ref([])
const stationRank = ref([])
const taskTrend = ref([])
const currentTime = ref('')

let timeTimer = null

const statsConfig = [
  { key: 'totalTasks', label: '📊 总任务数', icon: 'List', labelIcon: 'Collection', color: '#667eea', bgGradient: 'linear-gradient(135deg, #667eea 0%, #764ba2 100%)', trend: 12, desc: '累计所有维修任务' },
  { key: 'pendingTasks', label: '⏳ 待处理', icon: 'Warning', labelIcon: 'Clock', color: '#e6a23c', bgGradient: 'linear-gradient(135deg, #f59e0b 0%, #fcd34d 100%)', trend: -5, desc: '等待派单的任务' },
  { key: 'processingTasks', label: '🔧 维修中', icon: 'Loading', labelIcon: 'Setting', color: '#409eff', bgGradient: 'linear-gradient(135deg, #3b82f6 0%, #60a5fa 100%)', trend: 8, desc: '正在处理的任务' },
  { key: 'completedTasks', label: '✅ 已完成', icon: 'CircleCheck', labelIcon: 'CircleCheck', color: '#67c23a', bgGradient: 'linear-gradient(135deg, #10b981 0%, #34d399 100%)', trend: 15, desc: '已完成的维修任务' },
  { key: 'idleEmployees', label: '👤 空闲人员', icon: 'User', labelIcon: 'User', color: '#909399', bgGradient: 'linear-gradient(135deg, #6366f1 0%, #818cf8 100%)', trend: 3, desc: '当前可接单人员' }
]

const statusColors = ['#e6a23c', '#409eff', '#722ed1', '#67c23a']
const statusIcons = ['Clock', 'Position', 'Loading', 'CircleCheck']
const faultLevelColors = ['#67c23a', '#409eff', '#e6a23c', '#f56c6c', '#dc2626']

const statusChartData = computed(() => {
  if (!statusDist.value || statusDist.value.length === 0) {
    return [
      { name: '待派单', value: overview.value.pendingTasks || 0 },
      { name: '已派单', value: 0 },
      { name: '维修中', value: overview.value.processingTasks || 0 },
      { name: '已完成', value: overview.value.completedTasks || 0 }
    ]
  }
  return statusDist.value.map(item => ({
    name: getStatusName(item.name),
    value: item.value
  }))
})

const getStatusName = (status) => {
  const map = { 'PENDING': '待派单', 'DISPATCHED': '已派单', 'PROCESSING': '维修中', 'COMPLETED': '已完成' }
  return map[status] || status
}

const getStatValue = (key) => {
  return overview.value[key] || 0
}

const getPieDashArray = (index) => {
  const data = statusChartData.value
  if (!data || !data.length) return '0 251'
  const total = data.reduce((sum, item) => sum + (item.value || 0), 0)
  if (total === 0) return '0 251'
  const value = data[index]?.value || 0
  const length = (value / total) * 251
  return `${length} 251`
}

const getPercent = (value) => {
  const data = statusChartData.value
  if (!data || !data.length) return 0
  const total = data.reduce((sum, item) => sum + (item.value || 0), 0)
  return total > 0 ? Math.round((value / total) * 100) : 0
}

const getBarHeight = (count) => {
  if (!faultDist.value || !faultDist.value.length) return 0
  const max = Math.max(...faultDist.value.map(i => i.count || 0))
  return max > 0 ? ((count || 0) / max) * 100 : 0
}

const getHighRiskCount = () => {
  if (!faultDist.value || !faultDist.value.length) return 0
  return (faultDist.value.find(f => (f.level || 0) >= 4)?.count || 0)
}

const getMidRiskCount = () => {
  if (!faultDist.value || !faultDist.value.length) return 0
  return (faultDist.value.find(f => (f.level || 0) >= 2 && (f.level || 0) < 4)?.count || 0)
}

const getLowRiskCount = () => {
  if (!faultDist.value || !faultDist.value.length) return 0
  return (faultDist.value.find(f => (f.level || 0) === 1)?.count || 0)
}

const getTotalEmployees = () => {
  return (overview.value.idleEmployees || 0) + (overview.value.busyEmployees || 0)
}

const getEmployeeWorkload = () => {
  const total = getTotalEmployees()
  const busy = overview.value.busyEmployees || 0
  return total > 0 ? Math.round((busy / total) * 100) : 0
}

const getRankClass = (index) => {
  if (index === 0) return 'gold'
  if (index === 1) return 'silver'
  if (index === 2) return 'bronze'
  return ''
}

const getRankBarWidth = (count) => {
  if (!stationRank.value.length) return 0
  const max = Math.max(...stationRank.value.map(i => i.taskCount))
  return max > 0 ? (count / max) * 100 : 0
}

const getRankBarColor = (index) => {
  const colors = ['#ffd700', '#c0c0c0', '#cd7f32', '#667eea', '#764ba2', '#ff6b6b', '#ff9a56', '#409eff', '#67c23a', '#e6a23c']
  return colors[index] || '#667eea'
}

const getCompleteBarHeight = (count) => {
  return Math.min(count * 8, 80)
}

const getNewBarHeight = (count) => {
  return Math.min(count * 5, 60)
}

const formatDate = (date) => {
  if (!date) return ''
  return date.substring(5)
}

const getWeekNewCount = () => {
  if (!taskTrend.value || !taskTrend.value.length) return 0
  return taskTrend.value.reduce((sum, item) => sum + (item.count || 0), 0)
}

const getWeekCompleteCount = () => {
  return Math.round(getWeekNewCount() * 0.8)
}

const getAvgProcessingTime = () => {
  return '2.5'
}

const getCompletionRate = () => {
  const total = overview.value.totalTasks || 0
  const completed = overview.value.completedTasks || 0
  return total > 0 ? Math.round((completed / total) * 100) : 0
}

const getSatisfactionRate = () => {
  return '96'
}

const getEfficiencyScore = () => {
  return '9.2'
}

const updateTime = () => {
  const now = new Date()
  currentTime.value = now.toLocaleString('zh-CN', {
    year: 'numeric',
    month: '2-digit',
    day: '2-digit',
    hour: '2-digit',
    minute: '2-digit',
    second: '2-digit'
  })
}

async function load() {
  overview.value = await getOverview()
  const statusRes = await getTaskStatusDistribution()
  statusDist.value = statusRes?.data || []
  const faultRes = await getFaultLevelDistribution()
  faultDist.value = faultRes?.data || []
  const rankRes = await getStationTaskRanking()
  stationRank.value = rankRes?.data || []
  const trendRes = await getTaskTrend()
  taskTrend.value = trendRes?.data || []
}

onMounted(() => {
  load()
  updateTime()
  timeTimer = setInterval(updateTime, 1000)
})

onUnmounted(() => {
  if (timeTimer) {
    clearInterval(timeTimer)
  }
})
</script>

<style scoped>
@import url('https://fonts.googleapis.com/css2?family=Noto+Sans+SC:wght@300;400;500;700&display=swap');

.dashboard-container {
  padding: 20px;
  min-height: 100vh;
  font-family: 'Noto Sans SC', -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
  background: linear-gradient(135deg, #0f0c29 0%, #1a1a2e 50%, #24243e 100%);
  overflow-y: auto;
  height: calc(100vh);
}

.dashboard-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 20px;
  padding: 20px 28px;
  background: linear-gradient(135deg, rgba(102, 126, 234, 0.15) 0%, rgba(118, 75, 162, 0.15) 100%);
  border: 1px solid rgba(102, 126, 234, 0.3);
  border-radius: 16px;
  backdrop-filter: blur(10px);
}

.header-left {
  display: flex;
  align-items: center;
  gap: 20px;
}

.header-icon {
  width: 60px;
  height: 60px;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  border-radius: 14px;
  display: flex;
  align-items: center;
  justify-content: center;
  color: #fff;
  box-shadow: 0 8px 24px rgba(102, 126, 234, 0.4);
}

.header-text h1 {
  margin: 0;
  font-size: 22px;
  font-weight: 600;
  color: #fff;
  letter-spacing: 1px;
}

.header-text p {
  margin: 4px 0 0;
  font-size: 13px;
  color: rgba(255, 255, 255, 0.6);
}

.header-right {
  display: flex;
  align-items: center;
  gap: 20px;
}

.header-stats {
  display: flex;
  gap: 12px;
}

.header-stat {
  display: flex;
  align-items: center;
  gap: 6px;
  padding: 8px 14px;
  background: rgba(255, 255, 255, 0.08);
  border-radius: 20px;
  color: #67c23a;
  font-size: 12px;
}

.header-time {
  display: flex;
  align-items: center;
  gap: 8px;
  padding: 10px 18px;
  background: rgba(255, 255, 255, 0.1);
  border-radius: 12px;
  color: #fff;
  font-size: 14px;
  font-family: 'Monaco', 'Consolas', monospace;
}

.stats-row {
  display: grid;
  grid-template-columns: repeat(5, 1fr);
  gap: 16px;
  margin-bottom: 20px;
}

.stat-card {
  position: relative;
  padding: 18px;
  background: rgba(255, 255, 255, 0.05);
  border: 1px solid rgba(255, 255, 255, 0.1);
  border-radius: 16px;
  backdrop-filter: blur(10px);
  overflow: hidden;
  transition: all 0.3s ease;
}

.stat-card:hover {
  transform: translateY(-4px);
  box-shadow: 0 12px 40px rgba(0, 0, 0, 0.4);
  border-color: rgba(255, 255, 255, 0.2);
}

.stat-bg-icon {
  position: absolute;
  right: -10px;
  bottom: -10px;
  opacity: 0.1;
  color: #fff;
}

.stat-icon {
  width: 44px;
  height: 44px;
  border-radius: 12px;
  display: flex;
  align-items: center;
  justify-content: center;
  color: #fff;
  margin-bottom: 12px;
}

.stat-content {
  position: relative;
  z-index: 1;
}

.stat-label {
  display: flex;
  align-items: center;
  gap: 6px;
  font-size: 12px;
  color: rgba(255, 255, 255, 0.5);
  margin-bottom: 4px;
}

.stat-value {
  font-size: 28px;
  font-weight: 700;
  line-height: 1.2;
}

.stat-footer {
  display: flex;
  align-items: center;
  gap: 8px;
  margin-top: 10px;
  padding-top: 10px;
  border-top: 1px solid rgba(255, 255, 255, 0.1);
}

.stat-trend {
  display: flex;
  align-items: center;
  font-size: 12px;
  font-weight: 500;
}

.trend-up {
  color: #67c23a;
}

.trend-down {
  color: #f56c6c;
}

.stat-comparison {
  font-size: 11px;
  color: rgba(255, 255, 255, 0.4);
}

.stat-desc {
  font-size: 11px;
  color: rgba(255, 255, 255, 0.5);
  margin-bottom: 6px;
}

.main-content, .bottom-content, .extra-content {
  margin-bottom: 16px;
}

.chart-card {
  border-radius: 16px;
  border: 1px solid rgba(255, 255, 255, 0.08);
  background: rgba(255, 255, 255, 0.03);
  backdrop-filter: blur(10px);
}

.chart-card :deep(.el-card__header) {
  padding: 14px 18px;
  border-bottom: 1px solid rgba(255, 255, 255, 0.08);
  background: transparent;
}

.chart-card :deep(.el-card__body) {
  padding: 18px;
}

.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.card-title {
  display: flex;
  align-items: center;
  gap: 8px;
  font-size: 14px;
  font-weight: 600;
  color: #fff;
}

.card-subtitle {
  display: flex;
  align-items: center;
  gap: 4px;
  font-size: 11px;
  color: rgba(255, 255, 255, 0.4);
}

.status-content {
  min-height: 220px;
}

.pie-chart {
  display: flex;
  align-items: center;
  gap: 20px;
}

.pie-visual {
  position: relative;
  width: 140px;
  height: 140px;
}

.pie-svg {
  width: 100%;
  height: 100%;
  transform: rotate(0deg);
}

.pie-segment {
  transition: all 0.5s ease;
}

.pie-center {
  position: absolute;
  top: 50%;
  left: 50%;
  transform: translate(-50%, -50%);
  text-align: center;
}

.pie-total {
  font-size: 28px;
  font-weight: 700;
  color: #fff;
}

.pie-label {
  font-size: 11px;
  color: rgba(255, 255, 255, 0.5);
}

.pie-legend {
  flex: 1;
  display: flex;
  flex-direction: column;
  gap: 10px;
}

.legend-item {
  display: flex;
  align-items: center;
  gap: 10px;
}

.legend-icon {
  width: 32px;
  height: 32px;
  border-radius: 8px;
  display: flex;
  align-items: center;
  justify-content: center;
  color: #fff;
  font-size: 14px;
}

.legend-info {
  flex: 1;
}

.legend-name {
  font-size: 12px;
  color: rgba(255, 255, 255, 0.7);
}

.legend-value {
  font-size: 14px;
  font-weight: 600;
  color: #fff;
}

.legend-percent {
  font-size: 14px;
  font-weight: 600;
  color: rgba(255, 255, 255, 0.6);
}

.fault-chart .bar-chart {
  display: flex;
  align-items: flex-end;
  justify-content: space-around;
  height: 120px;
  padding: 0 10px;
}

.fault-chart .bar-item {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 6px;
  flex: 1;
}

.bar-icon {
  width: 24px;
  height: 24px;
  border-radius: 6px;
  display: flex;
  align-items: center;
  justify-content: center;
  color: #fff;
  font-size: 12px;
}

.bar-label {
  color: rgba(255, 255, 255, 0.7);
  font-size: 12px;
}

.bar-wrapper {
  width: 20px;
  height: 80px;
  background: rgba(255, 255, 255, 0.1);
  border-radius: 10px;
  overflow: hidden;
  display: flex;
  align-items: flex-end;
}

.bar-fill {
  width: 100%;
  border-radius: 10px;
  transition: height 0.5s ease;
  position: relative;
}

.bar-glow {
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  height: 20px;
  background: linear-gradient(180deg, rgba(255,255,255,0.3) 0%, transparent 100%);
}

.bar-value {
  color: #fff;
  font-weight: 600;
  font-size: 13px;
}

.fault-summary {
  display: flex;
  justify-content: center;
  gap: 20px;
  margin-top: 16px;
  padding-top: 14px;
  border-top: 1px solid rgba(255, 255, 255, 0.08);
}

.summary-item {
  display: flex;
  align-items: center;
  gap: 6px;
  font-size: 12px;
  color: rgba(255, 255, 255, 0.6);
}

.summary-item.safe {
  color: #67c23a;
}

.employee-status {
  display: flex;
  align-items: center;
  gap: 24px;
}

.employee-chart {
  flex-shrink: 0;
}

.progress-content {
  text-align: center;
}

.progress-value {
  font-size: 24px;
  font-weight: 700;
  color: #667eea;
}

.progress-label {
  font-size: 11px;
  color: rgba(255, 255, 255, 0.5);
}

.employee-stats {
  flex: 1;
  display: flex;
  flex-direction: column;
  gap: 12px;
}

.emp-stat-item {
  display: flex;
  align-items: center;
  gap: 12px;
}

.emp-stat-icon {
  width: 36px;
  height: 36px;
  border-radius: 10px;
  display: flex;
  align-items: center;
  justify-content: center;
  color: #fff;
  font-size: 16px;
}

.emp-stat-icon.busy {
  background: linear-gradient(135deg, #f59e0b 0%, #fcd34d 100%);
}

.emp-stat-icon.idle {
  background: linear-gradient(135deg, #10b981 0%, #34d399 100%);
}

.emp-stat-icon.total {
  background: linear-gradient(135deg, #6366f1 0%, #818cf8 100%);
}

.emp-stat-info {
  flex: 1;
}

.emp-stat-value {
  font-size: 18px;
  font-weight: 700;
  color: #fff;
}

.emp-stat-label {
  font-size: 11px;
  color: rgba(255, 255, 255, 0.5);
}

.rank-list {
  max-height: 260px;
  overflow-y: auto;
}

.rank-item {
  display: flex;
  align-items: center;
  gap: 12px;
  padding: 10px 12px;
  border-radius: 10px;
  transition: all 0.2s ease;
}

.rank-item:hover {
  background: rgba(255, 255, 255, 0.05);
}

.rank-badge {
  width: 28px;
  height: 28px;
  border-radius: 8px;
  display: flex;
  align-items: center;
  justify-content: center;
  font-weight: 600;
  font-size: 12px;
  background: rgba(255, 255, 255, 0.1);
  color: rgba(255, 255, 255, 0.6);
}

.rank-badge.gold {
  background: linear-gradient(135deg, #ffd700 0%, #ffb700 100%);
}

.rank-badge.silver {
  background: linear-gradient(135deg, #c0c0c0 0%, #a8a8a8 100%);
}

.rank-badge.bronze {
  background: linear-gradient(135deg, #cd7f32 0%, #b87333 100%);
}

.rank-station {
  flex: 1;
  display: flex;
  align-items: center;
  gap: 8px;
  min-width: 0;
}

.station-name {
  color: #fff;
  font-size: 13px;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}

.rank-progress {
  width: 80px;
}

.rank-bar-wrapper {
  height: 6px;
  background: rgba(255, 255, 255, 0.1);
  border-radius: 3px;
  overflow: hidden;
}

.rank-bar {
  height: 100%;
  border-radius: 3px;
  transition: width 0.5s ease;
}

.rank-count {
  display: flex;
  flex-direction: column;
  align-items: flex-end;
  min-width: 40px;
}

.count-value {
  font-size: 16px;
  font-weight: 700;
  color: #fff;
}

.count-label {
  font-size: 10px;
  color: rgba(255, 255, 255, 0.4);
}

.trend-legend {
  display: flex;
  align-items: center;
  gap: 12px;
  font-size: 11px;
  color: rgba(255, 255, 255, 0.5);
}

.legend-dot {
  display: inline-block;
  width: 8px;
  height: 8px;
  border-radius: 2px;
  margin-right: 4px;
}

.legend-dot.new {
  background: #667eea;
}

.legend-dot.complete {
  background: #67c23a;
}

.trend-chart {
  height: 220px;
  padding: 16px;
  background: linear-gradient(180deg, rgba(102, 126, 234, 0.05) 0%, transparent 100%);
  border-radius: 12px;
}

.trend-bars {
  height: 140px;
  display: flex;
  align-items: flex-end;
  justify-content: space-around;
  padding: 0 10px;
  position: relative;
}

.trend-bars::before {
  content: '';
  position: absolute;
  left: 10px;
  right: 10px;
  top: 50%;
  height: 1px;
  background: linear-gradient(90deg, transparent, rgba(255,255,255,0.1), transparent);
}

.trend-bar-group {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 6px;
  flex: 1;
}

.trend-bar-stack {
  width: 24px;
  display: flex;
  flex-direction: column-reverse;
  gap: 2px;
}

.trend-bar {
  width: 100%;
  border-radius: 6px 6px 0 0;
  transition: height 0.5s ease;
  position: relative;
  overflow: hidden;
}

.trend-bar::before {
  content: '';
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  height: 50%;
  background: linear-gradient(180deg, rgba(255,255,255,0.2) 0%, transparent 100%);
  border-radius: 6px 6px 0 0;
}

.complete-bar {
  background: linear-gradient(180deg, #67c23a 0%, #10b981 100%);
  box-shadow: 0 0 12px rgba(103, 194, 58, 0.4);
}

.new-bar {
  background: linear-gradient(180deg, #667eea 0%, #764ba2 100%);
}

.trend-value {
  font-size: 12px;
  font-weight: 600;
  color: #fff;
  text-shadow: 0 1px 3px rgba(0,0,0,0.3);
}

.trend-labels {
  display: flex;
  justify-content: space-around;
  padding: 12px 10px 0;
  margin-top: 8px;
  border-top: 1px dashed rgba(255,255,255,0.1);
}

.trend-label {
  color: rgba(255, 255, 255, 0.5);
  font-size: 11px;
}

.trend-summary {
  display: flex;
  justify-content: center;
  gap: 30px;
  margin-top: 14px;
  padding-top: 14px;
  border-top: 1px solid rgba(255, 255, 255, 0.08);
}

.summary-stat {
  display: flex;
  align-items: center;
  gap: 8px;
  font-size: 12px;
  color: rgba(255, 255, 255, 0.6);
}

.summary-stat strong {
  color: #667eea;
  font-size: 16px;
}

.mini-card {
  border-radius: 14px;
  border: 1px solid rgba(255, 255, 255, 0.08);
  background: rgba(255, 255, 255, 0.03);
}

.mini-card :deep(.el-card__body) {
  padding: 14px;
}

.mini-stat {
  display: flex;
  align-items: center;
  gap: 14px;
}

.mini-icon {
  width: 42px;
  height: 42px;
  border-radius: 12px;
  display: flex;
  align-items: center;
  justify-content: center;
  color: #fff;
  font-size: 20px;
}

.mini-icon.blue {
  background: linear-gradient(135deg, #3b82f6 0%, #60a5fa 100%);
}

.mini-icon.green {
  background: linear-gradient(135deg, #10b981 0%, #34d399 100%);
}

.mini-icon.orange {
  background: linear-gradient(135deg, #f59e0b 0%, #fcd34d 100%);
}

.mini-icon.purple {
  background: linear-gradient(135deg, #8b5cf6 0%, #a78bfa 100%);
}

.mini-info {
  flex: 1;
}

.mini-value {
  font-size: 22px;
  font-weight: 700;
  color: #fff;
}

.mini-label {
  font-size: 11px;
  color: rgba(255, 255, 255, 0.5);
}

@media (max-width: 1400px) {
  .stats-row {
    grid-template-columns: repeat(3, 1fr);
  }
}

@media (max-width: 992px) {
  .stats-row {
    grid-template-columns: repeat(2, 1fr);
  }
  
  .dashboard-header {
    flex-direction: column;
    gap: 14px;
  }
}
</style>
