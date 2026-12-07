<template>
  <div class="space-y-4">
    <!-- Iconic Double-Bezel Camera Viewport matching bisindo_translator_web -->
    <div class="bezel-outer">
      <div
        class="relative aspect-[4/3] w-full overflow-hidden rounded-[calc(1.75rem-0.5rem)] border border-zinc-300/60 bg-[#0c0c0b] shadow-[inset_0_1px_1px_rgba(255,255,255,0.1)] dark:border-white/10"
      >
        <video
          ref="videoRef"
          autoplay
          playsinline
          muted
          class="h-full w-full -scale-x-100 object-cover"
          :class="{ hidden: !isActive }"
        />

        <canvas
          ref="overlayCanvasRef"
          class="pointer-events-none absolute inset-0 h-full w-full"
          :class="{ hidden: !isActive }"
        />

        <!-- Alignment Guide Oval -->
        <div
          v-if="isActive"
          class="pointer-events-none absolute inset-0 flex items-center justify-center"
        >
          <div
            class="h-64 w-52 rounded-[50%] border-2 border-dashed transition-colors duration-200 sm:h-72 sm:w-56"
            :class="guideBorderClass"
          />
        </div>

        <!-- Top-left Live Detection Status Pill -->
        <div
          v-if="isActive"
          class="absolute left-3 top-3 flex items-center gap-2 rounded-full border px-3 py-1.5 font-mono text-[10px] font-bold uppercase tracking-wider shadow-lg backdrop-blur-md"
          :class="statusBadgeClass"
        >
          <span class="h-1.5 w-1.5 rounded-full" :class="statusDotClass" />
          <span>{{ statusText }}</span>
        </div>

        <!-- Top-right Live Quality Pill -->
        <div
          v-if="isActive && detection?.quality"
          class="absolute right-3 top-3 rounded-full border border-white/10 bg-[#050505]/80 px-3 py-1.5 font-mono text-[10px] font-bold text-[#2dd4bf] backdrop-blur-md"
        >
          QUAL: {{ Math.round(detection.quality.score * 100) }}%
        </div>

        <!-- Bottom Guidance Banner -->
        <div
          v-if="isActive && detection?.guidance"
          class="absolute inset-x-3 bottom-3 rounded-xl border border-white/10 bg-[#050505]/85 px-3.5 py-2 text-center text-xs font-medium text-[#f5f5f4] backdrop-blur-md"
        >
          {{ detection.guidance }}
        </div>

        <!-- Idle / Offline Placeholder (bisindo_translator_web style) -->
        <div
          v-if="!isActive"
          class="flex h-full w-full flex-col items-center justify-center bg-black/90 p-6 text-center select-none"
        >
          <div class="mb-4 flex h-14 w-14 items-center justify-center rounded-2xl border border-[#2dd4bf]/20 bg-[#2dd4bf]/10 text-[#2dd4bf]">
            <Activity class="h-7 w-7 animate-pulse" />
          </div>
          <span class="mb-2 font-mono text-[10px] font-black uppercase tracking-[0.25em] text-[#2dd4bf]">
            Webcam Belum Aktif
          </span>
          <p class="max-w-[280px] text-xs leading-relaxed text-[#71717a]">
            Klik tombol "Mulai Kamera" di bawah untuk memulai deteksi wajah dan validasi biometrik secara real-time.
          </p>
          <p
            v-if="error"
            class="mt-3 max-w-sm rounded-xl border border-red-500/25 bg-red-500/10 px-3.5 py-2 text-xs text-red-400"
          >
            {{ error }}
          </p>
        </div>
      </div>
    </div>

    <!-- Real-time Quality & Liveness Metrics Bar -->
    <div
      v-if="isActive && detection?.quality"
      class="grid grid-cols-2 gap-2.5 sm:grid-cols-4"
    >
      <div class="editorial-well px-3.5 py-2.5">
        <p class="font-mono text-[9px] font-bold uppercase tracking-widest text-zinc-500 dark:text-[#71717a]">Ketajaman</p>
        <p class="mt-0.5 font-mono text-sm font-black text-teal-700 dark:text-[#2dd4bf]">
          {{ Math.round(detection.quality.sharpness * 100) }}%
        </p>
      </div>
      <div class="editorial-well px-3.5 py-2.5">
        <p class="font-mono text-[9px] font-bold uppercase tracking-widest text-zinc-500 dark:text-[#71717a]">Pencahayaan</p>
        <p class="mt-0.5 font-mono text-sm font-black text-zinc-900 dark:text-[#f5f5f4]">
          {{ Math.round(detection.quality.brightness * 100) }}%
        </p>
      </div>
      <div class="editorial-well px-3.5 py-2.5">
        <p class="font-mono text-[9px] font-bold uppercase tracking-widest text-zinc-500 dark:text-[#71717a]">Posisi Tengah</p>
        <p class="mt-0.5 font-mono text-sm font-black text-zinc-900 dark:text-[#f5f5f4]">
          {{ Math.round(detection.quality.centered_score * 100) }}%
        </p>
      </div>
      <div class="editorial-well px-3.5 py-2.5">
        <p class="font-mono text-[9px] font-bold uppercase tracking-widest text-zinc-500 dark:text-[#71717a]">Liveness</p>
        <p class="mt-0.5 font-mono text-sm font-black text-emerald-600 dark:text-emerald-400">
          {{ detection.liveness ? Math.round(detection.liveness.score * 100) + '%' : '-' }}
        </p>
      </div>
    </div>

    <!-- Controls Slot + Default Start/Stop -->
    <div class="flex flex-wrap items-center justify-center gap-2.5">
      <button
        v-if="!isActive"
        type="button"
        class="saas-btn-primary"
        :disabled="isStarting"
        @click="startCamera"
      >
        <Play class="h-3.5 w-3.5" />
        <span>{{ isStarting ? 'Memulai Kamera...' : 'Mulai Kamera' }}</span>
      </button>

      <template v-else>
        <slot
          name="actions"
          :detection="detection"
          :can-capture="canCapture"
          :capture-frame="captureFrame"
          :capture-sequence="captureSequence"
        />
        <button type="button" class="saas-btn-secondary" @click="stopCamera">
          <Square class="h-3.5 w-3.5" />
          <span>Hentikan Kamera</span>
        </button>
      </template>
    </div>
  </div>
</template>

<script setup>
import { computed, onBeforeUnmount, ref } from 'vue'
import { Activity, Play, Square } from 'lucide-vue-next'
import { useWebcam } from '@/composables/useWebcam'
import { faceService } from '@/services/endpoints'

const props = defineProps({
  detectIntervalMs: { type: Number, default: 950 },
  autoDetect: { type: Boolean, default: true },
  detectFn: { type: Function, default: null },
})

const emit = defineEmits(['detection', 'started', 'stopped'])

const { videoRef, isActive, isStarting, error, start, stop, captureFrame, captureSequence } =
  useWebcam()

const overlayCanvasRef = ref(null)
const detection = ref(null)
const detectError = ref(false)
let timer = null
let inFlight = false

const canCapture = computed(() => {
  if (!isActive.value) return false
  if (detectError.value) return true
  return Boolean(detection.value?.single_face)
})

const guideBorderClass = computed(() => {
  if (!detection.value || !detection.value.face_found) return 'border-white/30'
  if (!detection.value.single_face) return 'border-red-400'
  if (detection.value.quality?.passed) return 'border-[#2dd4bf]'
  return 'border-amber-400'
})

const statusBadgeClass = computed(() => {
  if (!detection.value) return 'border-white/10 bg-[#050505]/80 text-[#a1a1aa]'
  if (!detection.value.face_found) return 'border-red-500/30 bg-red-500/20 text-red-300'
  if (!detection.value.single_face) return 'border-red-500/30 bg-red-500/20 text-red-300'
  if (detection.value.quality?.passed) return 'border-[#2dd4bf]/30 bg-[#050505]/85 text-[#2dd4bf]'
  return 'border-amber-500/30 bg-amber-500/20 text-amber-300'
})

const statusDotClass = computed(() => {
  if (!detection.value) return 'bg-zinc-400 animate-pulse'
  if (detection.value.single_face && detection.value.quality?.passed) return 'bg-[#2dd4bf] animate-pulse'
  if (!detection.value.face_found || !detection.value.single_face) return 'bg-red-400'
  return 'bg-amber-400'
})

const statusText = computed(() => {
  if (!detection.value) return 'Mendeteksi wajah...'
  if (!detection.value.face_found) return 'Wajah Tidak Terdeteksi'
  if (!detection.value.single_face) return `${detection.value.face_count} Wajah Terdeteksi`
  if (detection.value.quality?.passed) return 'Wajah Siap Diverifikasi'
  return 'Sesuaikan Posisi / Cahaya'
})

function drawOverlay(res) {
  const canvas = overlayCanvasRef.value
  const video = videoRef.value
  if (!canvas || !video) return

  const rect = video.getBoundingClientRect()
  canvas.width = rect.width
  canvas.height = rect.height
  const ctx = canvas.getContext('2d')
  ctx.clearRect(0, 0, canvas.width, canvas.height)

  if (!res || !res.boxes || !res.boxes.length || !res.image_width || !res.image_height) return

  const scaleX = canvas.width / res.image_width
  const scaleY = canvas.height / res.image_height

  res.boxes.forEach((box) => {
    const mirroredLeft = canvas.width - box.right * scaleX
    const top = box.top * scaleY
    const width = (box.right - box.left) * scaleX
    const height = (box.bottom - box.top) * scaleY

    ctx.strokeStyle = res.single_face && res.quality?.passed ? '#2dd4bf' : '#fbbf24'
    ctx.lineWidth = 2.5
    ctx.beginPath()
    ctx.roundRect(mirroredLeft, top, width, height, 10)
    ctx.stroke()
  })
}

async function pollDetect() {
  if (!isActive.value || inFlight) return
  const frame = captureFrame(0.65)
  if (!frame) return
  inFlight = true
  try {
    const res = props.detectFn ? await props.detectFn(frame) : await faceService.detect(frame)
    detection.value = res.data
    detectError.value = false
    drawOverlay(res.data)
    emit('detection', res.data)
  } catch {
    detectError.value = true
  } finally {
    inFlight = false
  }
}

async function startCamera() {
  try {
    await start()
    emit('started')
    if (props.autoDetect) {
      pollDetect()
      timer = setInterval(pollDetect, props.detectIntervalMs)
    }
  } catch {
    // Error handled by useWebcam
  }
}

function stopCamera() {
  if (timer) {
    clearInterval(timer)
    timer = null
  }
  detection.value = null
  const canvas = overlayCanvasRef.value
  if (canvas) {
    const ctx = canvas.getContext('2d')
    ctx?.clearRect(0, 0, canvas.width, canvas.height)
  }
  stop()
  emit('stopped')
}

onBeforeUnmount(() => {
  if (timer) clearInterval(timer)
})

defineExpose({ startCamera, stopCamera, captureFrame, captureSequence, isActive, detection })
</script>
