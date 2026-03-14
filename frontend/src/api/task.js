import { get, post, put, del } from './request'

export function listTasks(params) {
  return get('/api/maintenance/tasks', params)
}

/** 别名，供 TaskList 等使用 */
export function getTaskList(params) {
  return listTasks(params)
}

export function getTask(id) {
  return get(`/api/maintenance/tasks/${id}`)
}

export function createTask(data) {
  return post('/api/maintenance/tasks', data)
}

export function updateTask(id, data) {
  return put(`/api/maintenance/tasks/${id}`, data)
}

export function deleteTask(id) {
  return del(`/api/maintenance/tasks/${id}`)
}

export function refreshTaskCache() {
  return post('/api/maintenance/tasks/cache/refresh')
}
