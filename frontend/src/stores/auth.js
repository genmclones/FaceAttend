import { defineStore } from 'pinia'
import { computed, ref } from 'vue'
import { authService } from '@/services/endpoints'

export const useAuthStore = defineStore('auth', () => {
  const token = ref(localStorage.getItem('fa_token') || '')
  const user = ref(JSON.parse(localStorage.getItem('fa_user') || 'null'))
  const loading = ref(false)
  const initialized = ref(false)

  const isAuthenticated = computed(() => Boolean(token.value && user.value))
  const isAdmin = computed(() => user.value?.role === 'admin')
  const isStudent = computed(() => user.value?.role === 'student')

  function setSession(newToken, newUser) {
    token.value = newToken
    user.value = newUser
    localStorage.setItem('fa_token', newToken)
    localStorage.setItem('fa_user', JSON.stringify(newUser))
  }

  function clearSession() {
    token.value = ''
    user.value = null
    localStorage.removeItem('fa_token')
    localStorage.removeItem('fa_user')
  }

  async function login(username, password) {
    loading.value = true
    try {
      const res = await authService.login({ username, password })
      setSession(res.data.token, res.data.user)
      initialized.value = true
      return res.data
    } finally {
      loading.value = false
    }
  }

  async function loginWithFace(payload) {
    loading.value = true
    try {
      const res = await authService.faceLogin(payload)
      setSession(res.data.token, res.data.user)
      initialized.value = true
      return res.data
    } finally {
      loading.value = false
    }
  }

  async function register(payload) {
    loading.value = true
    try {
      return await authService.register(payload)
    } finally {
      loading.value = false
    }
  }

  async function fetchMe() {
    if (!token.value) {
      initialized.value = true
      return null
    }
    try {
      const res = await authService.me()
      user.value = res.data
      localStorage.setItem('fa_user', JSON.stringify(res.data))
      initialized.value = true
      return res.data
    } catch {
      clearSession()
      initialized.value = true
      return null
    }
  }

  async function logout() {
    try {
      if (token.value) {
        await authService.logout()
      }
    } catch {
      // Ignore network errors during logout cleanup
    } finally {
      clearSession()
    }
  }

  return {
    token,
    user,
    loading,
    initialized,
    isAuthenticated,
    isAdmin,
    isStudent,
    setSession,
    clearSession,
    login,
    loginWithFace,
    register,
    fetchMe,
    logout,
  }
})
