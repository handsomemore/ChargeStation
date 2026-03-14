import { get, post } from './request'

export function smartDispatch(taskId) {
  return post(`/api/maintenance/dispatch/smart/${taskId}`)
}

/** 智能派单推荐（别名） */
export function recommendEmployees(taskId) {
  return smartDispatch(taskId)
}

/** 别名，供 Dispatch.vue 使用 */
export function getRecommend(taskId) {
  return smartDispatch(taskId)
}

export function assignTask(taskId, employeeId) {
  return post(`/api/maintenance/dispatch/assign?taskId=${taskId}&employeeId=${employeeId}`, {})
}

export function getAllEmployees() {
  return get('/api/maintenance/employees')
}
