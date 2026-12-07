<template>
  <div class="space-y-6">
    <!-- Header -->
    <div class="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
      <div>
        <span class="editorial-kicker">ATTENDANCE LEDGER</span>
        <h2 class="mt-1 text-2xl font-extrabold tracking-tight text-zinc-900 dark:text-[#f5f5f4]">
          Riwayat Absensi
        </h2>
        <p class="mt-0.5 text-xs text-zinc-500 dark:text-[#a1a1aa] sm:text-sm">
          {{ auth.isAdmin ? 'Data kehadiran seluruh pengguna dengan filter & ekspor laporan.' : 'Riwayat kehadiran pribadi Anda.' }}
        </p>
      </div>
      <div class="flex flex-wrap items-center gap-2">
        <button type="button" class="saas-btn-secondary" :disabled="exporting" @click="handleExport('csv')">
          <Download class="h-3.5 w-3.5" />
          <span>Export CSV</span>
        </button>
        <button type="button" class="saas-btn-primary" :disabled="exporting" @click="handleExport('excel')">
          <FileSpreadsheet class="h-3.5 w-3.5" />
          <span>Export Excel</span>
        </button>
      </div>
    </div>

    <!-- Filter Card -->
    <div class="saas-card p-4">
      <div class="grid grid-cols-1 gap-3 sm:grid-cols-2 lg:grid-cols-12">
        <div v-if="auth.isAdmin" class="relative self-start lg:col-span-4">
          <Search class="pointer-events-none absolute left-3.5 top-1/2 h-4 w-4 -translate-y-1/2 text-zinc-400 dark:text-[#71717a]" />
          <input
            v-model="filters.search"
            type="text"
            placeholder="Cari nama, NIM, departemen..."
            class="saas-input pl-10"
            @input="debouncedFetch"
          />
        </div>
        <div class="lg:col-span-3">
          <input v-model="filters.start_date" type="date" class="saas-input font-mono" @change="fetchRows(1)" />
        </div>
        <div class="lg:col-span-3">
          <input v-model="filters.end_date" type="date" class="saas-input font-mono" @change="fetchRows(1)" />
        </div>
        <div :class="auth.isAdmin ? 'lg:col-span-2' : 'lg:col-span-6'">
          <select v-model="filters.status" class="saas-input" @change="fetchRows(1)">
            <option value="">Semua Status</option>
            <option value="present">Hadir</option>
            <option value="late">Terlambat</option>
            <option value="absent">Tidak Hadir</option>
            <option value="excused">Izin</option>
          </select>
        </div>
      </div>
    </div>

    <!-- Table -->
    <div class="saas-card overflow-hidden">
      <div class="overflow-x-auto">
        <table class="w-full text-left text-sm">
          <thead class="border-b border-zinc-200/80 bg-zinc-50/80 font-mono text-[10px] uppercase tracking-wider text-zinc-500 dark:border-white/[0.06] dark:bg-white/[0.02] dark:text-[#71717a]">
            <tr>
              <th class="px-6 py-3.5 font-semibold">Pengguna</th>
              <th class="px-4 py-3.5 font-semibold">Tanggal</th>
              <th class="px-4 py-3.5 font-semibold">Masuk / Pulang</th>
              <th class="px-4 py-3.5 font-semibold">Biometrik</th>
              <th class="px-4 py-3.5 font-semibold">Status</th>
              <th class="px-6 py-3.5 text-right font-semibold">Detail</th>
            </tr>
          </thead>
          <tbody class="divide-y divide-zinc-200/70 dark:divide-white/[0.05]">
            <tr
              v-for="row in rows"
              :key="row.id"
              class="transition-colors hover:bg-zinc-50/70 dark:hover:bg-white/[0.02]"
            >
              <td class="px-6 py-3.5">
                <p class="font-semibold text-zinc-900 dark:text-[#f5f5f4]">{{ row.full_name }}</p>
                <p class="font-mono text-[11px] text-zinc-500 dark:text-[#71717a]">{{ row.nim }}</p>
              </td>
              <td class="px-4 py-3.5 font-mono text-xs text-zinc-700 dark:text-[#a1a1aa]">
                {{ formatDate(row.attendance_date) }}
              </td>
              <td class="px-4 py-3.5 font-mono text-xs">
                <span class="font-bold text-zinc-900 dark:text-[#f5f5f4]">{{ formatTime(row.check_in_time) }}</span>
                <span class="mx-1 text-zinc-400">/</span>
                <span class="text-zinc-500 dark:text-[#71717a]">{{ row.check_out_time ? formatTime(row.check_out_time) : '-' }}</span>
              </td>
              <td class="px-4 py-3.5 font-mono text-xs">
                <span class="font-bold text-teal-600 dark:text-[#2dd4bf]">{{ row.confidence }}%</span>
                <span class="ml-1 text-zinc-400 dark:text-[#71717a]">(d={{ row.match_distance }})</span>
              </td>
              <td class="px-4 py-3.5">
                <StatusBadge :status="row.status" />
              </td>
              <td class="px-6 py-3.5 text-right">
                <button
                  type="button"
                  class="cursor-pointer rounded-full border border-teal-500/20 bg-teal-500/5 px-3 py-1 font-mono text-[10px] font-bold uppercase text-teal-700 transition hover:bg-teal-500/15 dark:border-[#2dd4bf]/20 dark:bg-[#2dd4bf]/10 dark:text-[#2dd4bf] dark:hover:bg-[#2dd4bf]/20"
                  @click="selectedRow = row"
                >
                  Rincian
                </button>
              </td>
            </tr>
            <tr v-if="!loading && !rows.length">
              <td colspan="6" class="px-6 py-12 text-center font-mono text-xs italic text-zinc-400 dark:text-[#71717a]">
                [Belum ada data absensi sesuai filter]
              </td>
            </tr>
          </tbody>
        </table>
      </div>

      <div
        v-if="meta.total > 0"
        class="flex items-center justify-between border-t border-zinc-200/80 px-6 py-3.5 text-xs text-zinc-500 dark:border-white/[0.06] dark:text-[#a1a1aa]"
      >
        <span class="font-mono text-[11px]">Total {{ meta.total }} catatan absensi</span>
        <div class="flex items-center gap-2">
          <button
            type="button"
            class="saas-btn-secondary px-3 py-1.5 text-[11px]"
            :disabled="meta.page <= 1"
            @click="fetchRows(meta.page - 1)"
          >
            Sebelumnya
          </button>
          <span class="font-mono text-[11px]">Hal {{ meta.page }} / {{ Math.max(1, meta.total_pages) }}</span>
          <button
            type="button"
            class="saas-btn-secondary px-3 py-1.5 text-[11px]"
            :disabled="meta.page >= meta.total_pages"
            @click="fetchRows(meta.page + 1)"
          >
            Berikutnya
          </button>
        </div>
      </div>
    </div>

    <!-- Detail Modal -->
    <ModalDialog
      :open="Boolean(selectedRow)"
      title="Detail Verifikasi Absensi"
      :subtitle="selectedRow ? `${selectedRow.full_name} (${selectedRow.nim})` : ''"
      size="sm"
      @close="selectedRow = null"
    >
      <dl v-if="selectedRow" class="space-y-2.5 text-xs">
        <div class="editorial-well flex justify-between px-3.5 py-2.5">
          <dt class="text-zinc-500 dark:text-[#71717a]">Tanggal</dt>
          <dd class="font-mono font-bold text-zinc-900 dark:text-[#f5f5f4]">{{ formatDate(selectedRow.attendance_date) }}</dd>
        </div>
        <div class="editorial-well flex justify-between px-3.5 py-2.5">
          <dt class="text-zinc-500 dark:text-[#71717a]">Waktu Masuk</dt>
          <dd class="font-mono font-bold text-zinc-900 dark:text-[#f5f5f4]">{{ formatTime(selectedRow.check_in_time) }}</dd>
        </div>
        <div class="editorial-well flex justify-between px-3.5 py-2.5">
          <dt class="text-zinc-500 dark:text-[#71717a]">Waktu Pulang</dt>
          <dd class="font-mono font-bold text-zinc-900 dark:text-[#f5f5f4]">
            {{ selectedRow.check_out_time ? formatTime(selectedRow.check_out_time) : 'Belum absen pulang' }}
          </dd>
        </div>
        <div class="editorial-well flex items-center justify-between px-3.5 py-2.5">
          <dt class="text-zinc-500 dark:text-[#71717a]">Status</dt>
          <dd><StatusBadge :status="selectedRow.status" /></dd>
        </div>
        <div class="editorial-well flex justify-between px-3.5 py-2.5">
          <dt class="text-zinc-500 dark:text-[#71717a]">Euclidean Distance</dt>
          <dd class="font-mono font-bold text-zinc-900 dark:text-[#f5f5f4]">{{ selectedRow.match_distance }}</dd>
        </div>
        <div class="editorial-well flex justify-between px-3.5 py-2.5">
          <dt class="text-zinc-500 dark:text-[#71717a]">Confidence</dt>
          <dd class="font-mono font-bold text-teal-600 dark:text-[#2dd4bf]">{{ selectedRow.confidence }}%</dd>
        </div>
        <div class="editorial-well flex justify-between px-3.5 py-2.5">
          <dt class="text-zinc-500 dark:text-[#71717a]">Liveness Check</dt>
          <dd class="font-mono font-bold text-zinc-900 dark:text-[#f5f5f4]">
            {{ selectedRow.liveness_passed ? `Lolos (${Math.round(selectedRow.liveness_score * 100)}%)` : 'Tidak Aktif / Import' }}
          </dd>
        </div>
        <div class="editorial-well flex justify-between px-3.5 py-2.5">
          <dt class="text-zinc-500 dark:text-[#71717a]">Metode</dt>
          <dd class="font-mono text-[11px] text-zinc-700 dark:text-[#a1a1aa]">{{ selectedRow.verification_method }}</dd>
        </div>
      </dl>
    </ModalDialog>
  </div>
</template>

<script setup>
import { onMounted, reactive, ref } from 'vue'
import { Download, FileSpreadsheet, Search } from 'lucide-vue-next'
import StatusBadge from '@/components/ui/StatusBadge.vue'
import ModalDialog from '@/components/ui/ModalDialog.vue'
import { attendanceService } from '@/services/endpoints'
import { useAuthStore } from '@/stores/auth'
import { useToastStore } from '@/stores/toast'
import { extractErrorMessage } from '@/services/api'
import { formatDate, formatTime, triggerBlobDownload } from '@/utils/format'

const auth = useAuthStore()
const toast = useToastStore()

const rows = ref([])
const loading = ref(false)
const exporting = ref(false)
const selectedRow = ref(null)
const meta = reactive({ page: 1, limit: 20, total: 0, total_pages: 1 })
const filters = reactive({ search: '', start_date: '', end_date: '', status: '' })

let timer = null
function debouncedFetch() {
  clearTimeout(timer)
  timer = setTimeout(() => fetchRows(1), 300)
}

function buildParams(page) {
  const params = { page, limit: meta.limit }
  if (filters.search) params.search = filters.search
  if (filters.start_date) params.start_date = filters.start_date
  if (filters.end_date) params.end_date = filters.end_date
  if (filters.status) params.status = filters.status
  return params
}

async function fetchRows(page = 1) {
  loading.value = true
  try {
    const res = await attendanceService.list(buildParams(page))
    rows.value = res.data || []
    Object.assign(meta, res.meta || { page: 1, limit: 20, total: 0, total_pages: 1 })
  } catch (err) {
    toast.error(extractErrorMessage(err, 'Gagal memuat riwayat absensi'))
  } finally {
    loading.value = false
  }
}

async function handleExport(kind) {
  exporting.value = true
  try {
    const params = buildParams(1)
    delete params.page
    delete params.limit
    const response =
      kind === 'csv'
        ? await attendanceService.exportCSV(params)
        : await attendanceService.exportExcel(params)
    triggerBlobDownload(response, kind === 'csv' ? 'attendance.csv' : 'attendance.xlsx')
    toast.success(`Berhasil mengunduh file ${kind.toUpperCase()}.`)
  } catch (err) {
    toast.error(extractErrorMessage(err, 'Gagal mengekspor laporan'))
  } finally {
    exporting.value = false
  }
}

onMounted(() => fetchRows(1))
</script>
