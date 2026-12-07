import { createRouter, createWebHistory } from 'vue-router'
import { useAuthStore } from '@/stores/auth'

import AuthLayout from '@/layouts/AuthLayout.vue'
import AppLayout from '@/layouts/AppLayout.vue'

import LandingPage from '@/pages/LandingPage.vue'
import LoginPage from '@/pages/LoginPage.vue'
import RegisterPage from '@/pages/RegisterPage.vue'
import AdminDashboardPage from '@/pages/AdminDashboardPage.vue'
import UserDashboardPage from '@/pages/UserDashboardPage.vue'
import UserManagementPage from '@/pages/UserManagementPage.vue'
import FaceRegistrationPage from '@/pages/FaceRegistrationPage.vue'
import AttendanceCameraPage from '@/pages/AttendanceCameraPage.vue'
import AttendanceHistoryPage from '@/pages/AttendanceHistoryPage.vue'
import AttendanceReportsPage from '@/pages/AttendanceReportsPage.vue'
import ProfilePage from '@/pages/ProfilePage.vue'
import SettingsPage from '@/pages/SettingsPage.vue'

const routes = [
  {
    path: '/',
    name: 'home',
    component: LandingPage,
    meta: { title: 'Beranda' },
  },
  {
    path: '/',
    component: AuthLayout,
    meta: { guestOnly: true },
    children: [
      { path: 'login', name: 'login', component: LoginPage, meta: { title: 'Masuk' } },
      { path: 'register', name: 'register', component: RegisterPage, meta: { title: 'Daftar Akun' } },
    ],
  },
  {
    path: '/',
    component: AppLayout,
    meta: { requiresAuth: true },
    children: [
      {
        path: 'admin/dashboard',
        name: 'admin-dashboard',
        component: AdminDashboardPage,
        meta: { title: 'Admin Dashboard', roles: ['admin'] },
      },
      {
        path: 'dashboard',
        name: 'user-dashboard',
        component: UserDashboardPage,
        meta: { title: 'Dashboard', roles: ['admin', 'student'] },
      },
      {
        path: 'admin/users',
        name: 'user-management',
        component: UserManagementPage,
        meta: { title: 'Manajemen Pengguna', roles: ['admin'] },
      },
      {
        path: 'face-registration',
        name: 'face-registration',
        component: FaceRegistrationPage,
        meta: { title: 'Registrasi Wajah', roles: ['admin', 'student'] },
      },
      {
        path: 'attendance/camera',
        name: 'attendance-camera',
        component: AttendanceCameraPage,
        meta: { title: 'Kamera Absensi', roles: ['admin', 'student'] },
      },
      {
        path: 'attendance/history',
        name: 'attendance-history',
        component: AttendanceHistoryPage,
        meta: { title: 'Riwayat Absensi', roles: ['admin', 'student'] },
      },
      {
        path: 'admin/reports',
        name: 'attendance-reports',
        component: AttendanceReportsPage,
        meta: { title: 'Laporan & Rekap Bulanan', roles: ['admin'] },
      },
      {
        path: 'profile',
        name: 'profile',
        component: ProfilePage,
        meta: { title: 'Profil Saya', roles: ['admin', 'student'] },
      },
      {
        path: 'admin/settings',
        name: 'settings',
        component: SettingsPage,
        meta: { title: 'Pengaturan Sistem', roles: ['admin'] },
      },
    ],
  },
  {
    path: '/:pathMatch(.*)*',
    redirect: '/',
  },
]

const router = createRouter({
  history: createWebHistory(),
  routes,
})

router.beforeEach(async (to) => {
  const auth = useAuthStore()

  if (auth.token && !auth.initialized) {
    await auth.fetchMe()
  }

  if (to.meta.title) {
    document.title = `${to.meta.title} — FaceAttend Pro`
  }

  if (to.matched.some((r) => r.meta.requiresAuth) && !auth.isAuthenticated) {
    return { name: 'login', query: { redirect: to.fullPath } }
  }

  if (to.matched.some((r) => r.meta.guestOnly) && auth.isAuthenticated) {
    return auth.isAdmin ? { name: 'admin-dashboard' } : { name: 'user-dashboard' }
  }

  const allowedRoles = to.meta.roles
  if (allowedRoles && !allowedRoles.includes(auth.user?.role)) {
    return auth.isAdmin ? { name: 'admin-dashboard' } : { name: 'user-dashboard' }
  }

  return true
})

export default router
