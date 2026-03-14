import { createRouter, createWebHistory } from 'vue-router'

const routes = [
  { path: '/', redirect: '/tasks' },
  { path: '/tasks', name: 'Tasks', component: () => import('../views/TaskList.vue') },
  { path: '/dispatch', name: 'Dispatch', component: () => import('../views/Dispatch.vue') },
  { path: '/dashboard', name: 'Dashboard', component: () => import('../views/Dashboard.vue') }
]

const router = createRouter({
  history: createWebHistory(),
  routes
})

export default router
