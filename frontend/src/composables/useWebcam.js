import { onBeforeUnmount, ref } from 'vue'

export function useWebcam() {
  const videoRef = ref(null)
  const stream = ref(null)
  const isActive = ref(false)
  const isStarting = ref(false)
  const error = ref('')

  async function start() {
    error.value = ''
    isStarting.value = true
    try {
      if (!navigator.mediaDevices || !navigator.mediaDevices.getUserMedia) {
        throw new Error('Browser tidak mendukung akses webcam (HTTPS atau localhost diperlukan).')
      }
      const media = await navigator.mediaDevices.getUserMedia({
        video: {
          width: { ideal: 640 },
          height: { ideal: 480 },
          facingMode: 'user',
        },
        audio: false,
      })
      stream.value = media
      if (videoRef.value) {
        videoRef.value.srcObject = media
        await videoRef.value.play()
      }
      isActive.value = true
    } catch (err) {
      error.value =
        err?.name === 'NotAllowedError'
          ? 'Izin kamera ditolak. Mohon izinkan akses kamera pada browser Anda.'
          : err?.name === 'NotFoundError'
            ? 'Kamera tidak ditemukan pada perangkat ini.'
            : err?.message || 'Gagal membuka kamera.'
      stop()
      throw err
    } finally {
      isStarting.value = false
    }
  }

  function stop() {
    if (stream.value) {
      stream.value.getTracks().forEach((t) => t.stop())
      stream.value = null
    }
    if (videoRef.value) {
      videoRef.value.srcObject = null
    }
    isActive.value = false
  }

  function captureFrame(quality = 0.85) {
    const video = videoRef.value
    if (!video || !isActive.value || video.videoWidth === 0 || video.videoHeight === 0) {
      return null
    }
    const canvas = document.createElement('canvas')
    canvas.width = video.videoWidth
    canvas.height = video.videoHeight
    const ctx = canvas.getContext('2d')
    ctx.drawImage(video, 0, 0, canvas.width, canvas.height)
    return canvas.toDataURL('image/jpeg', quality)
  }

  async function captureSequence(count = 3, intervalMs = 220, quality = 0.82) {
    const frames = []
    for (let i = 0; i < count; i++) {
      const f = captureFrame(quality)
      if (f) frames.push(f)
      if (i < count - 1) {
        await new Promise((r) => setTimeout(r, intervalMs))
      }
    }
    return frames
  }

  onBeforeUnmount(() => {
    stop()
  })

  return {
    videoRef,
    stream,
    isActive,
    isStarting,
    error,
    start,
    stop,
    captureFrame,
    captureSequence,
  }
}
