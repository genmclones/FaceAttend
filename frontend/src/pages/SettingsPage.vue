<template>
  <div class="space-y-6">
    <div>
      <span class="editorial-kicker">SYSTEM CONFIGURATION</span>
      <h2 class="mt-1 text-2xl font-extrabold tracking-tight text-zinc-900 dark:text-[#f5f5f4]">
        Pengaturan Sistem &amp; Audit Log
      </h2>
      <p class="mt-0.5 text-xs text-zinc-500 dark:text-[#a1a1aa] sm:text-sm">
        Konfigurasi ambang batas pengenalan wajah, anti-spoofing, jam masuk, serta pantau log keamanan.
      </p>
    </div>

    <div class="grid grid-cols-1 gap-6 lg:grid-cols-12">
      <!-- Settings Form -->
      <form class="saas-card space-y-5 p-6 lg:col-span-7" @submit.prevent="saveSettings">
        <div class="border-b border-zinc-200/80 pb-3 dark:border-white/[0.06]">
          <h3 class="text-sm font-bold text-zinc-900 dark:text-[#f5f5f4]">Parameter Face Recognition &amp; Absensi</h3>
        </div>

        <div class="grid grid-cols-1 gap-4 sm:grid-cols-2">
          <div>
            <label class="editorial-micro mb-1 block">
              Recognition Tolerance (0.25 &ndash; 0.65)
            </label>
            <input
              v-model.number="form.recognition_tolerance"
              type="number"
              step="0.01"
              min="0.25"
              max="0.65"
              required
              class="saas-input font-mono"
            />
            <p class="mt-1 font-mono text-[10px] text-zinc-400 dark:text-[#71717a]">Standar lama: 0.45 (lebih kecil = lebih ketat).</p>
          </div>

          <div>
            <label class="editorial-micro mb-1 block">
              Maks. Sampel Wajah per Pengguna
            </label>
            <input
              v-model.number="form.max_faces_per_person"
              type="number"
              min="1"
              max="10"
              required
              class="saas-input font-mono"
            />
          </div>

          <div>
            <label class="editorial-micro mb-1 block">
              Cooldown Absensi (Menit)
            </label>
            <input
              v-model.number="form.attendance_cooldown_minutes"
              type="number"
              min="1"
              max="1440"
              required
              class="saas-input font-mono"
            />
          </div>

          <div>
            <label class="editorial-micro mb-1 block">
              Batas Kualitas Gambar (0.30 &ndash; 0.95)
            </label>
            <input
              v-model.number="form.image_quality_threshold"
              type="number"
              step="0.05"
              min="0.30"
              max="0.95"
              required
              class="saas-input font-mono"
            />
          </div>

          <div>
            <label class="editorial-micro mb-1 block">
              Jam Masuk (HH:MM)
            </label>
            <input v-model="form.work_start_time" type="time" required class="saas-input font-mono" />
          </div>

          <div>
            <label class="editorial-micro mb-1 block">
              Toleransi Keterlambatan (Menit)
            </label>
            <input
              v-model.number="form.late_grace_minutes"
              type="number"
              min="0"
              max="180"
              required
              class="saas-input font-mono"
            />
          </div>

          <div>
            <label class="editorial-micro mb-1 block">
              Batas Liveness Anti-Spoofing (0.20 &ndash; 0.95)
            </label>
            <input
              v-model.number="form.liveness_threshold"
              type="number"
              step="0.05"
              min="0.20"
              max="0.95"
              required
              class="saas-input font-mono"
            />
          </div>
        </div>

        <div class="space-y-3 border-t border-zinc-200/80 pt-4 dark:border-white/[0.06]">
          <label class="editorial-well flex cursor-pointer items-center justify-between gap-4 px-4 py-3">
            <div>
              <p class="text-xs font-bold text-zinc-900 dark:text-[#f5f5f4]">Aktifkan Anti-Spoofing / Liveness Check</p>
              <p class="text-[11px] text-zinc-500 dark:text-[#71717a]">Analisis tekstur, mata (EAR), dan gerakan multi-frame saat absensi.</p>
            </div>
            <input v-model="form.liveness_enabled" type="checkbox" class="h-4 w-4 rounded border-zinc-400 accent-[#2dd4bf]" />
          </label>

          <label class="editorial-well flex cursor-pointer items-center justify-between gap-4 px-4 py-3">
            <div>
              <p class="text-xs font-bold text-zinc-900 dark:text-[#f5f5f4]">Izinkan Registrasi Mandiri Mahasiswa</p>
              <p class="text-[11px] text-zinc-500 dark:text-[#71717a]">Pengguna baru dapat membuat akun melalui halaman Register.</p>
            </div>
            <input v-model="form.allow_self_registration" type="checkbox" class="h-4 w-4 rounded border-zinc-400 accent-[#2dd4bf]" />
          </label>

          <label class="editorial-well flex cursor-pointer items-center justify-between gap-4 px-4 py-3">
            <div>
              <p class="text-xs font-bold text-zinc-900 dark:text-[#f5f5f4]">Aktifkan Mode Kiosk untuk Admin</p>
              <p class="text-[11px] text-zinc-500 dark:text-[#71717a]">Admin dapat memindai wajah seluruh mahasiswa dari satu perangkat kamera.</p>
            </div>
            <input v-model="form.allow_kiosk_mode" type="checkbox" class="h-4 w-4 rounded border-zinc-400 accent-[#2dd4bf]" />
          </label>
        </div>

        <div class="flex justify-end">
          <button type="submit" class="saas-btn-primary" :disabled="saving">
            <Loader2 v-if="saving" class="h-3.5 w-3.5 animate-spin" />
            <Save v-else class="h-3.5 w-3.5" />
            <span>Simpan Pengaturan</span>
          </button>
        </div>
      </form>

      <!-- Double-Bezel System Health Diagnostics -->
      <div class="space-y-6 lg:col-span-5">
        <div class="bezel-outer">
          <div class="bezel-inner p-6">
            <div class="mb-4 flex items-center justify-between border-b border-zinc-200/80 pb-3 dark:border-white/[0.06]">
              <h3 class="font-mono text-[10px] font-bold uppercase tracking-widest text-teal-600 dark:text-[#2dd4bf]">
                Diagnostik Layanan
              </h3>
              <button
                type="button"
                class="cursor-pointer font-mono text-[10px] font-bold uppercase text-teal-600 hover:underline dark:text-[#2dd4bf]"
                @click="loadHealth"
              >
                Cek Ulang
              </button>
            </div>

            <dl class="space-y-2.5 text-xs">
              <div class="editorial-well flex items-center justify-between px-3.5 py-2.5">
                <dt class="text-zinc-500 dark:text-[#a1a1aa]">Go REST API Backend</dt>
                <dd>
                  <span v-if="healthLoading" class="font-mono text-[11px] text-zinc-400">Memeriksa...</span>
                  <StatusBadge v-else :status="health ? 'active' : 'inactive'" />
                </dd>
              </div>
              <div class="editorial-well flex items-center justify-between px-3.5 py-2.5">
                <dt class="text-zinc-500 dark:text-[#a1a1aa]">MySQL Database</dt>
                <dd>
                  <span v-if="healthLoading" class="font-mono text-[11px] text-zinc-400">Memeriksa...</span>
                  <StatusBadge v-else :status="health?.database === 'ok' ? 'active' : 'failure'" />
                </dd>
              </div>
              <div class="editorial-well flex items-center justify-between px-3.5 py-2.5">
                <dt class="text-zinc-500 dark:text-[#a1a1aa]">Face Inference Microservice</dt>
                <dd>
                  <span v-if="healthLoading" class="font-mono text-[11px] text-zinc-400">Memeriksa...</span>
                  <StatusBadge v-else :status="health?.face_service === 'ok' ? 'active' : 'warning'" />
                </dd>
              </div>
              <div class="editorial-well flex items-center justify-between px-3.5 py-2.5">
                <dt class="text-zinc-500 dark:text-[#a1a1aa]">Face Embedding Model</dt>
                <dd class="font-mono font-bold text-teal-600 dark:text-[#2dd4bf]">
                  {{ health?.face_model?.model || 'dlib_resnet_v1' }} ({{ health?.face_model?.embedding_dim || 128 }}D)
                </dd>
              </div>
            </dl>
          </div>
        </div>
      </div>
    </div>

    <!-- Terminal-styled Activity Audit Logs (matching bisindo_translator_web console chrome) -->
    <div class="bezel-outer">
      <div class="overflow-hidden rounded-[calc(1.75rem-0.5rem)] border border-zinc-200/80 bg-white dark:border-white/[0.09] dark:bg-[#050505]">
        <div class="flex flex-col gap-3 border-b border-zinc-200/80 bg-zinc-100/80 px-5 py-3.5 dark:border-white/[0.06] dark:bg-black/60 sm:flex-row sm:items-center sm:justify-between">
          <div class="flex items-center gap-2">
            <span class="h-2.5 w-2.5 rounded-full bg-red-400/80" />
            <span class="h-2.5 w-2.5 rounded-full bg-amber-400/80" />
            <span class="h-2.5 w-2.5 rounded-full bg-emerald-400/80" />
            <span class="ml-2 font-mono text-[11px] font-bold tracking-wider text-zinc-600 dark:text-[#a1a1aa]">
              activity_audit.log
            </span>
          </div>
          <select v-model="logStatusFilter" class="saas-input w-auto py-1.5 text-xs" @change="fetchLogs(1)">
            <option value="">Semua Status</option>
            <option value="success">Success</option>
            <option value="warning">Warning</option>
            <option value="failure">Failure</option>
          </select>
        </div>

        <div class="overflow-x-auto">
          <table class="w-full text-left text-sm">
            <thead class="border-b border-zinc-200/80 bg-zinc-50/70 font-mono text-[10px] uppercase tracking-wider text-zinc-500 dark:border-white/[0.06] dark:bg-white/[0.02] dark:text-[#71717a]">
              <tr>
                <th class="px-6 py-3 font-semibold">Waktu</th>
                <th class="px-4 py-3 font-semibold">Aktor</th>
                <th class="px-4 py-3 font-semibold">Aksi</th>
                <th class="px-4 py-3 font-semibold">Detail</th>
                <th class="px-6 py-3 font-semibold">Status</th>
              </tr>
            </thead>
            <tbody class="divide-y divide-zinc-200/70 dark:divide-white/[0.05]">
              <tr v-for="l in logs" :key="l.id" class="transition-colors hover:bg-zinc-50/70 dark:hover:bg-white/[0.02]">
                <td class="whitespace-nowrap px-6 py-3 font-mono text-xs text-zinc-500 dark:text-[#71717a]">
                  {{ formatDateTime(l.created_at) }}
                </td>
                <td class="px-4 py-3 text-xs font-semibold text-zinc-900 dark:text-[#f5f5f4]">{{ l.username }}</td>
                <td class="px-4 py-3 font-mono text-xs font-bold text-teal-600 dark:text-[#2dd4bf]">{{ l.action }}</td>
                <td class="max-w-md truncate px-4 py-3 text-xs text-zinc-600 dark:text-[#a1a1aa]">{{ l.details }}</td>
                <td class="px-6 py-3"><StatusBadge :status="l.status" /></td>
              </tr>
              <tr v-if="!logs.length">
                <td colspan="5" class="px-6 py-8 text-center font-mono text-xs italic text-zinc-400 dark:text-[#71717a]">
                  [Belum ada catatan log]
                </td>
              </tr>
            </tbody>
          </table>
        </div>

        <div
          v-if="logMeta.total > 0"
          class="flex items-center justify-between border-t border-zinc-200/80 px-6 py-3 text-xs text-zinc-500 dark:border-white/[0.06] dark:text-[#a1a1aa]"
        >
          <span class="font-mono text-[11px]">Total {{ logMeta.total }} log</span>
          <div class="flex items-center gap-2">
            <button
              type="button"
              class="saas-btn-secondary px-3 py-1 text-[11px]"
              :disabled="logMeta.page <= 1"
              @click="fetchLogs(logMeta.page - 1)"
            >
              Sebelumnya
            </button>
            <span class="font-mono text-[11px]">{{ logMeta.page }} / {{ Math.max(1, logMeta.total_pages) }}</span>
            <button
              type="button"
              class="saas-btn-secondary px-3 py-1 text-[11px]"
              :disabled="logMeta.page >= logMeta.total_pages"
              @click="fetchLogs(logMeta.page + 1)"
            >
              Berikutnya
            </button>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { onMounted, reactive, ref } from 'vue'
import { Loader2, Save } from 'lucide-vue-next'
import StatusBadge from '@/components/ui/StatusBadge.vue'
import { dashboardService, settingService } from '@/services/endpoints'
import { useToastStore } from '@/stores/toast'
import { extractErrorMessage } from '@/services/api'
import { formatDateTime } from '@/utils/format'

const toast = useToastStore()
const saving = ref(false)
const health = ref(null)
const healthLoading = ref(true)
const logs = ref([])
const logStatusFilter = ref('')
const logMeta = reactive({ page: 1, limit: 15, total: 0, total_pages: 1 })

const form = reactive({
  recognition_tolerance: 0.45,
  max_faces_per_person: 5,
  attendance_cooldown_minutes: 30,
  image_quality_threshold: 0.6,
  liveness_enabled: true,
  liveness_threshold: 0.5,
  work_start_time: '08:00',
  late_grace_minutes: 15,
  allow_self_registration: true,
  allow_kiosk_mode: true,
})

async function loadSettings() {
  try {
    const res = await settingService.get()
    if (res.data) Object.assign(form, res.data)
  } catch (err) {
    toast.error(extractErrorMessage(err, 'Gagal memuat pengaturan'))
  }
}

async function saveSettings() {
  saving.value = true
  try {
    const res = await settingService.update({ ...form })
    if (res.data) Object.assign(form, res.data)
    toast.success('Pengaturan sistem berhasil disimpan.')
    fetchLogs(1)
  } catch (err) {
    toast.error(extractErrorMessage(err, 'Gagal menyimpan pengaturan'))
  } finally {
    saving.value = false
  }
}

async function loadHealth() {
  healthLoading.value = true
  try {
    const res = await dashboardService.health()
    health.value = res.data
  } catch {
    health.value = null
  } finally {
    healthLoading.value = false
  }
}

async function fetchLogs(page = 1) {
  try {
    const params = { page, limit: logMeta.limit }
    if (logStatusFilter.value) params.status = logStatusFilter.value
    const res = await settingService.activityLogs(params)
    logs.value = res.data || []
    Object.assign(logMeta, res.meta || { page: 1, limit: 15, total: 0, total_pages: 1 })
  } catch {
    logs.value = []
  }
}

onMounted(() => {
  loadSettings()
  loadHealth()
  fetchLogs(1)
})
</script>
