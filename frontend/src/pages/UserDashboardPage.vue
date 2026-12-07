<template>
  <div class="space-y-6">
    <!-- Face Registration Required Banner -->
    <div
      v-if="data.user && !data.user.has_registered_face"
      class="flex flex-col items-start justify-between gap-4 rounded-2xl border border-amber-500/30 bg-amber-500/10 p-5 sm:flex-row sm:items-center"
    >
      <div class="flex items-start gap-3">
        <div class="flex h-10 w-10 shrink-0 items-center justify-center rounded-xl border border-amber-500/25 bg-amber-500/15 text-amber-600 dark:text-amber-400">
          <AlertTriangle class="h-5 w-5" />
        </div>
        <div>
          <h3 class="text-sm font-bold text-amber-900 dark:text-amber-300">Wajah Belum Terdaftar</h3>
          <p class="mt-0.5 text-xs text-amber-800/90 dark:text-amber-200/80">
            Daftarkan wajah Anda terlebih dahulu agar sistem dapat memverifikasi absensi biometrik Anda.
          </p>
        </div>
      </div>
      <RouterLink to="/face-registration" class="saas-btn-primary shrink-0">
        <UserPlus class="h-3.5 w-3.5" />
        <span>Daftar Wajah Sekarang</span>
      </RouterLink>
    </div>

    <!-- Double-Bezel Hero Welcome Card -->
    <div class="bezel-outer">
      <div class="bezel-inner relative flex flex-col justify-between gap-6 overflow-hidden p-6 md:flex-row md:items-center">
        <div class="pointer-events-none absolute -right-12 -top-12 h-48 w-48 rounded-full bg-[#2dd4bf]/[0.08] blur-3xl" />

        <div class="relative z-10">
          <span class="editorial-kicker">MEMBER WORKSPACE</span>
          <h2 class="mt-1.5 text-2xl font-extrabold tracking-tight text-zinc-900 dark:text-[#f5f5f4]">
            {{ data.user?.full_name || auth.user?.full_name }}
          </h2>
          <p class="mt-1 font-mono text-xs text-zinc-500 dark:text-[#a1a1aa]">
            NIM <span class="font-bold text-zinc-800 dark:text-[#f5f5f4]">{{ data.user?.nim || auth.user?.nim }}</span>
            <span v-if="data.user?.department"> &middot; {{ data.user.department }}</span>
          </p>

          <div class="mt-4 flex flex-wrap items-center gap-3">
            <div v-if="data.today_attendance" class="flex items-center gap-2.5 text-xs">
              <StatusBadge :status="data.today_attendance.status" />
              <span class="text-zinc-600 dark:text-[#a1a1aa]">
                Masuk <strong class="font-mono text-zinc-900 dark:text-[#f5f5f4]">{{ formatTime(data.today_attendance.check_in_time) }}</strong>
              </span>
              <span v-if="data.today_attendance.check_out_time" class="text-zinc-500 dark:text-[#71717a]">
                &middot; Pulang <strong class="font-mono text-zinc-900 dark:text-[#f5f5f4]">{{ formatTime(data.today_attendance.check_out_time) }}</strong>
              </span>
            </div>
            <div v-else class="flex items-center gap-2.5 text-xs text-zinc-500 dark:text-[#a1a1aa]">
              <StatusBadge status="unregistered" />
              <span>Anda belum melakukan absensi hari ini.</span>
            </div>
          </div>
        </div>

        <div class="relative z-10 flex flex-wrap gap-2.5">
          <RouterLink to="/attendance/camera" class="saas-btn-primary">
            <Camera class="h-3.5 w-3.5" />
            <span>{{ data.today_attendance ? 'Buka Kamera (Pulang)' : 'Absen Sekarang' }}</span>
          </RouterLink>
          <RouterLink to="/attendance/history" class="saas-btn-secondary">
            <ClipboardList class="h-3.5 w-3.5" />
            <span>Riwayat Saya</span>
          </RouterLink>
        </div>
      </div>
    </div>

    <!-- KPI Cards -->
    <div class="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-4">
      <StatCard
        label="Hadir Bulan Ini"
        :value="data.monthly_present"
        subtitle="Tepat waktu"
        :icon="CheckCircle2"
        tone="emerald"
      />
      <StatCard
        label="Terlambat Bulan Ini"
        :value="data.monthly_late"
        subtitle="Melewati batas jam masuk"
        :icon="Clock"
        tone="amber"
      />
      <StatCard
        label="Persentase Kehadiran"
        :value="`${data.monthly_rate_percent}%`"
        :subtitle="`${data.total_all_time} total absensi keseluruhan`"
        :icon="TrendingUp"
        tone="teal"
      />
      <StatCard
        label="Status Biometrik"
        :value="data.user?.has_registered_face ? 'Aktif' : 'Belum'"
        :subtitle="`${data.user?.face_sample_count || 0} sampel embedding 128-d`"
        :icon="ScanFace"
        :tone="data.user?.has_registered_face ? 'emerald' : 'amber'"
      />
    </div>

    <!-- Chart + Recent Attendance -->
    <div class="grid grid-cols-1 gap-6 lg:grid-cols-12">
      <div class="saas-card p-6 lg:col-span-7">
        <div class="mb-4">
          <span class="editorial-micro">14-DAY HISTORY</span>
          <h3 class="mt-0.5 text-base font-bold text-zinc-900 dark:text-[#f5f5f4]">Riwayat Kehadiran 14 Hari</h3>
        </div>
        <AttendanceTrendChart :series="data.monthly_series" />
      </div>

      <div class="saas-card overflow-hidden lg:col-span-5">
        <div class="flex items-center justify-between border-b border-zinc-200/80 px-6 py-4 dark:border-white/[0.06]">
          <h3 class="text-sm font-bold text-zinc-900 dark:text-[#f5f5f4]">Absensi Terbaru Anda</h3>
          <RouterLink to="/attendance/history" class="font-mono text-[11px] font-bold text-teal-600 hover:underline dark:text-[#2dd4bf]">
            Lihat Semua &rarr;
          </RouterLink>
        </div>
        <div class="divide-y divide-zinc-200/70 dark:divide-white/[0.05]">
          <div
            v-for="item in data.recent_attendances"
            :key="item.id"
            class="flex items-center justify-between px-6 py-3.5 transition-colors hover:bg-zinc-50/70 dark:hover:bg-white/[0.02]"
          >
            <div>
              <p class="text-xs font-semibold text-zinc-900 dark:text-[#f5f5f4]">{{ formatDate(item.attendance_date) }}</p>
              <p class="font-mono text-[11px] text-zinc-500 dark:text-[#a1a1aa]">
                In {{ formatTime(item.check_in_time) }}
                <span v-if="item.check_out_time"> &middot; Out {{ formatTime(item.check_out_time) }}</span>
              </p>
            </div>
            <div class="text-right">
              <StatusBadge :status="item.status" />
              <p class="mt-1 font-mono text-[10px] text-teal-600 dark:text-[#2dd4bf]">{{ item.confidence }}% match</p>
            </div>
          </div>
          <div v-if="!data.recent_attendances.length" class="px-6 py-10 text-center font-mono text-xs italic text-zinc-400 dark:text-[#71717a]">
            [Belum ada riwayat absensi]
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { onMounted, ref } from 'vue'
import { RouterLink } from 'vue-router'
import {
  AlertTriangle,
  Camera,
  CheckCircle2,
  ClipboardList,
  Clock,
  ScanFace,
  TrendingUp,
  UserPlus,
} from 'lucide-vue-next'
import StatCard from '@/components/ui/StatCard.vue'
import StatusBadge from '@/components/ui/StatusBadge.vue'
import AttendanceTrendChart from '@/components/charts/AttendanceTrendChart.vue'
import { dashboardService } from '@/services/endpoints'
import { useAuthStore } from '@/stores/auth'
import { useToastStore } from '@/stores/toast'
import { extractErrorMessage } from '@/services/api'
import { formatDate, formatTime } from '@/utils/format'

const auth = useAuthStore()
const toast = useToastStore()
const data = ref({
  user: null,
  today_attendance: null,
  monthly_present: 0,
  monthly_late: 0,
  monthly_total: 0,
  total_all_time: 0,
  monthly_rate_percent: 0,
  recent_attendances: [],
  monthly_series: [],
})

onMounted(async () => {
  try {
    const res = await dashboardService.user()
    data.value = res.data
    if (res.data?.user) {
      auth.setSession(auth.token, res.data.user)
    }
  } catch (err) {
    toast.error(extractErrorMessage(err, 'Gagal memuat dashboard pengguna'))
  }
})
</script>
