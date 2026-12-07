<template>
  <div class="min-h-screen bg-[#f8faf9] dark:bg-[#050505]">
    <div
      v-if="mobileMenuOpen"
      class="fixed inset-0 z-40 bg-black/75 backdrop-blur-xs lg:hidden"
      @click="mobileMenuOpen = false"
    />

    <!-- Editorial Obsidian Sidebar -->
    <aside
      :class="[
        'fixed inset-y-0 left-0 z-50 flex w-64 flex-col border-r border-zinc-200/80 bg-white/95 backdrop-blur-xl transition-transform duration-300 dark:border-white/[0.06] dark:bg-[#0a0a0a]/95 lg:translate-x-0',
        mobileMenuOpen ? 'translate-x-0' : '-translate-x-full',
      ]"
    >
      <div class="flex h-16 items-center justify-between border-b border-zinc-200/80 px-4 dark:border-white/[0.06]">
        <RouterLink
          :to="auth.isAdmin ? '/admin/dashboard' : '/dashboard'"
          class="flex items-center gap-2.5 rounded-full border border-zinc-200/80 bg-zinc-50 px-3 py-1.5 transition-premium hover:border-teal-500/30 dark:border-white/10 dark:bg-white/[0.04] dark:hover:border-[#2dd4bf]/30"
        >
          <div class="flex h-6 w-6 items-center justify-center rounded-full bg-teal-600/15 text-teal-600 dark:bg-[#2dd4bf]/15 dark:text-[#2dd4bf]">
            <ScanFace class="h-3.5 w-3.5" />
          </div>
          <div class="flex items-baseline gap-1.5">
            <span class="text-xs font-black uppercase tracking-tighter text-zinc-900 dark:text-[#f5f5f4]">FACEATTEND</span>
            <span class="font-mono text-[9px] font-bold uppercase tracking-widest text-teal-600 dark:text-[#2dd4bf]">PRO</span>
          </div>
        </RouterLink>

        <button
          type="button"
          class="rounded-full p-1.5 text-zinc-500 hover:bg-zinc-100 dark:text-[#a1a1aa] dark:hover:bg-white/[0.06] lg:hidden"
          @click="mobileMenuOpen = false"
        >
          <X class="h-4 w-4" />
        </button>
      </div>

      <nav class="flex-1 space-y-6 overflow-y-auto px-3 py-5">
        <div v-for="group in navGroups" :key="group.label">
          <p class="mb-2.5 px-3 font-mono text-[9px] font-bold uppercase tracking-[0.22em] text-zinc-400 dark:text-[#71717a]">
            {{ group.label }}
          </p>
          <div class="space-y-1">
            <RouterLink
              v-for="item in group.items"
              :key="item.to"
              :to="item.to"
              class="group flex items-center gap-3 rounded-xl border px-3 py-2.5 text-xs font-semibold transition-all duration-200"
              :class="
                isActive(item.to)
                  ? 'border-teal-500/30 bg-teal-500/10 text-teal-700 shadow-xs dark:border-[#2dd4bf]/25 dark:bg-[#2dd4bf]/10 dark:text-[#2dd4bf]'
                  : 'border-transparent text-zinc-600 hover:bg-zinc-100/80 hover:text-zinc-900 dark:text-[#a1a1aa] dark:hover:bg-white/[0.04] dark:hover:text-[#f5f5f4]'
              "
              @click="mobileMenuOpen = false"
            >
              <component
                :is="item.icon"
                class="h-4 w-4 shrink-0 transition-colors"
                :class="
                  isActive(item.to)
                    ? 'text-teal-600 dark:text-[#2dd4bf]'
                    : 'text-zinc-400 group-hover:text-zinc-700 dark:text-[#71717a] dark:group-hover:text-[#f5f5f4]'
                "
              />
              <span class="truncate">{{ item.label }}</span>
              <span
                v-if="item.badge"
                class="ml-auto rounded-full border border-amber-500/25 bg-amber-500/10 px-2 py-0.5 font-mono text-[9px] font-bold uppercase tracking-wider text-amber-600 dark:text-amber-400"
              >
                {{ item.badge }}
              </span>
            </RouterLink>
          </div>
        </div>
      </nav>

      <div class="border-t border-zinc-200/80 p-3 dark:border-white/[0.06]">
        <div
          class="mb-2.5 flex items-center justify-between rounded-xl border border-zinc-200/80 bg-zinc-50 px-3 py-2.5 dark:border-white/[0.06] dark:bg-[#111110]"
        >
          <div class="flex items-center gap-2">
            <span
              class="h-2 w-2 rounded-full"
              :class="
                healthState === 'ok'
                  ? 'bg-[#2dd4bf] animate-pulse shadow-[0_0_8px_rgba(45,212,191,0.75)]'
                  : healthState === 'degraded'
                    ? 'bg-amber-400'
                    : 'bg-zinc-500 animate-pulse'
              "
            />
            <span class="font-mono text-[10px] font-bold uppercase tracking-wider text-zinc-600 dark:text-[#a1a1aa]">
              AI Face Engine
            </span>
          </div>
          <span
            class="font-mono text-[10px] font-bold uppercase"
            :class="healthState === 'ok' ? 'text-teal-600 dark:text-[#2dd4bf]' : 'text-amber-600 dark:text-amber-400'"
          >
            {{ healthState === 'ok' ? 'Online' : healthState === 'degraded' ? 'Degraded' : '...' }}
          </span>
        </div>

        <button
          type="button"
          class="flex w-full cursor-pointer items-center gap-2.5 rounded-xl border border-transparent px-3 py-2 text-left text-xs font-semibold text-red-600 transition-all hover:border-red-500/20 hover:bg-red-500/10 dark:text-red-400"
          @click="handleLogout"
        >
          <LogOut class="h-4 w-4" />
          <span>Keluar Sesi</span>
        </button>
      </div>
    </aside>

    <!-- Main Shell -->
    <div class="flex min-h-screen flex-col lg:pl-64">
      <header
        class="sticky top-0 z-30 flex h-16 items-center justify-between border-b border-zinc-200/80 bg-white/80 px-4 backdrop-blur-xl dark:border-white/[0.06] dark:bg-[#050505]/80 sm:px-6"
      >
        <div class="flex items-center gap-3 min-w-0">
          <button
            type="button"
            class="rounded-full border border-zinc-200 p-2 text-zinc-600 hover:bg-zinc-100 dark:border-white/10 dark:bg-white/[0.04] dark:text-[#a1a1aa] dark:hover:text-[#f5f5f4] lg:hidden"
            @click="mobileMenuOpen = true"
          >
            <Menu class="h-4 w-4" />
          </button>
          <div class="flex items-center gap-2.5 min-w-0">
            <span class="hidden h-2 w-2 rounded-full bg-[#2dd4bf] sm:inline-block" />
            <h1 class="truncate text-sm font-extrabold tracking-tight text-zinc-900 dark:text-[#f5f5f4] sm:text-base">
              {{ route.meta.title || 'FaceAttend Pro' }}
            </h1>
            <span
              class="hidden rounded-full border border-zinc-200 bg-zinc-100 px-2.5 py-0.5 font-mono text-[9px] font-bold uppercase tracking-widest text-zinc-500 dark:border-white/10 dark:bg-white/[0.04] dark:text-[#71717a] md:inline-block"
            >
              {{ auth.isAdmin ? 'Admin Console' : 'Member Workspace' }}
            </span>
          </div>
        </div>

        <div class="flex items-center gap-2 sm:gap-2.5">
          <button
            type="button"
            class="flex h-9 w-9 cursor-pointer items-center justify-center rounded-full border border-zinc-200/90 bg-white text-zinc-600 transition-premium hover:border-teal-500/40 hover:text-teal-600 dark:border-white/10 dark:bg-white/[0.04] dark:text-[#a1a1aa] dark:hover:border-[#2dd4bf]/40 dark:hover:text-[#2dd4bf]"
            :title="theme.isDark ? 'Beralih ke Mode Terang' : 'Beralih ke Mode Gelap'"
            @click="theme.toggle()"
          >
            <Sun v-if="theme.isDark" class="h-4 w-4" />
            <Moon v-else class="h-4 w-4" />
          </button>

          <RouterLink
            to="/profile"
            class="flex items-center gap-2.5 rounded-full border border-zinc-200/90 bg-white py-1 pl-1.5 pr-3.5 transition-premium hover:border-teal-500/40 dark:border-white/10 dark:bg-white/[0.04] dark:hover:border-[#2dd4bf]/30 dark:hover:bg-white/[0.07]"
          >
            <div
              class="flex h-7 w-7 items-center justify-center rounded-full bg-teal-600 font-mono text-[11px] font-black text-white dark:bg-[#2dd4bf] dark:text-[#050505]"
            >
              {{ initials }}
            </div>
            <div class="hidden text-left sm:block">
              <p class="max-w-[130px] truncate text-xs font-bold leading-tight text-zinc-900 dark:text-[#f5f5f4]">
                {{ auth.user?.full_name || auth.user?.username }}
              </p>
              <p class="font-mono text-[9px] uppercase tracking-wider text-zinc-500 dark:text-[#71717a]">
                {{ auth.user?.role }} &middot; {{ auth.user?.nim }}
              </p>
            </div>
          </RouterLink>
        </div>
      </header>

      <main class="flex-1 p-4 sm:p-6 lg:p-8">
        <div class="mx-auto max-w-7xl animate-fade-up">
          <RouterView />
        </div>
      </main>

      <footer
        class="border-t border-zinc-200/70 px-6 py-4 text-center font-mono text-[10px] tracking-wider text-zinc-400 dark:border-white/[0.05] dark:text-[#71717a]"
      >
        FACEATTEND PRO &mdash; REAL-TIME FACE RECOGNITION ATTENDANCE SYSTEM
      </footer>
    </div>
  </div>
</template>

<script setup>
import { computed, onMounted, ref } from 'vue'
import { RouterLink, RouterView, useRoute, useRouter } from 'vue-router'
import {
  BarChart3,
  Camera,
  ClipboardList,
  LayoutDashboard,
  LogOut,
  Menu,
  Moon,
  ScanFace,
  Settings,
  Sun,
  UserCircle,
  UserPlus,
  Users,
  X,
} from 'lucide-vue-next'
import { useAuthStore } from '@/stores/auth'
import { useThemeStore } from '@/stores/theme'
import { useToastStore } from '@/stores/toast'
import { dashboardService } from '@/services/endpoints'

const route = useRoute()
const router = useRouter()
const auth = useAuthStore()
const theme = useThemeStore()
const toast = useToastStore()

const mobileMenuOpen = ref(false)
const healthState = ref('checking')

const initials = computed(() => {
  const name = auth.user?.full_name || auth.user?.username || 'U'
  return name
    .split(' ')
    .slice(0, 2)
    .map((s) => s[0])
    .join('')
    .toUpperCase()
})

const navGroups = computed(() => {
  if (auth.isAdmin) {
    return [
      {
        label: 'Workspace',
        items: [
          { label: 'Admin Dashboard', to: '/admin/dashboard', icon: LayoutDashboard },
          { label: 'Kamera Absensi', to: '/attendance/camera', icon: Camera },
          { label: 'Registrasi Wajah', to: '/face-registration', icon: UserPlus },
        ],
      },
      {
        label: 'Manajemen & Laporan',
        items: [
          { label: 'Manajemen Pengguna', to: '/admin/users', icon: Users },
          { label: 'Riwayat Absensi', to: '/attendance/history', icon: ClipboardList },
          { label: 'Laporan Bulanan', to: '/admin/reports', icon: BarChart3 },
        ],
      },
      {
        label: 'Sistem & Akun',
        items: [
          { label: 'Pengaturan', to: '/admin/settings', icon: Settings },
          { label: 'Profil Saya', to: '/profile', icon: UserCircle },
        ],
      },
    ]
  }

  return [
    {
      label: 'Absensi',
      items: [
        { label: 'Dashboard', to: '/dashboard', icon: LayoutDashboard },
        { label: 'Kamera Absensi', to: '/attendance/camera', icon: Camera },
        {
          label: 'Registrasi Wajah',
          to: '/face-registration',
          icon: UserPlus,
          badge: auth.user?.has_registered_face ? '' : 'Wajib',
        },
        { label: 'Riwayat Absensi', to: '/attendance/history', icon: ClipboardList },
      ],
    },
    {
      label: 'Akun',
      items: [{ label: 'Profil Saya', to: '/profile', icon: UserCircle }],
    },
  ]
})

function isActive(path) {
  return route.path === path
}

async function handleLogout() {
  await auth.logout()
  toast.info('Anda telah keluar dari sistem.', 'Logout')
  router.push('/login')
}

onMounted(async () => {
  try {
    const res = await dashboardService.health()
    healthState.value = res?.data?.face_service === 'ok' ? 'ok' : 'degraded'
  } catch {
    healthState.value = 'degraded'
  }
})
</script>
