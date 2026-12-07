<template>
  <div class="bezel-outer">
    <div class="bezel-inner p-6 sm:p-8">
      <!-- Header + Glassmorphism Pill Mode Switcher -->
      <div class="mb-6 flex flex-col gap-4 sm:flex-row sm:items-start sm:justify-between">
        <div>
          <span class="editorial-kicker">ACCESS PORTAL</span>
          <h2 class="mt-2 text-2xl font-extrabold tracking-tight text-zinc-900 dark:text-[#f5f5f4]">
            {{ loginMode === 'face' ? 'Login dengan Wajah' : 'Masuk ke Akun Anda' }}
          </h2>
          <p class="mt-1.5 text-xs leading-relaxed text-zinc-500 dark:text-[#a1a1aa]">
            {{
              loginMode === 'face'
                ? 'Arahkan wajah ke webcam untuk verifikasi identitas biometrik secara otomatis.'
                : 'Gunakan username atau email terdaftar untuk mengakses workspace.'
            }}
          </p>
        </div>

        <div
          class="inline-flex shrink-0 self-start rounded-full border border-zinc-200 bg-zinc-100/80 p-1 backdrop-blur-md dark:border-white/[0.08] dark:bg-white/[0.03]"
          role="tablist"
        >
          <button
            type="button"
            class="cursor-pointer rounded-full px-3.5 py-1.5 font-mono text-[10px] font-bold transition-premium"
            :class="
              loginMode === 'password'
                ? 'bg-teal-600 text-white shadow-sm dark:bg-[#2dd4bf] dark:text-[#050505]'
                : 'text-zinc-500 hover:text-zinc-900 dark:text-[#a1a1aa] dark:hover:text-[#f5f5f4]'
            "
            @click="switchMode('password')"
          >
            Password
          </button>
          <button
            type="button"
            class="inline-flex cursor-pointer items-center gap-1.5 rounded-full px-3.5 py-1.5 font-mono text-[10px] font-bold transition-premium"
            :class="
              loginMode === 'face'
                ? 'bg-teal-600 text-white shadow-sm dark:bg-[#2dd4bf] dark:text-[#050505]'
                : 'text-zinc-500 hover:text-zinc-900 dark:text-[#a1a1aa] dark:hover:text-[#f5f5f4]'
            "
            @click="switchMode('face')"
          >
            <ScanFace class="h-3.5 w-3.5" />
            <span>Login Wajah</span>
          </button>
        </div>
      </div>

      <div
        v-if="expiredNotice"
        class="mb-4 rounded-xl border border-amber-500/30 bg-amber-500/10 px-4 py-3 text-xs font-medium text-amber-700 dark:text-amber-300"
      >
        Sesi Anda telah berakhir. Silakan masuk kembali.
      </div>

      <!-- Mode 1: Password Login -->
      <template v-if="loginMode === 'password'">
        <div
          v-if="errorMsg"
          class="mb-4 rounded-xl border border-red-500/30 bg-red-500/10 px-4 py-3 text-xs font-medium text-red-700 dark:text-red-400"
        >
          {{ errorMsg }}
        </div>

        <form class="space-y-4" @submit.prevent="handleSubmit">
          <div>
            <label class="editorial-micro mb-1.5 block">Username atau Email</label>
            <input
              v-model.trim="form.username"
              type="text"
              autocomplete="username"
              required
              placeholder="contoh: admin atau 51422028"
              class="saas-input"
            />
          </div>

          <div>
            <label class="editorial-micro mb-1.5 block">Password</label>
            <div class="relative">
              <input
                v-model="form.password"
                :type="showPassword ? 'text' : 'password'"
                autocomplete="current-password"
                required
                placeholder="Masukkan password"
                class="saas-input pr-10"
              />
              <button
                type="button"
                class="absolute right-3 top-1/2 -translate-y-1/2 cursor-pointer text-zinc-400 hover:text-zinc-700 dark:hover:text-[#f5f5f4]"
                @click="showPassword = !showPassword"
              >
                <EyeOff v-if="showPassword" class="h-4 w-4" />
                <Eye v-else class="h-4 w-4" />
              </button>
            </div>
          </div>

          <button type="submit" class="saas-btn-primary mt-2 w-full py-3" :disabled="auth.loading">
            <Loader2 v-if="auth.loading" class="h-4 w-4 animate-spin" />
            <LogIn v-else class="h-4 w-4" />
            <span>{{ auth.loading ? 'Memverifikasi...' : 'Masuk Workspace' }}</span>
          </button>

          <button
            type="button"
            class="saas-btn-secondary w-full py-2.5"
            @click="switchMode('face')"
          >
            <ScanFace class="h-4 w-4 text-teal-600 dark:text-[#2dd4bf]" />
            <span>Login dengan Wajah</span>
          </button>
        </form>
      </template>

      <!-- Mode 2: Face Recognition Login -->
      <template v-else>
        <div class="space-y-4">
          <!-- 4-Stage Live Status Strip -->
          <div class="grid grid-cols-2 gap-2 sm:grid-cols-4">
            <div class="editorial-well px-2.5 py-2">
              <p class="font-mono text-[9px] uppercase tracking-wider text-zinc-500 dark:text-[#71717a]">Kamera</p>
              <p class="mt-0.5 flex items-center gap-1.5 font-mono text-[10.5px] font-bold leading-tight">
                <span
                  class="h-1.5 w-1.5 shrink-0 rounded-full"
                  :class="cameraActive ? 'bg-[#2dd4bf] animate-pulse' : 'bg-zinc-400'"
                />
                <span :class="cameraActive ? 'text-teal-600 dark:text-[#2dd4bf]' : 'text-zinc-500 dark:text-[#a1a1aa]'">
                  {{ cameraActive ? 'Aktif' : 'Nonaktif' }}
                </span>
              </p>
            </div>

            <div class="editorial-well px-2.5 py-2">
              <p class="font-mono text-[9px] uppercase tracking-wider text-zinc-500 dark:text-[#71717a]">Deteksi</p>
              <p class="mt-0.5 font-mono text-[10.5px] font-bold leading-tight" :class="detectionStatusColor">
                {{ detectionStatusLabel }}
              </p>
            </div>

            <div class="editorial-well px-2.5 py-2">
              <p class="font-mono text-[9px] uppercase tracking-wider text-zinc-500 dark:text-[#71717a]">Pencocokan</p>
              <p class="mt-0.5 font-mono text-[10.5px] font-bold leading-tight" :class="matchStatusColor">
                {{ matchStatusLabel }}
              </p>
            </div>

            <div class="editorial-well px-2.5 py-2">
              <p class="font-mono text-[9px] uppercase tracking-wider text-zinc-500 dark:text-[#71717a]">Liveness</p>
              <p class="mt-0.5 font-mono text-[10.5px] font-bold leading-tight text-emerald-600 dark:text-emerald-400">
                {{
                  faceAuthResult
                    ? faceAuthResult.liveness
                      ? `${Math.round(faceAuthResult.liveness.score * 100)}%`
                      : 'Aktif'
                    : faceDetection?.liveness
                      ? `${Math.round(faceDetection.liveness.score * 100)}%`
                      : 'Anti-Spoof'
                }}
              </p>
            </div>
          </div>

          <!-- Verified Success Banner -->
          <div
            v-if="faceAuthResult"
            class="space-y-3 rounded-2xl border border-emerald-500/30 bg-emerald-500/10 p-4 text-center"
          >
            <div class="mx-auto flex h-10 w-10 items-center justify-center rounded-full bg-emerald-500/20 text-emerald-500">
              <CheckCircle2 class="h-5 w-5" />
            </div>
            <div>
              <p class="font-mono text-[10px] font-bold uppercase tracking-widest text-emerald-600 dark:text-emerald-400">
                Identitas Terverifikasi
              </p>
              <p class="mt-1 text-lg font-extrabold text-zinc-900 dark:text-[#f5f5f4]">
                {{ faceAuthResult.user.full_name }}
              </p>
              <p class="font-mono text-xs text-zinc-500 dark:text-[#a1a1aa]">
                @{{ faceAuthResult.user.username }} &middot; NIM {{ faceAuthResult.user.nim }}
              </p>
            </div>
            <div class="flex items-center justify-center gap-3 font-mono text-[11px]">
              <span class="rounded-full border border-emerald-500/25 bg-emerald-500/10 px-3 py-0.5 font-bold text-emerald-600 dark:text-emerald-400">
                Match: {{ faceAuthResult.confidence }}%
              </span>
              <span class="rounded-full border border-zinc-200/80 bg-white/80 px-3 py-0.5 text-zinc-500 dark:border-white/10 dark:bg-white/5 dark:text-[#a1a1aa]">
                Dist: {{ faceAuthResult.match_distance }}
              </span>
            </div>
            <p class="font-mono text-[10px] text-teal-600 dark:text-[#2dd4bf] animate-pulse">
              Mengalihkan ke dashboard...
            </p>
          </div>

          <!-- Camera Viewport (hidden once verified & redirecting) -->
          <WebcamScanner
            v-if="!faceAuthResult"
            ref="faceScannerRef"
            :detect-fn="authService.faceDetect"
            @started="onCameraStarted"
            @stopped="onCameraStopped"
            @detection="onFaceDetection"
          >
            <template #actions="{ canCapture, captureFrame, captureSequence }">
              <button
                type="button"
                class="saas-btn-primary"
                :disabled="faceVerifying || !canCapture"
                @click="verifyFaceNow(captureFrame, captureSequence)"
              >
                <Loader2 v-if="faceVerifying" class="h-3.5 w-3.5 animate-spin" />
                <ScanFace v-else class="h-3.5 w-3.5" />
                <span>{{ faceVerifying ? 'Mencocokkan Wajah...' : 'Verifikasi & Masuk' }}</span>
              </button>
            </template>
          </WebcamScanner>

          <!-- Auto-verify Toggle -->
          <label
            v-if="!faceAuthResult"
            class="editorial-well flex cursor-pointer items-center justify-between gap-3 px-3.5 py-2.5 text-xs"
          >
            <div>
              <p class="font-semibold text-zinc-800 dark:text-[#f5f5f4]">Verifikasi Otomatis Saat Wajah Stabil</p>
              <p class="text-[11px] text-zinc-500 dark:text-[#71717a]">
                Mengambil 3 frame liveness otomatis begitu wajah terdeteksi dengan kualitas baik.
              </p>
            </div>
            <input
              v-model="autoVerifyEnabled"
              type="checkbox"
              class="h-4 w-4 rounded border-zinc-400 accent-[#2dd4bf]"
            />
          </label>

          <!-- Face Login Error + Retry -->
          <div
            v-if="faceError"
            class="space-y-3 rounded-2xl border border-red-500/30 bg-red-500/10 p-4 text-xs text-red-700 dark:text-red-300"
          >
            <div class="flex items-start gap-2.5">
              <XCircle class="mt-0.5 h-4 w-4 shrink-0 text-red-500" />
              <div class="flex-1">
                <p class="font-bold">Autentikasi Wajah Gagal</p>
                <p class="mt-0.5 leading-relaxed">{{ faceError }}</p>
              </div>
            </div>
            <div class="flex flex-wrap gap-2">
              <button
                type="button"
                class="saas-btn-secondary py-1.5 text-[11px]"
                @click="retryFaceLogin"
              >
                <RefreshCw class="h-3 w-3" />
                <span>Coba Lagi</span>
              </button>
              <button
                type="button"
                class="saas-btn-secondary py-1.5 text-[11px]"
                @click="switchMode('password')"
              >
                <ArrowLeft class="h-3 w-3" />
                <span>Kembali ke Login Biasa</span>
              </button>
            </div>
          </div>

          <button
            v-if="!faceError && !faceAuthResult"
            type="button"
            class="saas-btn-secondary w-full py-2.5"
            @click="switchMode('password')"
          >
            <ArrowLeft class="h-3.5 w-3.5" />
            <span>Kembali ke Login Biasa</span>
          </button>
        </div>
      </template>

      <div class="mt-6 border-t border-zinc-200/80 pt-5 text-center text-xs text-zinc-500 dark:border-white/[0.06] dark:text-[#a1a1aa]">
        Belum memiliki akun mahasiswa?
        <RouterLink
          to="/register"
          class="font-bold text-teal-600 hover:underline dark:text-[#2dd4bf]"
        >
          Daftar sekarang &rarr;
        </RouterLink>
      </div>
    </div>
  </div>
</template>

<script setup>
import { computed, onBeforeUnmount, reactive, ref, watch } from 'vue'
import { RouterLink, useRoute, useRouter } from 'vue-router'
import {
  ArrowLeft,
  CheckCircle2,
  Eye,
  EyeOff,
  Loader2,
  LogIn,
  RefreshCw,
  ScanFace,
  XCircle,
} from 'lucide-vue-next'
import WebcamScanner from '@/components/camera/WebcamScanner.vue'
import { authService } from '@/services/endpoints'
import { useAuthStore } from '@/stores/auth'
import { useToastStore } from '@/stores/toast'
import { extractErrorMessage } from '@/services/api'

const route = useRoute()
const router = useRouter()
const auth = useAuthStore()
const toast = useToastStore()

const loginMode = ref(route.query.mode === 'face' ? 'face' : 'password')
const form = reactive({ username: '', password: '' })
const showPassword = ref(false)
const errorMsg = ref('')

watch(
  () => route.query.mode,
  (mode) => {
    const targetMode = mode === 'face' ? 'face' : 'password'
    if (loginMode.value !== targetMode) {
      switchMode(targetMode)
    }
  }
)

// Face Login States
const faceScannerRef = ref(null)
const cameraActive = ref(false)
const faceDetection = ref(null)
const faceVerifying = ref(false)
const faceError = ref('')
const faceAuthResult = ref(null)
const autoVerifyEnabled = ref(true)
const autoPaused = ref(false)
let stableReadyCount = 0

const expiredNotice = computed(() => route.query.expired === '1')

const detectionStatusLabel = computed(() => {
  if (!cameraActive.value) return 'Menunggu'
  if (!faceDetection.value) return 'Memindai...'
  if (!faceDetection.value.face_found) return 'Tidak Ada'
  if (!faceDetection.value.single_face) return `${faceDetection.value.face_count} Wajah`
  return faceDetection.value.quality?.passed ? 'Siap' : 'Posisikan'
})

const detectionStatusColor = computed(() => {
  if (!cameraActive.value || !faceDetection.value) return 'text-zinc-500 dark:text-[#a1a1aa]'
  if (!faceDetection.value.single_face) return 'text-amber-600 dark:text-amber-400'
  return faceDetection.value.quality?.passed
    ? 'text-teal-600 dark:text-[#2dd4bf]'
    : 'text-amber-600 dark:text-amber-400'
})

const matchStatusLabel = computed(() => {
  if (faceAuthResult.value) return 'Cocok'
  if (faceVerifying.value) return 'Mencocokkan...'
  if (faceError.value) return 'Gagal'
  return cameraActive.value ? 'Siap' : 'Standby'
})

const matchStatusColor = computed(() => {
  if (faceAuthResult.value) return 'text-emerald-600 dark:text-emerald-400'
  if (faceVerifying.value) return 'text-teal-600 dark:text-[#2dd4bf]'
  if (faceError.value) return 'text-red-600 dark:text-red-400'
  return 'text-zinc-500 dark:text-[#a1a1aa]'
})

function redirectAfterLogin(user) {
  const redirect = route.query.redirect
  if (redirect && typeof redirect === 'string') {
    router.push(redirect)
  } else {
    router.push(user.role === 'admin' ? '/admin/dashboard' : '/dashboard')
  }
}

async function handleSubmit() {
  errorMsg.value = ''
  try {
    const data = await auth.login(form.username, form.password)
    toast.success(`Selamat datang kembali, ${data.user.full_name}!`)
    redirectAfterLogin(data.user)
  } catch (err) {
    errorMsg.value = extractErrorMessage(err, 'Username atau password salah')
  }
}

function switchMode(targetMode) {
  if (loginMode.value === targetMode) return
  if (loginMode.value === 'face') {
    faceScannerRef.value?.stopCamera()
  }
  loginMode.value = targetMode
  errorMsg.value = ''
  faceError.value = ''
  faceDetection.value = null
  faceAuthResult.value = null
  autoPaused.value = false
  stableReadyCount = 0
}

function onCameraStarted() {
  cameraActive.value = true
  faceError.value = ''
  autoPaused.value = false
  stableReadyCount = 0
}

function onCameraStopped() {
  cameraActive.value = false
  faceDetection.value = null
  stableReadyCount = 0
}

function onFaceDetection(det) {
  faceDetection.value = det
  if (
    !autoVerifyEnabled.value ||
    autoPaused.value ||
    faceVerifying.value ||
    faceAuthResult.value ||
    !cameraActive.value
  ) {
    return
  }

  if (det?.single_face && det?.quality?.passed) {
    stableReadyCount += 1
    if (stableReadyCount >= 2 && faceScannerRef.value) {
      stableReadyCount = 0
      verifyFaceNow(
        faceScannerRef.value.captureFrame,
        faceScannerRef.value.captureSequence
      )
    }
  } else {
    stableReadyCount = 0
  }
}

async function verifyFaceNow(captureFrame, captureSequence) {
  if (faceVerifying.value || faceAuthResult.value) return
  faceVerifying.value = true
  faceError.value = ''
  try {
    const frames = await captureSequence(3, 220, 0.84)
    const primaryImage = frames?.[0] || captureFrame?.(0.86)
    if (!primaryImage) {
      faceError.value = 'Kamera belum siap mengambil gambar wajah. Silakan coba lagi.'
      autoPaused.value = true
      return
    }

    const data = await auth.loginWithFace({
      image: primaryImage,
      liveness_frames: frames.slice(1),
    })

    faceAuthResult.value = data
    faceScannerRef.value?.stopCamera()
    toast.success(`Wajah dikenali! Selamat datang, ${data.user.full_name}.`)
    setTimeout(() => redirectAfterLogin(data.user), 850)
  } catch (err) {
    autoPaused.value = true
    faceError.value = extractErrorMessage(
      err,
      'Wajah tidak ditemukan atau gagal diverifikasi. Silakan coba kembali.'
    )
  } finally {
    faceVerifying.value = false
  }
}

function retryFaceLogin() {
  faceError.value = ''
  autoPaused.value = false
  stableReadyCount = 0
}

onBeforeUnmount(() => {
  faceScannerRef.value?.stopCamera()
})
</script>
