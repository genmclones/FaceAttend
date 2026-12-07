<template>
  <div class="space-y-6">
    <!-- Header -->
    <div class="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
      <div>
        <span class="editorial-kicker">BIOMETRIC ENROLLMENT</span>
        <h2 class="mt-1 text-2xl font-extrabold tracking-tight text-zinc-900 dark:text-[#f5f5f4]">
          Registrasi Wajah Biometrik
        </h2>
        <p class="mt-0.5 text-xs text-zinc-500 dark:text-[#a1a1aa] sm:text-sm">
          Ambil 1 hingga {{ maxSamples }} foto wajah berkualitas tinggi dari sedikit variasi sudut untuk akurasi optimal.
        </p>
      </div>

      <div v-if="auth.isAdmin" class="w-full sm:w-72">
        <select v-model="selectedTargetUserId" class="saas-input" @change="loadFaceStatus">
          <option v-for="u in allUsers" :key="u.id" :value="u.id">
            {{ u.full_name }} ({{ u.nim }}) {{ u.has_registered_face ? '✓' : '' }}
          </option>
        </select>
      </div>
    </div>

    <!-- Already Registered Notice for Student -->
    <div
      v-if="!auth.isAdmin && faceStatus?.has_registered_face"
      class="bezel-outer"
    >
      <div class="bezel-inner flex flex-col items-start justify-between gap-4 p-6 sm:flex-row sm:items-center">
        <div class="flex items-start gap-3">
          <CheckCircle2 class="mt-0.5 h-6 w-6 shrink-0 text-teal-600 dark:text-[#2dd4bf]" />
          <div>
            <h3 class="text-base font-bold text-zinc-900 dark:text-[#f5f5f4]">
              Wajah Anda Sudah Terdaftar &amp; Terenkripsi
            </h3>
            <p class="mt-1 text-xs text-zinc-600 dark:text-[#a1a1aa] sm:text-sm">
              Tersimpan {{ faceStatus.sample_count }} sampel embedding 128-d (rata-rata kualitas
              {{ Math.round((faceStatus.average_quality || 0) * 100) }}%). Jika ingin mendaftar ulang, silakan hubungi
              administrator.
            </p>
          </div>
        </div>
        <RouterLink to="/attendance/camera" class="saas-btn-primary shrink-0">
          <Camera class="h-3.5 w-3.5" />
          <span>Lanjut Absensi</span>
        </RouterLink>
      </div>
    </div>

    <!-- Main Registration Grid -->
    <div v-if="auth.isAdmin || !faceStatus?.has_registered_face" class="grid grid-cols-1 gap-6 lg:grid-cols-12">
      <!-- Left: Webcam & Step Progress -->
      <div class="saas-card p-6 lg:col-span-7">
        <div class="mb-5 flex items-center justify-between font-mono text-[10px] font-bold uppercase tracking-wider">
          <div class="flex items-center gap-2" :class="currentStep >= 1 ? 'text-teal-600 dark:text-[#2dd4bf]' : 'text-zinc-400 dark:text-[#71717a]'">
            <span class="flex h-6 w-6 items-center justify-center rounded-full border" :class="stepCircleClass(1)">1</span>
            <span>Buka Kamera</span>
          </div>
          <div class="mx-2 h-px flex-1 bg-zinc-200 dark:bg-white/[0.08]" />
          <div class="flex items-center gap-2" :class="currentStep >= 2 ? 'text-teal-600 dark:text-[#2dd4bf]' : 'text-zinc-400 dark:text-[#71717a]'">
            <span class="flex h-6 w-6 items-center justify-center rounded-full border" :class="stepCircleClass(2)">2</span>
            <span>Sampel ({{ captured.length }}/{{ maxSamples }})</span>
          </div>
          <div class="mx-2 h-px flex-1 bg-zinc-200 dark:bg-white/[0.08]" />
          <div class="flex items-center gap-2" :class="currentStep >= 3 ? 'text-emerald-600 dark:text-emerald-400' : 'text-zinc-400 dark:text-[#71717a]'">
            <span class="flex h-6 w-6 items-center justify-center rounded-full border" :class="stepCircleClass(3)">3</span>
            <span>Simpan Vault</span>
          </div>
        </div>

        <WebcamScanner ref="scannerRef" @started="cameraRunning = true" @stopped="cameraRunning = false">
          <template #actions="{ detection, canCapture, captureFrame }">
            <button
              type="button"
              class="saas-btn-secondary"
              :disabled="!canCapture || captured.length >= maxSamples"
              @click="handleCapture(captureFrame, detection)"
            >
              <Camera class="h-3.5 w-3.5" />
              <span>Ambil Foto ({{ captured.length }}/{{ maxSamples }})</span>
            </button>

            <button
              v-if="captured.length > 0"
              type="button"
              class="saas-btn-primary"
              :disabled="submitting"
              @click="handleSave"
            >
              <Loader2 v-if="submitting" class="h-3.5 w-3.5 animate-spin" />
              <ShieldCheck v-else class="h-3.5 w-3.5" />
              <span>{{ submitting ? 'Mengekstrak & Enkripsi...' : 'Simpan Wajah' }}</span>
            </button>
          </template>
        </WebcamScanner>
      </div>

      <!-- Right: Guidelines & Captured Previews -->
      <div class="space-y-6 lg:col-span-5">
        <div class="saas-card p-5">
          <h3 class="flex items-center gap-2 font-mono text-[10px] font-bold uppercase tracking-widest text-teal-600 dark:text-[#2dd4bf]">
            <Info class="h-3.5 w-3.5" />
            <span>Panduan Pengambilan Wajah</span>
          </h3>
          <ul class="mt-3.5 space-y-2.5 text-xs text-zinc-600 dark:text-[#a1a1aa]">
            <li class="flex items-start gap-2">
              <span class="mt-1.5 h-1.5 w-1.5 shrink-0 rounded-full bg-[#2dd4bf]" />
              Pastikan pencahayaan merata di depan wajah, hindari cahaya kuat dari belakang (backlight).
            </li>
            <li class="flex items-start gap-2">
              <span class="mt-1.5 h-1.5 w-1.5 shrink-0 rounded-full bg-[#2dd4bf]" />
              Lepas masker atau kacamata hitam dan posisikan wajah di dalam bingkai oval.
            </li>
            <li class="flex items-start gap-2">
              <span class="mt-1.5 h-1.5 w-1.5 shrink-0 rounded-full bg-[#2dd4bf]" />
              Ambil 3&ndash;5 sampel dengan sedikit variasi sudut agar pengenalan tetap akurat.
            </li>
            <li class="flex items-start gap-2">
              <span class="mt-1.5 h-1.5 w-1.5 shrink-0 rounded-full bg-[#2dd4bf]" />
              Server memvalidasi kualitas gambar secara otomatis dan mengenkripsi embedding 128-d dengan AES-256-GCM.
            </li>
          </ul>

          <div
            v-if="auth.isAdmin && faceStatus?.has_registered_face"
            class="mt-4 rounded-xl border border-amber-500/25 bg-amber-500/10 px-3.5 py-2.5 text-xs text-amber-700 dark:text-amber-300"
          >
            <strong>Mode Registrasi Ulang Admin:</strong> Menyimpan wajah baru akan mengganti
            {{ faceStatus.sample_count }} sampel lama milik pengguna ini.
          </div>
        </div>

        <!-- Double-Bezel Captured Previews -->
        <div class="bezel-outer">
          <div class="bezel-inner p-5">
            <div class="mb-3 flex items-center justify-between">
              <h3 class="font-mono text-[10px] font-bold uppercase tracking-widest text-zinc-500 dark:text-[#a1a1aa]">
                Pratinjau Sampel ({{ captured.length }}/{{ maxSamples }})
              </h3>
              <button
                v-if="captured.length"
                type="button"
                class="cursor-pointer font-mono text-[10px] font-bold uppercase text-red-500 hover:underline dark:text-red-400"
                @click="captured = []"
              >
                Hapus Semua
              </button>
            </div>

            <div
              v-if="!captured.length"
              class="editorial-well border-dashed py-10 text-center font-mono text-xs italic text-zinc-400 dark:text-[#71717a]"
            >
              [Belum ada foto yang diambil]
            </div>

            <div v-else class="grid grid-cols-3 gap-3">
              <div
                v-for="(item, idx) in captured"
                :key="idx"
                class="group relative overflow-hidden rounded-xl border border-zinc-200 dark:border-white/10"
              >
                <img :src="item.image" :alt="`Sampel ${idx + 1}`" class="aspect-square w-full object-cover" />
                <div class="absolute inset-x-0 bottom-0 bg-[#050505]/85 px-2 py-1 text-center font-mono text-[10px] font-bold text-[#2dd4bf]">
                  #{{ idx + 1 }} &middot; {{ item.quality ? Math.round(item.quality * 100) + '%' : 'OK' }}
                </div>
                <button
                  type="button"
                  class="absolute right-1.5 top-1.5 flex h-6 w-6 cursor-pointer items-center justify-center rounded-full bg-red-600/90 text-white opacity-90 transition hover:bg-red-700"
                  title="Hapus sampel"
                  @click="captured.splice(idx, 1)"
                >
                  <X class="h-3.5 w-3.5" />
                </button>
              </div>
            </div>

            <div
              v-if="saveResult"
              class="mt-4 rounded-xl border border-emerald-500/30 bg-emerald-500/10 p-3.5 text-xs text-emerald-700 dark:text-emerald-300"
            >
              <p class="font-semibold">
                Berhasil menyimpan {{ saveResult.saved_count }} embedding wajah (kualitas rata-rata
                {{ Math.round(saveResult.average_quality * 100) }}%).
              </p>
              <ul v-if="saveResult.warnings?.length" class="mt-1 list-disc pl-4 text-amber-600 dark:text-amber-300">
                <li v-for="(w, i) in saveResult.warnings" :key="i">{{ w }}</li>
              </ul>
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { computed, onMounted, ref } from 'vue'
import { RouterLink, useRoute } from 'vue-router'
import { Camera, CheckCircle2, Info, Loader2, ShieldCheck, X } from 'lucide-vue-next'
import WebcamScanner from '@/components/camera/WebcamScanner.vue'
import { faceService, userService } from '@/services/endpoints'
import { useAuthStore } from '@/stores/auth'
import { useToastStore } from '@/stores/toast'
import { extractErrorMessage } from '@/services/api'

const route = useRoute()
const auth = useAuthStore()
const toast = useToastStore()

const scannerRef = ref(null)
const cameraRunning = ref(false)
const captured = ref([])
const submitting = ref(false)
const saveResult = ref(null)
const faceStatus = ref(null)
const allUsers = ref([])
const selectedTargetUserId = ref(auth.user?.id || null)

const maxSamples = computed(() => faceStatus.value?.max_samples || 5)

const currentStep = computed(() => {
  if (saveResult.value) return 3
  if (captured.value.length > 0) return 3
  if (cameraRunning.value) return 2
  return 1
})

function stepCircleClass(step) {
  if (currentStep.value > step) {
    return 'border-emerald-500 bg-emerald-500 text-[#050505]'
  }
  if (currentStep.value === step) {
    return 'border-teal-600 bg-teal-600 text-white dark:border-[#2dd4bf] dark:bg-[#2dd4bf] dark:text-[#050505]'
  }
  return 'border-zinc-300 dark:border-white/15'
}

function handleCapture(captureFrame, detection) {
  const img = captureFrame(0.88)
  if (!img) {
    toast.warning('Kamera belum siap. Silakan coba lagi.')
    return
  }
  if (detection?.quality && !detection.quality.passed) {
    toast.warning(detection.guidance || 'Kualitas gambar kurang baik, namun Anda dapat memeriksa kembali.')
  }
  captured.value.push({
    image: img,
    quality: detection?.quality?.score || null,
  })
  saveResult.value = null
}

async function handleSave() {
  if (!captured.value.length) return
  submitting.value = true
  saveResult.value = null
  try {
    const payload = {
      images: captured.value.map((c) => c.image),
      replace: auth.isAdmin,
    }
    if (auth.isAdmin && selectedTargetUserId.value) {
      payload.target_user_id = Number(selectedTargetUserId.value)
    }
    const res = await faceService.register(payload)
    saveResult.value = res.data
    captured.value = []
    scannerRef.value?.stopCamera()
    toast.success('Registrasi wajah berhasil disimpan!')
    await loadFaceStatus()
    if (!auth.isAdmin || selectedTargetUserId.value === auth.user?.id) {
      await auth.fetchMe()
    }
  } catch (err) {
    toast.error(extractErrorMessage(err, 'Gagal menyimpan data wajah'))
  } finally {
    submitting.value = false
  }
}

async function loadFaceStatus() {
  try {
    const res = await faceService.status(auth.isAdmin ? selectedTargetUserId.value : undefined)
    faceStatus.value = res.data
    saveResult.value = null
    captured.value = []
  } catch {
    faceStatus.value = null
  }
}

onMounted(async () => {
  if (auth.isAdmin) {
    try {
      const res = await userService.list({ page: 1, limit: 100 })
      allUsers.value = res.data || []
      const qId = Number(route.query.userId)
      if (qId && allUsers.value.some((u) => u.id === qId)) {
        selectedTargetUserId.value = qId
      } else if (allUsers.value.length) {
        selectedTargetUserId.value = auth.user?.id || allUsers.value[0].id
      }
    } catch {
      // ignore
    }
  }
  await loadFaceStatus()
})
</script>
