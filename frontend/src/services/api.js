import axios from 'axios'

const api = axios.create({
  baseURL: import.meta.env.VITE_API_BASE_URL || '/api/v1',
  timeout: 45000,
  headers: {
    'Content-Type': 'application/json',
  },
})

api.interceptors.request.use((config) => {
  const token = localStorage.getItem('fa_token')
  if (token) {
    config.headers.Authorization = `Bearer ${token}`
  }
  return config
})

api.interceptors.response.use(
  (response) => response,
  (error) => {
    const status = error.response?.status
    const url = error.config?.url || ''
    if (
      status === 401 &&
      !url.includes('/auth/login') &&
      !url.includes('/auth/face-login') &&
      !url.includes('/attendances/check-')
    ) {
      localStorage.removeItem('fa_token')
      localStorage.removeItem('fa_user')
      if (window.location.pathname !== '/login') {
        window.location.href = '/login?expired=1'
      }
    }
    return Promise.reject(error)
  }
)

export function extractErrorMessage(err, fallback = 'Terjadi kesalahan. Silakan coba lagi.') {
  return (
    err?.response?.data?.error?.message ||
    err?.response?.data?.message ||
    err?.message ||
    fallback
  )
}

export default api
