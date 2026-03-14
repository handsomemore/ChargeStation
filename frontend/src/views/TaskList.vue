<template>
  <div class="task-container">
    <div class="task-header">
      <div class="header-content">
        <div class="header-icon">
          <el-icon :size="32"><List /></el-icon>
        </div>
        <div class="header-text">
          <h1>维修任务清单</h1>
          <p>智能管理与派发维修任务</p>
        </div>
      </div>
      <div class="header-actions">
        <el-button type="primary" class="add-btn" @click="handleAdd">
          <el-icon><Plus /></el-icon>
          新增任务
        </el-button>
      </div>
    </div>

    <el-card class="filter-card" shadow="never">
      <div class="filter-bar">
        <div class="filter-group">
          <div class="filter-item">
            <span class="filter-label">状态</span>
            <el-select v-model="query.status" placeholder="全部" clearable class="filter-select">
              <el-option label="待派单" value="PENDING" />
              <el-option label="已派单" value="DISPATCHED" />
              <el-option label="维修中" value="PROCESSING" />
              <el-option label="已完成" value="COMPLETED" />
            </el-select>
          </div>
          <div class="filter-item">
            <span class="filter-label">故障等级</span>
            <el-select v-model="query.faultLevel" placeholder="全部" clearable class="filter-select">
              <el-option v-for="i in 5" :key="i" :label="`${i}级`" :value="i" />
            </el-select>
          </div>
        </div>
        <div class="filter-actions">
          <el-button type="primary" class="search-btn" @click="loadList">
            <el-icon><Search /></el-icon>
            查询
          </el-button>
          <el-button class="refresh-btn" @click="refreshCache">
            <el-icon><Refresh /></el-icon>
            刷新缓存
          </el-button>
        </div>
      </div>
    </el-card>

    <el-card class="table-card" shadow="never">
      <el-table 
        :data="list" 
        class="custom-table"
        :row-class-name="tableRowClassName"
        @row-click="handleRowClick"
      >
        <el-table-column prop="taskNo" label="任务编号" width="140">
          <template #default="{ row }">
            <div class="task-no">
              <el-icon><Ticket /></el-icon>
              {{ row.taskNo }}
            </div>
          </template>
        </el-table-column>
        <el-table-column prop="stationName" label="充电站" width="160">
          <template #default="{ row }">
            <div class="station-info">
              <el-icon><OfficeBuilding /></el-icon>
              {{ row.stationName }}
            </div>
          </template>
        </el-table-column>
        <el-table-column prop="faultType" label="故障类型" width="110">
          <template #default="{ row }">
            <el-tag class="fault-tag" :type="getFaultTypeTag(row.faultType)">
              {{ row.faultType }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="faultLevel" label="等级" width="80">
          <template #default="{ row }">
            <div class="level-badge" :class="`level-${row.faultLevel}`">
              <span class="level-dot"></span>
              {{ row.faultLevel }}级
            </div>
          </template>
        </el-table-column>
        <el-table-column prop="faultDesc" label="故障描述" width="200">
          <template #default="{ row }">
            <el-tooltip :content="row.faultDesc" placement="top" :show-after="500">
              <div class="fault-desc">{{ row.faultDesc }}</div>
            </el-tooltip>
          </template>
        </el-table-column>
        <el-table-column prop="status" label="状态" width="100">
          <template #default="{ row }">
            <div class="status-badge" :class="row.status.toLowerCase()">
              <span class="status-dot"></span>
              {{ statusText(row.status) }}
            </div>
          </template>
        </el-table-column>
        <el-table-column prop="assigneeName" label="派单人员" width="120">
          <template #default="{ row }">
            <div class="assignee" v-if="row.assigneeName">
              <el-icon><User /></el-icon>
              {{ row.assigneeName }}
            </div>
            <span class="no-assignee" v-else>未分配</span>
          </template>
        </el-table-column>
        <el-table-column label="操作" width="180" fixed="right">
          <template #default="{ row }">
            <div class="action-buttons">
              <el-button link type="primary" class="action-btn" @click.stop="handleEdit(row)">
                <el-icon><Edit /></el-icon>
                编辑
              </el-button>
              <el-button 
                link 
                type="warning" 
                class="action-btn dispatch-btn" 
                @click.stop="handleDispatch(row)" 
                v-if="row.status === 'PENDING'"
              >
                <el-icon><Promotion /></el-icon>
                智能派单
              </el-button>
              <el-button link type="danger" class="action-btn" @click.stop="handleDelete(row)">
                <el-icon><Delete /></el-icon>
                删除
              </el-button>
            </div>
          </template>
        </el-table-column>
      </el-table>

      <div class="pagination-wrapper">
        <el-pagination
          v-model:current-page="query.page"
          v-model:page-size="query.size"
          :total="total"
          :page-sizes="[10, 20, 50]"
          :pager-count="5"
          layout="total, sizes, prev, pager, next, jumper"
          @size-change="loadList"
          @current-change="loadList"
          background
        />
      </div>
    </el-card>

    <el-dialog 
      v-model="dialogVisible" 
      :title="isEdit ? '编辑任务' : '新增任务'" 
      width="550px"
      class="task-dialog"
      :close-on-click-modal="false"
    >
      <div class="dialog-form">
        <el-form :model="form" label-position="top">
          <el-row :gutter="20">
            <el-col :span="12">
              <el-form-item label="充电站名称" required>
                <el-input v-model="form.stationName" placeholder="请输入充电站名称" />
              </el-form-item>
            </el-col>
            <el-col :span="12">
              <el-form-item label="故障类型">
                <el-input v-model="form.faultType" placeholder="如：充电故障" />
              </el-form-item>
            </el-col>
          </el-row>
          <el-row :gutter="20">
            <el-col :span="12">
              <el-form-item label="故障等级">
                <el-select v-model="form.faultLevel" placeholder="请选择" style="width: 100%">
                  <el-option v-for="i in 5" :key="i" :label="`${i}级`" :value="i" />
                </el-select>
              </el-form-item>
            </el-col>
            <el-col :span="12" v-if="isEdit">
              <el-form-item label="状态">
                <el-select v-model="form.status" style="width: 100%">
                  <el-option label="待派单" value="PENDING" />
                  <el-option label="已派单" value="DISPATCHED" />
                  <el-option label="维修中" value="PROCESSING" />
                  <el-option label="已完成" value="COMPLETED" />
                </el-select>
              </el-form-item>
            </el-col>
          </el-row>
          <el-form-item label="故障描述">
            <el-input v-model="form.faultDesc" type="textarea" rows="3" placeholder="请描述故障情况" />
          </el-form-item>
          <el-row :gutter="20">
            <el-col :span="12">
              <el-form-item label="经度">
                <el-input-number v-model="form.longitude" :precision="6" :step="0.01" style="width: 100%" />
              </el-form-item>
            </el-col>
            <el-col :span="12">
              <el-form-item label="纬度">
                <el-input-number v-model="form.latitude" :precision="6" :step="0.01" style="width: 100%" />
              </el-form-item>
            </el-col>
          </el-row>
        </el-form>
      </div>
      <template #footer>
        <div class="dialog-footer">
          <el-button @click="dialogVisible = false">取消</el-button>
          <el-button type="primary" @click="submitForm">确定</el-button>
        </div>
      </template>
    </el-dialog>

    <el-dialog 
      v-model="dispatchVisible" 
      title="智能派单推荐" 
      width="800px"
      class="dispatch-dialog"
    >
      <div class="dispatch-header">
        <el-icon><TrendCharts /></el-icon>
        <span>根据故障等级、距离、技能匹配度为您推荐最优员工</span>
      </div>
      <el-table :data="recommendList" class="dispatch-table">
        <el-table-column prop="employeeName" label="员工" width="120">
          <template #default="{ row }">
            <div class="employee-cell">
              <el-avatar :size="36" :style="getAvatarStyle(row.employeeName)">
                {{ row.employeeName?.charAt(0) }}
              </el-avatar>
              <span>{{ row.employeeName }}</span>
            </div>
          </template>
        </el-table-column>
        <el-table-column prop="skills" label="技能" min-width="160">
          <template #default="{ row }">
            <div class="skills-tags">
              <el-tag 
                v-for="skill in (row.skills || '').split(',').slice(0, 2)" 
                :key="skill"
                size="small"
                type="info"
              >
                {{ skill.trim() }}
              </el-tag>
            </div>
          </template>
        </el-table-column>
        <el-table-column prop="distanceKm" label="距离(km)" width="100">
          <template #default="{ row }">
            <div class="score-cell distance">
              <el-icon><Location /></el-icon>
              {{ row.distanceKm?.toFixed(1) }}
            </div>
          </template>
        </el-table-column>
        <el-table-column prop="skillMatchScore" label="技能分" width="90">
          <template #default="{ row }">
            <div class="score-cell skill">
              <div class="score-bar">
                <div class="score-fill" :style="{ width: `${row.skillMatchScore}%` }"></div>
              </div>
              <span>{{ row.skillMatchScore?.toFixed(0) }}</span>
            </div>
          </template>
        </el-table-column>
        <el-table-column prop="distanceScore" label="距离分" width="90">
          <template #default="{ row }">
            <div class="score-cell">
              <div class="score-bar">
                <div class="score-fill" :style="{ width: `${row.distanceScore}%` }"></div>
              </div>
              <span>{{ row.distanceScore?.toFixed(0) }}</span>
            </div>
          </template>
        </el-table-column>
        <el-table-column prop="timeDecayScore" label="时间分" width="90">
          <template #default="{ row }">
            <div class="score-cell">
              <div class="score-bar">
                <div class="score-fill" :style="{ width: `${row.timeDecayScore}%` }"></div>
              </div>
              <span>{{ row.timeDecayScore?.toFixed(0) }}</span>
            </div>
          </template>
        </el-table-column>
        <el-table-column prop="score" label="总分" width="90">
          <template #default="{ row }">
            <div class="total-score" :class="getScoreClass(row.score)">
              {{ row.score?.toFixed(1) }}
            </div>
          </template>
        </el-table-column>
        <el-table-column label="操作" width="100">
          <template #default="{ row }">
            <el-button type="primary" size="small" class="assign-btn" @click="doAssign(row)">
              <el-icon><Check /></el-icon>
              派单
            </el-button>
          </template>
        </el-table-column>
      </el-table>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, reactive, onMounted } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { getTaskList, createTask, updateTask, deleteTask, refreshTaskCache } from '../api/task'
import { recommendEmployees, assignTask } from '../api/dispatch'
import { 
  List, Plus, Search, Refresh, Ticket, OfficeBuilding, 
  User, Edit, Delete, Promotion, TrendCharts, Location, Check 
} from '@element-plus/icons-vue'

const list = ref([])
const total = ref(0)
const query = reactive({ page: 1, size: 10, status: '', faultLevel: null })
const dialogVisible = ref(false)
const dispatchVisible = ref(false)
const isEdit = ref(false)
const form = reactive({ stationName: '', faultType: '', faultLevel: 1, faultDesc: '', longitude: 116.4, latitude: 39.9, status: 'PENDING' })
const editId = ref(null)
const dispatchTaskId = ref(null)
const recommendList = ref([])

function statusType(s) {
  const m = { PENDING: 'warning', DISPATCHED: 'info', PROCESSING: 'primary', COMPLETED: 'success' }
  return m[s] || 'info'
}
function statusText(s) {
  const m = { PENDING: '待派单', DISPATCHED: '已派单', PROCESSING: '维修中', COMPLETED: '已完成' }
  return m[s] || s
}

function getFaultTypeTag(type) {
  if (!type) return 'info'
  const map = {
    '充电': 'warning',
    '电气': 'danger',
    '机械': 'primary',
    '软件': 'success'
  }
  for (const key in map) {
    if (type.includes(key)) return map[key]
  }
  return 'info'
}

function getAvatarStyle(name) {
  const colors = ['#409EFF', '#67C23A', '#E6A23C', '#F56C6C', '#909399']
  const index = name ? name.charCodeAt(0) % colors.length : 0
  return { backgroundColor: colors[index] }
}

function getScoreClass(score) {
  if (score >= 80) return 'excellent'
  if (score >= 60) return 'good'
  return 'normal'
}

function tableRowClassName({ row }) {
  if (row.status === 'PENDING') return 'pending-row'
  return ''
}

function handleRowClick(row) {}

async function loadList() {
  const res = await getTaskList(query)
  list.value = res.list || []
  total.value = res.total || 0
}

async function refreshCache() {
  await refreshTaskCache()
  ElMessage.success('缓存已刷新')
  loadList()
}

function handleAdd() {
  isEdit.value = false
  Object.assign(form, { stationName: '', faultType: '', faultLevel: 1, faultDesc: '', longitude: 116.4, latitude: 39.9, status: 'PENDING' })
  dialogVisible.value = true
}

function handleEdit(row) {
  isEdit.value = true
  editId.value = row.id
  Object.assign(form, { ...row })
  dialogVisible.value = true
}

async function submitForm() {
  if (isEdit.value) {
    await updateTask(editId.value, form)
    ElMessage.success('更新成功')
  } else {
    await createTask(form)
    ElMessage.success('新增成功')
  }
  dialogVisible.value = false
  loadList()
}

async function handleDelete(row) {
  await ElMessageBox.confirm('确定删除该任务？', '提示', { type: 'warning' })
  await deleteTask(row.id)
  ElMessage.success('删除成功')
  loadList()
}

async function handleDispatch(row) {
  dispatchTaskId.value = row.id
  recommendList.value = await recommendEmployees(row.id)
  dispatchVisible.value = true
}

async function doAssign(row) {
  await assignTask(dispatchTaskId.value, row.employeeId)
  ElMessage.success('派单成功')
  dispatchVisible.value = false
  loadList()
}

onMounted(loadList)
</script>

<style scoped>
@import url('https://fonts.googleapis.com/css2?family=Noto+Sans+SC:wght@300;400;500;700&display=swap');

.task-container {
  padding: 24px;
  min-height: 100vh;
  font-family: 'Noto Sans SC', -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
  overflow-y: auto;
  height: calc(100vh);
}

.task-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 24px;
  padding: 28px 32px;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  border-radius: 16px;
  box-shadow: 0 8px 32px rgba(102, 126, 234, 0.35);
  position: relative;
  overflow: hidden;
}

.task-header::before {
  content: '';
  position: absolute;
  top: -50%;
  right: -20%;
  width: 400px;
  height: 400px;
  background: radial-gradient(circle, rgba(255,255,255,0.15) 0%, transparent 70%);
  animation: pulse 4s ease-in-out infinite;
}

@keyframes pulse {
  0%, 100% { transform: scale(1); opacity: 0.5; }
  50% { transform: scale(1.1); opacity: 0.8; }
}

.header-content {
  display: flex;
  align-items: center;
  gap: 20px;
  z-index: 1;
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
  color: rgba(255,255,255,0.8);
}

.header-actions {
  z-index: 1;
}

.add-btn {
  height: 44px;
  padding: 0 24px;
  font-size: 15px;
  font-weight: 500;
  border-radius: 12px;
  background: linear-gradient(135deg, #fff 0%, #f0f0f0 100%);
  color: #667eea;
  border: none;
  box-shadow: 0 4px 16px rgba(0,0,0,0.15);
  transition: all 0.3s ease;
}

.add-btn:hover {
  transform: translateY(-2px);
  box-shadow: 0 6px 24px rgba(0,0,0,0.2);
}

.filter-card {
  border-radius: 16px;
  margin-bottom: 24px;
  border: none;
  background: #fff;
  box-shadow: 0 2px 16px rgba(0,0,0,0.06);
}

.filter-card :deep(.el-card__body) {
  padding: 20px 24px;
}

.filter-bar {
  display: flex;
  justify-content: space-between;
  align-items: center;
  flex-wrap: wrap;
  gap: 16px;
}

.filter-group {
  display: flex;
  gap: 16px;
  flex-wrap: wrap;
}

.filter-item {
  display: flex;
  align-items: center;
  gap: 10px;
}

.filter-label {
  font-size: 14px;
  color: #606266;
  font-weight: 500;
}

.filter-select {
  width: 140px;
}

.filter-select :deep(.el-input__wrapper) {
  border-radius: 10px;
}

.filter-actions {
  display: flex;
  gap: 12px;
}

.search-btn, .refresh-btn {
  height: 38px;
  padding: 0 20px;
  border-radius: 10px;
  font-weight: 500;
  transition: all 0.3s ease;
}

.search-btn {
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  border: none;
}

.search-btn:hover {
  transform: translateY(-1px);
  box-shadow: 0 4px 16px rgba(102, 126, 234, 0.4);
}

.refresh-btn {
  background: #f5f7fa;
  border: 1px solid #dcdfe6;
  color: #606266;
}

.table-card {
  border-radius: 16px;
  border: none;
  box-shadow: 0 2px 16px rgba(0,0,0,0.06);
}

.table-card :deep(.el-card__body) {
  padding: 0;
}

.custom-table {
  width: 100%;
}

.custom-table :deep(.el-table__header-wrapper th) {
  background: linear-gradient(135deg, #f8f9fc 0%, #f0f2f5 100%);
  color: #303133;
  font-weight: 600;
  font-size: 14px;
  padding: 16px 0;
}

.custom-table :deep(.el-table__body-wrapper) {
  padding: 8px 0;
}

.custom-table :deep(.el-table__row) {
  transition: all 0.3s ease;
  cursor: pointer;
}

.custom-table :deep(.el-table__row:hover > td) {
  background: linear-gradient(90deg, rgba(102, 126, 234, 0.05) 0%, rgba(118, 75, 162, 0.05) 100%) !important;
}

.custom-table :deep(.pending-row) {
  background: rgba(230, 162, 60, 0.03);
}

.custom-table :deep(td) {
  padding: 14px 0;
  font-size: 14px;
}

.task-no {
  display: flex;
  align-items: center;
  gap: 8px;
  color: #409EFF;
  font-weight: 500;
  font-family: 'Monaco', 'Consolas', monospace;
}

.station-info {
  display: flex;
  align-items: center;
  gap: 8px;
  color: #303133;
}

.fault-tag {
  border-radius: 6px;
  font-weight: 500;
}

.level-badge {
  display: inline-flex;
  align-items: center;
  gap: 6px;
  padding: 4px 10px;
  border-radius: 20px;
  font-weight: 600;
  font-size: 13px;
}

.level-dot {
  width: 8px;
  height: 8px;
  border-radius: 50%;
  animation: glow 2s ease-in-out infinite;
}

@keyframes glow {
  0%, 100% { opacity: 1; }
  50% { opacity: 0.5; }
}

.level-1 { background: #e8f5e9; color: #4caf50; }
.level-1 .level-dot { background: #4caf50; }
.level-2 { background: #e3f2fd; color: #2196f3; }
.level-2 .level-dot { background: #2196f3; }
.level-3 { background: #fff3e0; color: #ff9800; }
.level-3 .level-dot { background: #ff9800; }
.level-4 { background: #fce4ec; color: #e91e63; }
.level-4 .level-dot { background: #e91e63; }
.level-5 { background: #ffebee; color: #f44336; }
.level-5 .level-dot { background: #f44336; }

.fault-desc {
  max-width: 180px;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
  color: #606266;
}

.status-badge {
  display: inline-flex;
  align-items: center;
  gap: 6px;
  padding: 5px 12px;
  border-radius: 20px;
  font-size: 13px;
  font-weight: 500;
}

.status-dot {
  width: 8px;
  height: 8px;
  border-radius: 50%;
}

.status-badge.pending {
  background: #fef0e6;
  color: #e6a23c;
}
.status-badge.pending .status-dot { background: #e6a23c; }

.status-badge.dispatched {
  background: #e6f4ff;
  color: #409eff;
}
.status-badge.dispatched .status-dot { background: #409eff; }

.status-badge.processing {
  background: #f0e6ff;
  color: #722ed1;
}
.status-badge.processing .status-dot { background: #722ed1; }

.status-badge.completed {
  background: #e6fffb;
  color: #13c2c2;
}
.status-badge.completed .status-dot { background: #13c2c2; }

.assignee {
  display: flex;
  align-items: center;
  gap: 6px;
  color: #303133;
}

.no-assignee {
  color: #c0c4cc;
  font-style: italic;
}

.action-buttons {
  display: flex;
  gap: 4px;
}

.action-btn {
  padding: 6px 10px;
  font-size: 13px;
  border-radius: 8px;
  transition: all 0.2s ease;
}

.dispatch-btn {
  background: linear-gradient(135deg, #ff9a56 0%, #ff6b6b 100%);
  color: #fff;
  border: none;
}

.dispatch-btn:hover {
  transform: scale(1.05);
}

.pagination-wrapper {
  display: flex;
  justify-content: center;
  padding: 24px;
  border-top: 1px solid #f0f0f0;
}

.pagination-wrapper :deep(.el-pagination) {
  --el-pagination-button-bg-color: #f5f7fa;
}

.pagination-wrapper :deep(.el-pager li) {
  border-radius: 8px;
  margin: 0 4px;
}

.pagination-wrapper :deep(.el-pager li.is-active) {
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
}

.dialog-form {
  padding: 10px 0;
}

.dialog-form :deep(.el-form-item__label) {
  font-weight: 500;
  color: #303133;
}

.dialog-form :deep(.el-input__wrapper),
.dialog-form :deep(.el-textarea__inner),
.dialog-form :deep(.el-select .el-input__wrapper) {
  border-radius: 10px;
}

.dialog-footer {
  display: flex;
  justify-content: flex-end;
  gap: 12px;
}

.dialog-footer .el-button {
  border-radius: 10px;
  padding: 10px 24px;
}

.dispatch-header {
  display: flex;
  align-items: center;
  gap: 10px;
  padding: 16px 20px;
  background: linear-gradient(135deg, #f5f7fa 0%, #e8eaf6 100%);
  border-radius: 12px;
  margin-bottom: 20px;
  color: #667eea;
  font-weight: 500;
}

.dispatch-table :deep(.el-table__header-wrapper th) {
  background: #fafafa;
  font-weight: 600;
}

.employee-cell {
  display: flex;
  align-items: center;
  gap: 10px;
}

.employee-cell span {
  font-weight: 500;
}

.skills-tags {
  display: flex;
  gap: 6px;
  flex-wrap: wrap;
}

.score-cell {
  display: flex;
  align-items: center;
  gap: 8px;
  font-size: 13px;
}

.score-cell.distance {
  color: #409EFF;
}

.score-bar {
  width: 50px;
  height: 6px;
  background: #ebeef5;
  border-radius: 3px;
  overflow: hidden;
}

.score-fill {
  height: 100%;
  background: linear-gradient(90deg, #667eea 0%, #764ba2 100%);
  border-radius: 3px;
  transition: width 0.5s ease;
}

.total-score {
  font-size: 18px;
  font-weight: 700;
  border-radius: 8px;
  padding: 4px 12px;
  display: inline-block;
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

.assign-btn {
  border-radius: 20px;
  padding: 8px 16px;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  border: none;
  transition: all 0.3s ease;
}

.assign-btn:hover {
  transform: scale(1.05);
  box-shadow: 0 4px 16px rgba(102, 126, 234, 0.4);
}

:deep(.el-dialog) {
  border-radius: 20px;
  overflow: hidden;
}

:deep(.el-dialog__header) {
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  padding: 20px 24px;
  margin: 0;
  position: relative;
}

:deep(.el-dialog__title) {
  color: #fff;
  font-weight: 600;
  font-size: 18px;
}

:deep(.el-dialog__headerbtn) {
  top: 20px;
  right: 20px;
}

:deep(.el-dialog__headerbtn .el-dialog__close) {
  color: #fff;
  background: rgba(255,255,255,0.2);
  border-radius: 50%;
  width: 28px;
  height: 28px;
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 0;
  transition: all 0.3s ease;
}

:deep(.el-dialog__headerbtn .el-dialog__close:hover) {
  background: rgba(255,255,255,0.4);
  transform: rotate(90deg);
}

:deep(.el-dialog__body) {
  padding: 24px;
}

.dispatch-dialog :deep(.el-dialog__header) {
  background: linear-gradient(135deg, #ff9a56 0%, #ff6b6b 100%);
}
</style>
