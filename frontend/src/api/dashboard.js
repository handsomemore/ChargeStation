import { get } from './request'

/** 大屏概览统计 */
export function getOverview() {
  return get('/api/dashboard/overview')
}

/** 任务状态分布 */
export function getTaskStatusDistribution() {
  return get('/api/dashboard/task-status-distribution')
}

/** 故障等级分布 */
export function getFaultLevelDistribution() {
  return get('/api/dashboard/fault-level-distribution')
}

/** 站点任务排行 */
export function getStationTaskRanking() {
  return get('/api/dashboard/station-task-ranking')
}

/** 近7天任务趋势 */
export function getTaskTrend() {
  return get('/api/dashboard/task-trend')
}
