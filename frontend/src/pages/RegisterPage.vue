<template>
  <div class="bezel-outer">
    <div class="bezel-inner p-6 sm:p-8">
      <div class="mb-6">
        <span class="editorial-kicker">NEW MEMBER</span>
        <h2 class="mt-2 text-2xl font-extrabold tracking-tight text-zinc-900 dark:text-[#f5f5f4]">
          Daftar Akun Baru
        </h2>
        <p class="mt-1.5 text-xs leading-relaxed text-zinc-500 dark:text-[#a1a1aa] sm:text-sm">
          Buat akun untuk mendaftarkan wajah dan mulai melakukan absensi biometrik.
        </p>
      </div>

      <div
        v-if="errorMsg"
        class="mb-4 rounded-xl border border-red-500/30 bg-red-500/10 px-4 py-3 text-xs font-medium text-red-700 dark:text-red-400"
      >
        {{ errorMsg }}
      </div>

      <form class="space-y-3.5" @submit.prevent="handleSubmit">
        <div class="grid grid-cols-1 gap-3.5 sm:grid-cols-2">
          <div>
            <label class="editorial-micro mb-1 block">Username *</label>
            <input v-model.trim="form.username" type="text" required minlength="3" placeholder="johndoe" class="saas-input" />
          </div>
          <div>
            <label class="editorial-micro mb-1 block">NIM / ID *</label>
            <input v-model.trim="form.nim" type="text" required minlength="3" placeholder="51422099" class="saas-input font-mono" />
          </div>
        </div>

        <div>
          <label class="editorial-micro mb-1 block">Nama Lengkap *</label>
          <input v-model.trim="form.full_name" type="text" required minlength="2" placeholder="Nama lengkap sesuai identitas" class="saas-input" />
        </div>

        <div class="grid grid-cols-1 gap-3.5 sm:grid-cols-2">
          <div>
            <label class="editorial-micro mb-1 block">Email *</label>
            <input v-model.trim="form.email" type="email" required placeholder="email@domain.com" class="saas-input" />
          </div>
          <div>
            <label class="editorial-micro mb-1 block">Jurusan / Divisi</label>
            <input v-model.trim="form.department" type="text" placeholder="Teknik Informatika" class="saas-input" />
          </div>
        </div>

        <div class="grid grid-cols-1 gap-3.5 sm:grid-cols-2">
          <div>
            <label class="editorial-micro mb-1 block">Password *</label>
            <input v-model="form.password" type="password" required minlength="6" placeholder="Min. 6 karakter" class="saas-input" />
          </div>
          <div>
            <label class="editorial-micro mb-1 block">Konfirmasi Password *</label>
            <input v-model="form.confirm_password" type="password" required minlength="6" placeholder="Ulangi password" class="saas-input" />
          </div>
        </div>

        <div v-if="form.password" class="space-y-1">
          <div class="h-1.5 w-full overflow-hidden rounded-full bg-zinc-200 dark:bg-white/[0.06]">
            <div class="h-full transition-all" :class="strengthBarClass" :style="{ width: strengthPercent + '%' }" />
          </div>
          <p class="font-mono text-[10px] text-zinc-500 dark:text-[#71717a]">
            PASSWORD STRENGTH: {{ strengthLabel }}
          </p>
        </div>

        <button type="submit" class="saas-btn-primary mt-2 w-full py-3" :disabled="auth.loading">
          <Loader2 v-if="auth.loading" class="h-4 w-4 animate-spin" />
          <UserPlus v-else class="h-4 w-4" />
          <span>{{ auth.loading ? 'Mendaftarkan...' : 'Buat Akun' }}</span>
        </button>
      </form>

      <div class="mt-6 border-t border-zinc-200/80 pt-5 text-center text-xs text-zinc-500 dark:border-white/[0.06] dark:text-[#a1a1aa]">
        Sudah memiliki akun?
        <RouterLink to="/login" class="font-bold text-teal-600 hover:underline dark:text-[#2dd4bf]">
          Masuk di sini &rarr;
        </RouterLink>
      </div>
    </div>
  </div>
</template>

<script setup>
import { computed, reactive, ref } from 'vue'
import { RouterLink, useRouter } from 'vue-router'
import { Loader2, UserPlus } from 'lucide-vue-next'
import { useAuthStore } from '@/stores/auth'
import { useToastStore } from '@/stores/toast'
import { extractErrorMessage } from '@/services/api'

const router = useRouter()
const auth = useAuthStore()
const toast = useToastStore()

const errorMsg = ref('')
const form = reactive({
  username: '',
  nim: '',
  full_name: '',
  email: '',
  department: '',
  password: '',
  confirm_password: '',
})

const strengthScore = computed(() => {
  const p = form.password
  let score = 0
  if (p.length >= 6) score++
  if (p.length >= 8) score++
  if (/[a-z]/.test(p) && /[A-Z]/.test(p)) score++
  if (/\d/.test(p)) score++
  if (/[^A-Za-z0-9]/.test(p)) score++
  return score
})

const strengthPercent = computed(() => Math.min(100, strengthScore.value * 20))
const strengthLabel = computed(() => {
  if (strengthScore.value <= 2) return 'LEMAH'
  if (strengthScore.value <= 3) return 'SEDANG'
  return 'KUAT'
})
const strengthBarClass = computed(() => {
  if (strengthScore.value <= 2) return 'bg-red-500'
  if (strengthScore.value <= 3) return 'bg-amber-400'
  return 'bg-[#2dd4bf]'
})

async function handleSubmit() {
  errorMsg.value = ''
  if (form.password !== form.confirm_password) {
    errorMsg.value = 'Password dan konfirmasi password tidak sama.'
    return
  }
  try {
    await auth.register(form)
    toast.success('Akun berhasil dibuat! Silakan login dan daftarkan wajah Anda.')
    router.push('/login')
  } catch (err) {
    errorMsg.value = extractErrorMessage(err, 'Registrasi gagal')
  }
}
</script>
