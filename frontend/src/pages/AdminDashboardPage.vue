<template>
  <div class="space-y-6">
    <!-- Editorial Header Bar -->
    <div class="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
      <div>
        <span class="editorial-kicker">TELEMETRI KEHADIRAN</span>
        <h2 class="mt-1 text-2xl font-extrabold tracking-tight text-zinc-900 dark:text-[#f5f5f4]">
          Ringkasan Kehadiran Hari Ini
        </h2>
        <p class="mt-0.5 text-xs text-zinc-500 dark:text-[#a1a1aa] sm:text-sm">
          Pantau metrik biometrik, status kehadiran, dan aktivitas sistem secara real-time.
        </p>
      </div>
      <div class="flex flex-wrap items-center gap-2.5">
        <RouterLink to="/attendance/camera" class="saas-btn-primary">
          <Camera class="h-3.5 w-3.5" />
          <span>Buka Kamera Absensi</span>
        </RouterLink>
        <button type="button" class="saas-btn-secondary" :disabled="loading" @click="loadData">
          <RefreshCw class="h-3.5 w-3.5" :class="{ 'animate-spin': loading }" />
          <span>Refresh</span>
        </button>
      </div>
    </div>

    <!-- KPI Grid -->
    <div class="grid grid-cols-1 gap-4 sm:grid-cols-2 xl:grid-cols-5">
      <StatCard
        label="Total Pengguna"
        :value="stats.total_users"
        :subtitle="`${stats.registered_faces_count} wajah terdaftar`"
        :icon="Users"
        tone="teal"
      />
      <StatCard
        label="Absensi Hari Ini"
        :value="stats.today_total"
        :subtitle="`Tingkat hadir ${stats.attendance_rate_today}%`"
        :icon="CalendarCheck"
        tone="teal"
      />
      <StatCard
        label="Hadir Tepat Waktu"
        :value="stats.today_present"
        subtitle="Status Present"
        :icon="CheckCircle2"
        tone="emerald"
      />
      <StatCard
        label="Terlambat"
        :value="stats.today_late"
        subtitle="Status Late"
        :icon="Clock"
        tone="amber"
      />
      <StatCard
        label="Belum Absen"
        :value="stats.today_not_checked_in"
        :subtitle="`Dari ${stats.total_students} mahasiswa aktif`"
        :icon="UserX"
        tone="rose"
      />
    </div>

    <!-- Charts Row -->
    <div class="grid grid-cols-1 gap-6 lg:grid-cols-12">
      <div class="saas-card p-6 lg:col-span-8">
        <div class="mb-4 flex items-center justify-between gap-2">
          <div>
            <span class="editorial-micro">14-DAY TELEMETRY</span>
            <h3 class="mt-0.5 text-base font-bold text-zinc-900 dark:text-[#f5f5f4]">
              Statistik Kehadiran 14 Hari Terakhir
            </h3>
          </div>
          <RouterLink
            to="/admin/reports"
            class="font-mono text-[11px] font-bold text-teal-600 hover:underline dark:text-[#2dd4bf]"
          >
            Lihat Laporan &rarr;
          </RouterLink>
        </div>
        <AttendanceTrendChart :series="stats.daily_series" />
      </div>

      <div class="saas-card p-6 lg:col-span-4">
        <div class="mb-4">
          <span class="editorial-micro">TODAY RATIO</span>
          <h3 class="mt-0.5 text-base font-bold text-zinc-900 dark:text-[#f5f5f4]">Komposisi Hari Ini</h3>
        </div>
        <StatusDoughnutChart
          :present="stats.today_present"
          :late="stats.today_late"
          :not-checked-in="stats.today_not_checked_in"
          :rate="stats.attendance_rate_today"
        />
      </div>
    </div>

    <!-- Bottom Grid: Recent Attendances + Terminal-style Security Logs -->
    <div class="grid grid-cols-1 gap-6 lg:grid-cols-12">
      <div class="saas-card overflow-hidden lg:col-span-7">
        <div class="flex items-center justify-between border-b border-zinc-200/80 px-6 py-4 dark:border-white/[0.06]">
          <div>
            <h3 class="text-sm font-bold text-zinc-900 dark:text-[#f5f5f4]">Aktivitas Absensi Terbaru</h3>
            <p class="font-mono text-[10px] text-zinc-500 dark:text-[#71717a]">10 VERIFIKASI BIOMETRIK TERAKHIR</p>
          </div>
          <RouterLink
            to="/attendance/history"
            class="font-mono text-[11px] font-bold text-teal-600 hover:underline dark:text-[#2dd4bf]"
          >
            Semua Riwayat &rarr;
          </RouterLink>
        </div>

        <div class="overflow-x-auto">
          <table class="w-full text-left text-sm">
            <thead class="border-b border-zinc-200/80 bg-zinc-50/70 font-mono text-[10px] uppercase tracking-wider text-zinc-500 dark:border-white/[0.06] dark:bg-white/[0.02] dark:text-[#71717a]">
              <tr>
                <th class="px-6 py-3 font-semibold">Pengguna</th>
                <th class="px-4 py-3 font-semibold">Waktu</th>
                <th class="px-4 py-3 font-semibold">Confidence</th>
                <th class="px-6 py-3 font-semibold">Status</th>
              </tr>
            </thead>
            <tbody class="divide-y divide-zinc-200/70 dark:divide-white/[0.05]">
              <tr
                v-for="item in stats.recent_attendances"
                :key="item.id"
                class="transition-colors hover:bg-zinc-50/80 dark:hover:bg-white/[0.02]"
              >
                <td class="px-6 py-3.5">
                  <p class="text-xs font-semibold text-zinc-900 dark:text-[#f5f5f4]">{{ item.full_name }}</p>
                  <p class="font-mono text-[11px] text-zinc-500 dark:text-[#71717a]">{{ item.nim }}</p>
                </td>
                <td class="px-4 py-3.5 font-mono text-xs text-zinc-600 dark:text-[#a1a1aa]">
                  <div>{{ formatDate(item.attendance_date) }}</div>
                  <div class="text-zinc-400 dark:text-[#71717a]">{{ formatTime(item.check_in_time) }}</div>
                </td>
                <td class="px-4 py-3.5 font-mono text-xs">
                  <span class="font-bold text-teal-600 dark:text-[#2dd4bf]">{{ item.confidence }}%</span>
                  <span class="ml-1 text-zinc-400 dark:text-[#71717a]">(d={{ item.match_distance }})</span>
                </td>
                <td class="px-6 py-3.5">
                  <StatusBadge :status="item.status" />
                </td>
              </tr>
              <tr v-if="!stats.recent_attendances.length">
                <td colspan="4" class="px-6 py-10 text-center font-mono text-xs italic text-zinc-400 dark:text-[#71717a]">
                  [Belum ada aktivitas absensi tercatat]
                </td>
              </tr>
            </tbody>
          </table>
        </div>
      </div>

      <!-- Terminal-styled Security & Audit Feed matching bisindo_translator_web training_console.sh -->
      <div class="bezel-outer lg:col-span-5">
        <div class="flex h-full flex-col overflow-hidden rounded-[calc(1.75rem-0.5rem)] border border-zinc-200/80 bg-zinc-50 dark:border-white/[0.09] dark:bg-[#050505]">
          <div class="flex items-center justify-between border-b border-zinc-200/80 bg-zinc-100/80 px-4 py-3 dark:border-white/[0.06] dark:bg-black/60">
            <div class="flex items-center gap-1.5">
              <span class="h-2.5 w-2.5 rounded-full bg-red-400/80" />
              <span class="h-2.5 w-2.5 rounded-full bg-amber-400/80" />
              <span class="h-2.5 w-2.5 rounded-full bg-emerald-400/80" />
              <span class="ml-2 font-mono text-[10px] font-bold tracking-wider text-zinc-500 dark:text-[#a1a1aa]">
                security_audit.log
              </span>
            </div>
            <RouterLink
              to="/admin/settings"
              class="font-mono text-[10px] font-bold text-teal-600 hover:underline dark:text-[#2dd4bf]"
            >
              Audit Lengkap &rarr;
            </RouterLink>
          </div>

          <div class="flex-1 divide-y divide-zinc-200/70 dark:divide-white/[0.05]">
            <div
              v-for="log in stats.recent_logs"
              :key="log.id"
              class="animate-log-entry flex items-start justify-between gap-3 px-4 py-3"
            >
              <div class="min-w-0">
                <div class="flex items-center gap-2">
                  <span class="font-mono text-[11px] font-bold text-zinc-800 dark:text-[#f5f5f4]">
                    {{ log.action }}
                  </span>
                  <StatusBadge :status="log.status" />
                </div>
                <p class="mt-1 truncate text-xs text-zinc-500 dark:text-[#a1a1aa]">{{ log.details }}</p>
                <p class="mt-0.5 font-mono text-[10px] text-zinc-400 dark:text-[#71717a]">
                  {{ log.username }} &middot; {{ formatDateTime(log.created_at) }}
                </p>
              </div>
            </div>
            <div v-if="!stats.recent_logs.length" class="px-4 py-12 text-center font-mono text-xs italic text-zinc-400 dark:text-[#71717a]">
              [Menunggu aktivitas keamanan...]
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { onMounted, ref } from 'vue'
import { RouterLink } from 'vue-router'
import { CalendarCheck, Camera, CheckCircle2, Clock, RefreshCw, Users, UserX } from 'lucide-vue-next'
import StatCard from '@/components/ui/StatCard.vue'
import StatusBadge from '@/components/ui/StatusBadge.vue'
import AttendanceTrendChart from '@/components/charts/AttendanceTrendChart.vue'
import StatusDoughnutChart from '@/components/charts/StatusDoughnutChart.vue'
import { dashboardService } from '@/services/endpoints'
import { useToastStore } from '@/stores/toast'
import { extractErrorMessage } from '@/services/api'
import { formatDate, formatDateTime, formatTime } from '@/utils/format'

const toast = useToastStore()
const loading = ref(false)
const stats = ref({
  total_users: 0,
  total_students: 0,
  registered_faces_count: 0,
  today_total: 0,
  today_present: 0,
  today_late: 0,
  today_not_checked_in: 0,
  attendance_rate_today: 0,
  daily_series: [],
  recent_attendances: [],
  recent_logs: [],
})

async function loadData() {
  loading.value = true
  try {
    const res = await dashboardService.admin()
    stats.value = res.data
  } catch (err) {
    toast.error(extractErrorMessage(err, 'Gagal memuat dashboard admin'))
  } finally {
    loading.value = false
  }
}

onMounted(loadData)
</script>
