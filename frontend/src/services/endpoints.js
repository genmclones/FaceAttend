import api from './api'

export const authService = {
  login: (payload) => api.post('/auth/login', payload).then((r) => r.data),
  faceDetect: (image) => api.post('/auth/face-detect', { image }).then((r) => r.data),
  faceLogin: (payload) => api.post('/auth/face-login', payload).then((r) => r.data),
  register: (payload) => api.post('/auth/register', payload).then((r) => r.data),
  logout: () => api.post('/auth/logout').then((r) => r.data),
  me: () => api.get('/auth/me').then((r) => r.data),
  updateProfile: (payload) => api.put('/auth/profile', payload).then((r) => r.data),
  changePassword: (payload) => api.put('/auth/password', payload).then((r) => r.data),
}

export const dashboardService = {
  health: () => api.get('/health').then((r) => r.data),
  admin: () => api.get('/dashboard/admin').then((r) => r.data),
  user: () => api.get('/dashboard/user').then((r) => r.data),
}

export const userService = {
  list: (params) => api.get('/users', { params }).then((r) => r.data),
  getById: (id) => api.get(`/users/${id}`).then((r) => r.data),
  create: (payload) => api.post('/users', payload).then((r) => r.data),
  update: (id, payload) => api.put(`/users/${id}`, payload).then((r) => r.data),
  toggleStatus: (id) => api.patch(`/users/${id}/toggle-status`).then((r) => r.data),
  remove: (id) => api.delete(`/users/${id}`).then((r) => r.data),
  resetFaces: (id) => api.delete(`/users/${id}/faces`).then((r) => r.data),
  attendances: (id, params) => api.get(`/users/${id}/attendances`, { params }).then((r) => r.data),
}

export const faceService = {
  detect: (image) => api.post('/faces/detect', { image }).then((r) => r.data),
  register: (payload) => api.post('/faces/register', payload).then((r) => r.data),
  status: (userId) =>
    api.get('/faces/status', { params: userId ? { user_id: userId } : {} }).then((r) => r.data),
}

export const attendanceService = {
  checkIn: (payload) => api.post('/attendances/check-in', payload).then((r) => r.data),
  checkOut: (payload) => api.post('/attendances/check-out', payload).then((r) => r.data),
  list: (params) => api.get('/attendances', { params }).then((r) => r.data),
  monthlyReport: (year, month) =>
    api.get('/attendances/reports/monthly', { params: { year, month } }).then((r) => r.data),
  exportCSV: (params) =>
    api.get('/attendances/export/csv', { params, responseType: 'blob' }),
  exportExcel: (params) =>
    api.get('/attendances/export/excel', { params, responseType: 'blob' }),
}

export const settingService = {
  getPublic: () => api.get('/settings/public').then((r) => r.data),
  get: () => api.get('/settings').then((r) => r.data),
  update: (payload) => api.put('/settings', payload).then((r) => r.data),
  activityLogs: (params) => api.get('/activity-logs', { params }).then((r) => r.data),
}
