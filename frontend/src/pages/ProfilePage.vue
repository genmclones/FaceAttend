<template>
  <div class="space-y-6">
    <div>
      <span class="editorial-kicker">ACCOUNT &amp; VAULT</span>
      <h2 class="mt-1 text-2xl font-extrabold tracking-tight text-zinc-900 dark:text-[#f5f5f4]">
        Profil &amp; Keamanan Akun
      </h2>
      <p class="mt-0.5 text-xs text-zinc-500 dark:text-[#a1a1aa] sm:text-sm">
        Perbarui informasi pribadi, cek status biometrik wajah, dan kelola password akun Anda.
      </p>
    </div>

    <div class="grid grid-cols-1 gap-6 lg:grid-cols-12">
      <!-- Left: Profile & Password forms -->
      <div class="space-y-6 lg:col-span-7">
        <form class="saas-card space-y-4 p-6" @submit.prevent="saveProfile">
          <div class="border-b border-zinc-200/80 pb-3 dark:border-white/[0.06]">
            <h3 class="text-sm font-bold text-zinc-900 dark:text-[#f5f5f4]">Informasi Pribadi</h3>
          </div>

          <div class="grid grid-cols-1 gap-4 sm:grid-cols-2">
            <div>
              <label class="editorial-micro mb-1 block">Username</label>
              <input :value="auth.user?.username" type="text" disabled class="saas-input font-mono" />
            </div>
            <div>
              <label class="editorial-micro mb-1 block">NIM / ID</label>
              <input :value="auth.user?.nim" type="text" disabled class="saas-input font-mono" />
            </div>
          </div>

          <div>
            <label class="editorial-micro mb-1 block">Nama Lengkap</label>
            <input v-model.trim="profileForm.full_name" type="text" required class="saas-input" />
          </div>

          <div class="grid grid-cols-1 gap-4 sm:grid-cols-2">
            <div>
              <label class="editorial-micro mb-1 block">Email</label>
              <input v-model.trim="profileForm.email" type="email" required class="saas-input" />
            </div>
            <div>
              <label class="editorial-micro mb-1 block">Departemen / Kelas</label>
              <input v-model.trim="profileForm.department" type="text" class="saas-input" />
            </div>
          </div>

          <div>
            <label class="editorial-micro mb-1 block">No. Telepon</label>
            <input v-model.trim="profileForm.phone" type="text" class="saas-input font-mono" placeholder="08..." />
          </div>

          <div class="flex justify-end pt-2">
            <button type="submit" class="saas-btn-primary" :disabled="savingProfile">
              <Loader2 v-if="savingProfile" class="h-3.5 w-3.5 animate-spin" />
              <Save v-else class="h-3.5 w-3.5" />
              <span>Simpan Profil</span>
            </button>
          </div>
        </form>

        <!-- Change Password -->
        <form class="saas-card space-y-4 p-6" @submit.prevent="savePassword">
          <div class="border-b border-zinc-200/80 pb-3 dark:border-white/[0.06]">
            <h3 class="text-sm font-bold text-zinc-900 dark:text-[#f5f5f4]">Ubah Password</h3>
          </div>

          <div>
            <label class="editorial-micro mb-1 block">Password Saat Ini</label>
            <input v-model="pwForm.current_password" type="password" required class="saas-input" />
          </div>

          <div class="grid grid-cols-1 gap-4 sm:grid-cols-2">
            <div>
              <label class="editorial-micro mb-1 block">Password Baru</label>
              <input v-model="pwForm.new_password" type="password" required minlength="6" class="saas-input" />
            </div>
            <div>
              <label class="editorial-micro mb-1 block">Konfirmasi Password Baru</label>
              <input v-model="pwForm.confirm_password" type="password" required minlength="6" class="saas-input" />
            </div>
          </div>

          <div class="flex justify-end pt-2">
            <button type="submit" class="saas-btn-primary" :disabled="savingPw">
              <Loader2 v-if="savingPw" class="h-3.5 w-3.5 animate-spin" />
              <KeyRound v-else class="h-3.5 w-3.5" />
              <span>Perbarui Password</span>
            </button>
          </div>
        </form>
      </div>

      <!-- Right: Double-Bezel Biometric Status Vault -->
      <div class="space-y-6 lg:col-span-5">
        <div class="bezel-outer">
          <div class="bezel-inner p-6">
            <div class="flex items-center justify-between border-b border-zinc-200/80 pb-3 dark:border-white/[0.06]">
              <h3 class="font-mono text-[10px] font-bold uppercase tracking-widest text-teal-600 dark:text-[#2dd4bf]">
                Biometric Vault
              </h3>
              <StatusBadge :status="faceStatus?.has_registered_face ? 'registered' : 'unregistered'" />
            </div>

            <div class="mt-4 space-y-2.5 text-xs">
              <div class="editorial-well flex justify-between px-3.5 py-2.5">
                <span class="text-zinc-500 dark:text-[#71717a]">Model Embedding</span>
                <span class="font-mono font-bold text-zinc-900 dark:text-[#f5f5f4]">
                  {{ faceStatus?.model_version || 'dlib_resnet_v1' }}
                </span>
              </div>
              <div class="editorial-well flex justify-between px-3.5 py-2.5">
                <span class="text-zinc-500 dark:text-[#71717a]">Jumlah Sampel Aktif</span>
                <span class="font-mono font-bold text-zinc-900 dark:text-[#f5f5f4]">
                  {{ faceStatus?.sample_count || 0 }} / {{ faceStatus?.max_samples || 5 }}
                </span>
              </div>
              <div class="editorial-well flex justify-between px-3.5 py-2.5">
                <span class="text-zinc-500 dark:text-[#71717a]">Rata-rata Kualitas</span>
                <span class="font-mono font-bold text-emerald-600 dark:text-emerald-400">
                  {{ faceStatus?.average_quality ? `${Math.round(faceStatus.average_quality * 100)}%` : '-' }}
                </span>
              </div>
              <div class="editorial-well flex justify-between px-3.5 py-2.5">
                <span class="text-zinc-500 dark:text-[#71717a]">Enkripsi Penyimpanan</span>
                <span class="font-mono font-bold text-teal-600 dark:text-[#2dd4bf]">AES-256-GCM</span>
              </div>
            </div>

            <div v-if="faceStatus?.samples?.length" class="mt-5">
              <p class="editorial-micro mb-2">Metadata Sampel Tersimpan</p>
              <div class="space-y-2">
                <div
                  v-for="s in faceStatus.samples"
                  :key="s.id"
                  class="editorial-well flex items-center justify-between px-3 py-2 text-xs"
                >
                  <span class="font-mono text-zinc-700 dark:text-[#f5f5f4]">{{ s.sample_label }} ({{ s.embedding_dim }}D)</span>
                  <span class="font-mono font-bold text-teal-600 dark:text-[#2dd4bf]">{{ Math.round(s.quality_score * 100) }}%</span>
                </div>
              </div>
            </div>

            <div v-if="!faceStatus?.has_registered_face || auth.isAdmin" class="mt-5">
              <RouterLink to="/face-registration" class="saas-btn-primary w-full">
                <ScanFace class="h-3.5 w-3.5" />
                <span>{{ faceStatus?.has_registered_face ? 'Registrasi Ulang Wajah' : 'Daftarkan Wajah Sekarang' }}</span>
              </RouterLink>
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { onMounted, reactive, ref } from 'vue'
import { RouterLink } from 'vue-router'
import { KeyRound, Loader2, Save, ScanFace } from 'lucide-vue-next'
import StatusBadge from '@/components/ui/StatusBadge.vue'
import { authService, faceService } from '@/services/endpoints'
import { useAuthStore } from '@/stores/auth'
import { useToastStore } from '@/stores/toast'
import { extractErrorMessage } from '@/services/api'

const auth = useAuthStore()
const toast = useToastStore()

const savingProfile = ref(false)
const savingPw = ref(false)
const faceStatus = ref(null)

const profileForm = reactive({
  full_name: auth.user?.full_name || '',
  email: auth.user?.email || '',
  department: auth.user?.department || '',
  phone: auth.user?.phone || '',
})

const pwForm = reactive({
  current_password: '',
  new_password: '',
  confirm_password: '',
})

async function saveProfile() {
  savingProfile.value = true
  try {
    const res = await authService.updateProfile(profileForm)
    auth.setSession(auth.token, res.data)
    toast.success('Profil berhasil diperbarui.')
  } catch (err) {
    toast.error(extractErrorMessage(err, 'Gagal memperbarui profil'))
  } finally {
    savingProfile.value = false
  }
}

async function savePassword() {
  if (pwForm.new_password !== pwForm.confirm_password) {
    toast.error('Konfirmasi password baru tidak cocok.')
    return
  }
  savingPw.value = true
  try {
    await authService.changePassword(pwForm)
    Object.assign(pwForm, { current_password: '', new_password: '', confirm_password: '' })
    toast.success('Password berhasil diubah.')
  } catch (err) {
    toast.error(extractErrorMessage(err, 'Gagal mengubah password'))
  } finally {
    savingPw.value = false
  }
}

onMounted(async () => {
  const me = await auth.fetchMe()
  if (me) {
    Object.assign(profileForm, {
      full_name: me.full_name || '',
      email: me.email || '',
      department: me.department || '',
      phone: me.phone || '',
    })
  }
  try {
    const res = await faceService.status()
    faceStatus.value = res.data
  } catch {
    faceStatus.value = null
  }
})
</script>
