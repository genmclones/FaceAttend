<template>
  <div class="space-y-6">
    <!-- Top Live Clock & Glassmorphism Pill Mode Switcher (bisindo_translator_web style) -->
    <div class="flex flex-col gap-4 sm:flex-row sm:items-center sm:justify-between">
      <div>
        <span class="editorial-kicker">REAL-TIME BIOMETRIC VERIFICATION</span>
        <h2 class="mt-1 text-2xl font-extrabold tracking-tight text-zinc-900 dark:text-[#f5f5f4]">
          Kamera Absensi Biometrik
        </h2>
        <p class="mt-0.5 text-xs text-zinc-500 dark:text-[#a1a1aa] sm:text-sm">
          Verifikasi wajah real-time dengan Euclidean Distance &amp; anti-spoofing liveness check.
        </p>
      </div>

      <div class="flex flex-wrap items-center gap-3">
        <!-- Glassmorphism Pill Switcher matching bisindo_translator_web sub-navbar -->
        <div
          v-if="auth.isAdmin && publicSettings.allow_kiosk_mode"
          class="inline-flex rounded-full border border-zinc-200 bg-white/80 p-1 backdrop-blur-md dark:border-white/[0.08] dark:bg-white/[0.03]"
        >
          <button
            type="button"
            class="cursor-pointer rounded-full px-4 py-1.5 font-mono text-[11px] font-bold transition-premium"
            :class="
              mode === 'kiosk'
                ? 'bg-teal-600 text-white shadow-md dark:bg-[#2dd4bf] dark:text-[#050505]'
                : 'text-zinc-500 hover:text-zinc-900 dark:text-[#a1a1aa] dark:hover:text-[#f5f5f4]'
            "
            @click="mode = 'kiosk'"
          >
            Mode Kiosk
          </button>
          <button
            type="button"
            class="cursor-pointer rounded-full px-4 py-1.5 font-mono text-[11px] font-bold transition-premium"
            :class="
              mode === 'self'
                ? 'bg-teal-600 text-white shadow-md dark:bg-[#2dd4bf] dark:text-[#050505]'
                : 'text-zinc-500 hover:text-zinc-900 dark:text-[#a1a1aa] dark:hover:text-[#f5f5f4]'
            "
            @click="mode = 'self'"
          >
            Mode Pribadi
          </button>
        </div>

        <div class="saas-card px-4 py-2 text-right">
          <p class="font-mono text-lg font-black leading-none text-teal-600 dark:text-[#2dd4bf]">{{ liveTime }}</p>
          <p class="mt-1 font-mono text-[10px] uppercase tracking-wider text-zinc-500 dark:text-[#71717a]">
            {{ liveDate }}
          </p>
        </div>
      </div>
    </div>

    <!-- Unregistered Face Warning for Student -->
    <div
      v-if="!auth.isAdmin && !auth.user?.has_registered_face"
      class="flex flex-col items-start justify-between gap-3 rounded-2xl border border-amber-500/30 bg-amber-500/10 p-5 sm:flex-row sm:items-center"
    >
      <div class="flex items-center gap-3">
        <AlertTriangle class="h-5 w-5 shrink-0 text-amber-600 dark:text-amber-400" />
        <p class="text-xs font-medium text-amber-900 dark:text-amber-200 sm:text-sm">
          Anda belum mendaftarkan wajah. Daftarkan wajah terlebih dahulu sebelum melakukan absensi.
        </p>
      </div>
      <RouterLink to="/face-registration" class="saas-btn-primary shrink-0">Daftar Wajah</RouterLink>
    </div>

    <div class="grid grid-cols-1 gap-6 lg:grid-cols-12">
      <!-- Left: Double-Bezel Camera Viewport -->
      <div class="saas-card p-6 lg:col-span-7">
        <WebcamScanner ref="scannerRef">
          <template #actions="{ canCapture, captureFrame, captureSequence }">
            <button
              type="button"
              class="saas-btn-primary"
              :disabled="processing || !canCapture"
              @click="submitAttendance('check-in', captureFrame, captureSequence)"
            >
              <Loader2 v-if="processing && activeAction === 'check-in'" class="h-3.5 w-3.5 animate-spin" />
              <CheckCircle2 v-else class="h-3.5 w-3.5" />
              <span>{{ processing && activeAction === 'check-in' ? 'Memverifikasi...' : 'Konfirmasi Absen Masuk' }}</span>
            </button>

            <button
              type="button"
              class="saas-btn-secondary"
              :disabled="processing || !canCapture"
              @click="submitAttendance('check-out', captureFrame, captureSequence)"
            >
              <Loader2 v-if="processing && activeAction === 'check-out'" class="h-3.5 w-3.5 animate-spin" />
              <LogOut v-else class="h-3.5 w-3.5" />
              <span>Absen Pulang</span>
            </button>
          </template>
        </WebcamScanner>
      </div>

      <!-- Right: Double-Bezel Live Biometric State Panel (echoing bisindo_translator_web Live Gesture State) -->
      <div class="space-y-6 lg:col-span-5">
        <div class="bezel-outer">
          <div class="bezel-inner p-6">
            <div class="mb-4 flex items-center justify-between border-b border-zinc-200/80 pb-3 dark:border-white/[0.06]">
              <span class="font-mono text-[10px] font-black uppercase tracking-widest text-zinc-500 dark:text-[#71717a]">
                Live Biometric State
              </span>
              <span
                class="rounded-full border px-2.5 py-0.5 font-mono text-[9px] font-bold uppercase tracking-wider"
                :class="
                  result && result.ok
                    ? 'border-emerald-500/25 bg-emerald-500/10 text-emerald-600 dark:text-emerald-400'
                    : result && !result.ok
                      ? 'border-red-500/25 bg-red-500/10 text-red-600 dark:text-red-400'
                      : 'border-teal-500/25 bg-teal-500/10 text-teal-700 dark:border-[#2dd4bf]/20 dark:bg-[#2dd4bf]/10 dark:text-[#2dd4bf]'
                "
              >
                {{ result && result.ok ? 'VERIFIED' : result && !result.ok ? 'REJECTED' : 'STANDBY' }}
              </span>
            </div>

            <!-- Success Result -->
            <div v-if="result && result.ok" class="space-y-4">
              <div class="editorial-well p-4 text-center">
                <span class="font-mono text-[9px] font-black uppercase tracking-[0.2em] text-zinc-500 dark:text-[#71717a]">
                  Teridentifikasi:
                </span>
                <p class="mt-1 text-2xl font-black tracking-tight text-teal-600 dark:text-[#2dd4bf]">
                  {{ result.data.recognized_user.full_name }}
                </p>
                <p class="mt-0.5 font-mono text-xs text-zinc-500 dark:text-[#a1a1aa]">
                  NIM {{ result.data.recognized_user.nim }}
                </p>
                <div class="mt-3 flex items-center justify-center gap-2">
                  <StatusBadge :status="result.data.attendance.status" />
                  <span class="rounded-full border border-emerald-500/25 bg-emerald-500/10 px-2.5 py-0.5 font-mono text-[10px] font-bold text-emerald-600 dark:text-emerald-400">
                    Akurasi: {{ result.data.confidence }}%
                  </span>
                </div>
              </div>

              <div class="grid grid-cols-2 gap-2.5 text-xs">
                <div class="editorial-well p-3">
                  <p class="font-mono text-[9px] uppercase tracking-wider text-zinc-500 dark:text-[#71717a]">Distance</p>
                  <p class="mt-0.5 font-mono text-sm font-black text-zinc-900 dark:text-[#f5f5f4]">
                    {{ result.data.match_distance }}
                    <span class="text-[10px] font-normal text-zinc-400">/ {{ result.data.tolerance }}</span>
                  </p>
                </div>
                <div class="editorial-well p-3">
                  <p class="font-mono text-[9px] uppercase tracking-wider text-zinc-500 dark:text-[#71717a]">Liveness</p>
                  <p class="mt-0.5 font-mono text-sm font-black text-emerald-600 dark:text-emerald-400">
                    {{ result.data.liveness ? Math.round(result.data.liveness.score * 100) + '% Lolos' : 'Nonaktif' }}
                  </p>
                </div>
                <div class="editorial-well p-3">
                  <p class="font-mono text-[9px] uppercase tracking-wider text-zinc-500 dark:text-[#71717a]">Latency</p>
                  <p class="mt-0.5 font-mono text-sm font-black text-zinc-900 dark:text-[#f5f5f4]">
                    {{ result.data.processing_time_ms }} ms
                  </p>
                </div>
                <div class="editorial-well p-3">
                  <p class="font-mono text-[9px] uppercase tracking-wider text-zinc-500 dark:text-[#71717a]">Tercatat</p>
                  <p class="mt-0.5 font-mono text-xs font-bold text-teal-600 dark:text-[#2dd4bf]">
                    {{ formatDateTime(result.data.attendance.check_in_time) }}
                  </p>
                </div>
              </div>
            </div>

            <!-- Failure / Duplicate / Cooldown Result -->
            <div
              v-else-if="result && !result.ok"
              class="space-y-3 rounded-2xl border p-4 text-xs"
              :class="
                result.code === 'DUPLICATE_ATTENDANCE' || result.code === 'ATTENDANCE_COOLDOWN'
                  ? 'border-amber-500/30 bg-amber-500/10 text-amber-800 dark:text-amber-200'
                  : 'border-red-500/30 bg-red-500/10 text-red-800 dark:text-red-300'
              "
            >
              <div class="flex items-start gap-2.5">
                <AlertTriangle
                  v-if="result.code === 'DUPLICATE_ATTENDANCE' || result.code === 'ATTENDANCE_COOLDOWN'"
                  class="mt-0.5 h-5 w-5 shrink-0 text-amber-500"
                />
                <XCircle v-else class="mt-0.5 h-5 w-5 shrink-0 text-red-500" />
                <div>
                  <p class="text-sm font-bold">{{ result.title }}</p>
                  <p class="mt-1 leading-relaxed">{{ result.message }}</p>
                </div>
              </div>
              <div
                v-if="result.details?.best_distance !== undefined"
                class="editorial-well px-3 py-2 font-mono text-[11px]"
              >
                Distance terdekat: {{ result.details.best_distance }} (batas: {{ result.details.tolerance }})
              </div>
            </div>

            <!-- Waiting Standby State -->
            <div v-else class="editorial-well border-dashed px-4 py-10 text-center">
              <ScanFace class="mx-auto h-10 w-10 text-teal-600/50 dark:text-[#2dd4bf]/40" />
              <p class="mt-3 font-mono text-[11px] font-bold uppercase tracking-wider text-zinc-500 dark:text-[#a1a1aa]">
                [Menunggu verifikasi wajah...]
              </p>
              <p class="mt-1 text-xs text-zinc-400 dark:text-[#71717a]">
                Mulai kamera, posisikan wajah di dalam bingkai oval, lalu klik Konfirmasi Absen Masuk.
              </p>
            </div>
          </div>
        </div>

        <!-- Active Recognition Parameters Card -->
        <div class="saas-card p-5">
          <h3 class="mb-3 flex items-center gap-2 font-mono text-[10px] font-bold uppercase tracking-widest text-teal-600 dark:text-[#2dd4bf]">
            <Shield class="h-3.5 w-3.5" />
            <span>Parameter Pengenalan Aktif</span>
          </h3>
          <dl class="grid grid-cols-2 gap-2.5 text-xs">
            <div class="editorial-well p-3">
              <dt class="font-mono text-[9px] uppercase tracking-wider text-zinc-500 dark:text-[#71717a]">Tolerance</dt>
              <dd class="mt-0.5 font-mono font-bold text-teal-600 dark:text-[#2dd4bf]">
                &le; {{ publicSettings.recognition_tolerance }}
              </dd>
            </div>
            <div class="editorial-well p-3">
              <dt class="font-mono text-[9px] uppercase tracking-wider text-zinc-500 dark:text-[#71717a]">Jam Masuk</dt>
              <dd class="mt-0.5 font-mono font-bold text-zinc-900 dark:text-[#f5f5f4]">
                {{ publicSettings.work_start_time }} (+{{ publicSettings.late_grace_minutes }}m)
              </dd>
            </div>
            <div class="editorial-well p-3">
              <dt class="font-mono text-[9px] uppercase tracking-wider text-zinc-500 dark:text-[#71717a]">Liveness</dt>
              <dd class="mt-0.5 font-mono font-bold text-zinc-900 dark:text-[#f5f5f4]">
                {{ publicSettings.liveness_enabled ? 'Aktif (Multi-Frame)' : 'Nonaktif' }}
              </dd>
            </div>
            <div class="editorial-well p-3">
              <dt class="font-mono text-[9px] uppercase tracking-wider text-zinc-500 dark:text-[#71717a]">Mode</dt>
              <dd class="mt-0.5 font-mono font-bold text-zinc-900 dark:text-[#f5f5f4]">
                {{ mode === 'kiosk' ? 'Kiosk (Multi-User)' : 'Pribadi (JWT)' }}
              </dd>
            </div>
          </dl>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { onBeforeUnmount, onMounted, ref } from 'vue'
import { RouterLink } from 'vue-router'
import { AlertTriangle, CheckCircle2, Loader2, LogOut, ScanFace, Shield, XCircle } from 'lucide-vue-next'
import WebcamScanner from '@/components/camera/WebcamScanner.vue'
import StatusBadge from '@/components/ui/StatusBadge.vue'
import { attendanceService, settingService } from '@/services/endpoints'
import { useAuthStore } from '@/stores/auth'
import { useToastStore } from '@/stores/toast'
import { formatDateTime } from '@/utils/format'

const auth = useAuthStore()
const toast = useToastStore()

const scannerRef = ref(null)
const processing = ref(false)
const activeAction = ref('')
const result = ref(null)
const mode = ref(auth.isAdmin ? 'kiosk' : 'self')

const publicSettings = ref({
  recognition_tolerance: 0.45,
  work_start_time: '08:00',
  late_grace_minutes: 15,
  liveness_enabled: true,
  allow_kiosk_mode: true,
})

const liveTime = ref('')
const liveDate = ref('')
let clockTimer = null

function updateClock() {
  const now = new Date()
  liveTime.value = now.toLocaleTimeString('id-ID', {
    hour: '2-digit',
    minute: '2-digit',
    second: '2-digit',
    hour12: false,
  })
  liveDate.value = now.toLocaleDateString('id-ID', {
    weekday: 'long',
    day: '2-digit',
    month: 'long',
    year: 'numeric',
  })
}

async function submitAttendance(action, captureFrame, captureSequence) {
  processing.value = true
  activeAction.value = action
  result.value = null
  try {
    let primaryImage = null
    let livenessFrames = []

    if (publicSettings.value.liveness_enabled) {
      const frames = await captureSequence(3, 220, 0.84)
      primaryImage = frames[0]
      livenessFrames = frames.slice(1)
    } else {
      primaryImage = captureFrame(0.86)
    }

    if (!primaryImage) {
      toast.warning('Kamera belum siap mengambil gambar.')
      return
    }

    const payload = {
      image: primaryImage,
      liveness_frames: livenessFrames,
      mode: mode.value,
    }

    const res =
      action === 'check-in'
        ? await attendanceService.checkIn(payload)
        : await attendanceService.checkOut(payload)

    result.value = { ok: true, data: res.data }
    toast.success(res.message || 'Absensi berhasil diverifikasi!')
  } catch (err) {
    const apiErr = err?.response?.data?.error
    const code = apiErr?.code || 'ERROR'
    const message = apiErr?.message || err?.response?.data?.message || 'Gagal memverifikasi absensi'
    result.value = {
      ok: false,
      code,
      title:
        code === 'DUPLICATE_ATTENDANCE'
          ? 'Absensi Sudah Tercatat'
          : code === 'ATTENDANCE_COOLDOWN'
            ? 'Masa Cooldown Aktif'
            : code === 'LIVENESS_FAILED'
              ? 'Verifikasi Liveness Gagal'
              : 'Verifikasi Ditolak',
      message,
      details: apiErr?.details,
    }
    toast.error(message)
  } finally {
    processing.value = false
    activeAction.value = ''
  }
}

onMounted(async () => {
  updateClock()
  clockTimer = setInterval(updateClock, 1000)
  try {
    const res = await settingService.getPublic()
    if (res.data) {
      publicSettings.value = res.data
      if (!res.data.allow_kiosk_mode) mode.value = 'self'
    }
  } catch {
    // keep defaults
  }
})

onBeforeUnmount(() => {
  if (clockTimer) clearInterval(clockTimer)
})
</script>
