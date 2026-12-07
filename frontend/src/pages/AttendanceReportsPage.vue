<template>
  <div class="space-y-6">
    <!-- Header + Month/Year Picker -->
    <div class="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
      <div>
        <span class="editorial-kicker">MONTHLY ANALYTICS</span>
        <h2 class="mt-1 text-2xl font-extrabold tracking-tight text-zinc-900 dark:text-[#f5f5f4]">
          Laporan &amp; Rekap Bulanan
        </h2>
        <p class="mt-0.5 text-xs text-zinc-500 dark:text-[#a1a1aa] sm:text-sm">
          Analisis kehadiran bulanan seluruh mahasiswa beserta ekspor CSV dan Excel.
        </p>
      </div>

      <div class="flex flex-wrap items-center gap-2">
        <select v-model.number="selectedMonth" class="saas-input w-auto" @change="fetchReport">
          <option v-for="(name, idx) in months" :key="idx" :value="idx + 1">{{ name }}</option>
        </select>
        <select v-model.number="selectedYear" class="saas-input w-auto font-mono" @change="fetchReport">
          <option v-for="y in years" :key="y" :value="y">{{ y }}</option>
        </select>
        <button type="button" class="saas-btn-secondary" :disabled="exporting" @click="exportMonth('csv')">
          <Download class="h-3.5 w-3.5" />
          <span>CSV</span>
        </button>
        <button type="button" class="saas-btn-primary" :disabled="exporting" @click="exportMonth('excel')">
          <FileSpreadsheet class="h-3.5 w-3.5" />
          <span>Excel</span>
        </button>
      </div>
    </div>

    <!-- Summary KPIs -->
    <div class="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-4">
      <StatCard
        label="Rata-rata Kehadiran"
        :value="`${report.avg_rate_percent}%`"
        :subtitle="`${report.working_days} hari kerja pada ${report.month_label}`"
        :icon="TrendingUp"
        tone="teal"
      />
      <StatCard
        label="Total Check-In"
        :value="report.total_check_ins"
        :subtitle="`Dari ${report.total_students} mahasiswa aktif`"
        :icon="CalendarCheck"
        tone="teal"
      />
      <StatCard
        label="Hadir Tepat Waktu"
        :value="report.total_present"
        subtitle="Status Present"
        :icon="CheckCircle2"
        tone="emerald"
      />
      <StatCard
        label="Total Terlambat"
        :value="report.total_late"
        subtitle="Status Late"
        :icon="Clock"
        tone="amber"
      />
    </div>

    <!-- Daily Trend Chart -->
    <div class="saas-card p-6">
      <div class="mb-4">
        <span class="editorial-micro">DAILY DISTRIBUTION</span>
        <h3 class="mt-0.5 text-base font-bold text-zinc-900 dark:text-[#f5f5f4]">
          Grafik Harian &mdash; {{ report.month_label }}
        </h3>
      </div>
      <AttendanceTrendChart :series="report.daily_series" />
    </div>

    <!-- Per-Student Recap Table -->
    <div class="saas-card overflow-hidden">
      <div class="border-b border-zinc-200/80 px-6 py-4 dark:border-white/[0.06]">
        <h3 class="text-sm font-bold text-zinc-900 dark:text-[#f5f5f4]">Rekap Kehadiran per Pengguna</h3>
      </div>

      <div class="overflow-x-auto">
        <table class="w-full text-left text-sm">
          <thead class="border-b border-zinc-200/80 bg-zinc-50/80 font-mono text-[10px] uppercase tracking-wider text-zinc-500 dark:border-white/[0.06] dark:bg-white/[0.02] dark:text-[#71717a]">
            <tr>
              <th class="px-6 py-3.5 font-semibold">Pengguna</th>
              <th class="px-4 py-3.5 font-semibold">Hadir</th>
              <th class="px-4 py-3.5 font-semibold">Terlambat</th>
              <th class="px-4 py-3.5 font-semibold">Tidak Hadir</th>
              <th class="px-4 py-3.5 font-semibold">Avg Confidence</th>
              <th class="px-6 py-3.5 font-semibold">Tingkat Kehadiran</th>
            </tr>
          </thead>
          <tbody class="divide-y divide-zinc-200/70 dark:divide-white/[0.05]">
            <tr v-for="u in report.users" :key="u.user_id" class="transition-colors hover:bg-zinc-50/70 dark:hover:bg-white/[0.02]">
              <td class="px-6 py-3.5">
                <p class="font-semibold text-zinc-900 dark:text-[#f5f5f4]">{{ u.full_name }}</p>
                <p class="font-mono text-[11px] text-zinc-500 dark:text-[#71717a]">
                  {{ u.nim }} <span v-if="u.department">&middot; {{ u.department }}</span>
                </p>
              </td>
              <td class="px-4 py-3.5 font-mono text-xs font-bold text-teal-600 dark:text-[#2dd4bf]">
                {{ u.present_days }}
              </td>
              <td class="px-4 py-3.5 font-mono text-xs font-bold text-amber-600 dark:text-amber-400">
                {{ u.late_days }}
              </td>
              <td class="px-4 py-3.5 font-mono text-xs font-bold text-red-600 dark:text-red-400">
                {{ u.absent_days }}
              </td>
              <td class="px-4 py-3.5 font-mono text-xs text-zinc-600 dark:text-[#a1a1aa]">
                {{ u.avg_confidence ? `${u.avg_confidence}%` : '-' }}
              </td>
              <td class="px-6 py-3.5">
                <div class="flex items-center gap-3">
                  <div class="h-1.5 w-28 overflow-hidden rounded-full bg-zinc-200 dark:bg-white/[0.06]">
                    <div
                      class="h-full rounded-full transition-premium"
                      :class="u.attendance_rate >= 80 ? 'bg-[#2dd4bf]' : u.attendance_rate >= 50 ? 'bg-amber-400' : 'bg-red-500'"
                      :style="{ width: Math.min(100, u.attendance_rate) + '%' }"
                    />
                  </div>
                  <span class="font-mono text-xs font-bold text-zinc-800 dark:text-[#f5f5f4]">
                    {{ u.attendance_rate }}%
                  </span>
                </div>
              </td>
            </tr>
            <tr v-if="!loading && !report.users.length">
              <td colspan="6" class="px-6 py-10 text-center font-mono text-xs italic text-zinc-400 dark:text-[#71717a]">
                [Tidak ada mahasiswa aktif untuk periode ini]
              </td>
            </tr>
          </tbody>
        </table>
      </div>
    </div>
  </div>
</template>

<script setup>
import { computed, onMounted, ref } from 'vue'
import { CalendarCheck, CheckCircle2, Clock, Download, FileSpreadsheet, TrendingUp } from 'lucide-vue-next'
import StatCard from '@/components/ui/StatCard.vue'
import AttendanceTrendChart from '@/components/charts/AttendanceTrendChart.vue'
import { attendanceService } from '@/services/endpoints'
import { useToastStore } from '@/stores/toast'
import { extractErrorMessage } from '@/services/api'
import { triggerBlobDownload } from '@/utils/format'

const toast = useToastStore()
const now = new Date()
const selectedYear = ref(now.getFullYear())
const selectedMonth = ref(now.getMonth() + 1)
const loading = ref(false)
const exporting = ref(false)

const months = [
  'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
  'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
]
const years = computed(() => {
  const y = now.getFullYear()
  return [y - 2, y - 1, y, y + 1]
})

const report = ref({
  year: selectedYear.value,
  month: selectedMonth.value,
  month_label: '',
  working_days: 0,
  total_students: 0,
  total_check_ins: 0,
  total_present: 0,
  total_late: 0,
  avg_rate_percent: 0,
  daily_series: [],
  users: [],
})

async function fetchReport() {
  loading.value = true
  try {
    const res = await attendanceService.monthlyReport(selectedYear.value, selectedMonth.value)
    report.value = res.data
  } catch (err) {
    toast.error(extractErrorMessage(err, 'Gagal memuat laporan bulanan'))
  } finally {
    loading.value = false
  }
}

async function exportMonth(kind) {
  exporting.value = true
  try {
    const mStr = String(selectedMonth.value).padStart(2, '0')
    const lastDay = new Date(selectedYear.value, selectedMonth.value, 0).getDate()
    const params = {
      start_date: `${selectedYear.value}-${mStr}-01`,
      end_date: `${selectedYear.value}-${mStr}-${String(lastDay).padStart(2, '0')}`,
    }
    const response =
      kind === 'csv'
        ? await attendanceService.exportCSV(params)
        : await attendanceService.exportExcel(params)
    triggerBlobDownload(
      response,
      `rekap_${selectedYear.value}_${mStr}.${kind === 'csv' ? 'csv' : 'xlsx'}`
    )
    toast.success(`Laporan ${kind.toUpperCase()} berhasil diunduh.`)
  } catch (err) {
    toast.error(extractErrorMessage(err, 'Gagal mengunduh laporan'))
  } finally {
    exporting.value = false
  }
}

onMounted(fetchReport)
</script>
