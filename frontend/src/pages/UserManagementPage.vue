<template>
  <div class="space-y-6">
    <!-- Header -->
    <div class="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
      <div>
        <span class="editorial-kicker">DIREKTORI AKUN</span>
        <h2 class="mt-1 text-2xl font-extrabold tracking-tight text-zinc-900 dark:text-[#f5f5f4]">
          Manajemen Pengguna
        </h2>
        <p class="mt-0.5 text-xs text-zinc-500 dark:text-[#a1a1aa] sm:text-sm">
          Kelola akun mahasiswa dan admin, status registrasi wajah, serta riwayat absensi per pengguna.
        </p>
      </div>
      <button type="button" class="saas-btn-primary" @click="openCreateModal">
        <UserPlus class="h-3.5 w-3.5" />
        <span>Tambah Pengguna</span>
      </button>
    </div>

    <!-- Filters -->
    <div class="saas-card p-4">
      <div class="grid grid-cols-1 gap-3 md:grid-cols-12">
        <div class="relative self-start md:col-span-5">
          <Search class="pointer-events-none absolute left-3.5 top-1/2 h-4 w-4 -translate-y-1/2 text-zinc-400 dark:text-[#71717a]" />
          <input
            v-model="filters.search"
            type="text"
            placeholder="Cari nama, username, NIM, email..."
            class="saas-input pl-10"
            @input="debouncedFetch"
          />
        </div>
        <div class="md:col-span-2">
          <select v-model="filters.role" class="saas-input" @change="fetchUsers(1)">
            <option value="">Semua Role</option>
            <option value="student">Student</option>
            <option value="admin">Admin</option>
          </select>
        </div>
        <div class="md:col-span-2">
          <select v-model="filters.is_active" class="saas-input" @change="fetchUsers(1)">
            <option value="">Semua Status</option>
            <option value="true">Aktif</option>
            <option value="false">Nonaktif</option>
          </select>
        </div>
        <div class="md:col-span-3">
          <select v-model="filters.has_registered_face" class="saas-input" @change="fetchUsers(1)">
            <option value="">Semua Status Wajah</option>
            <option value="true">Wajah Terdaftar</option>
            <option value="false">Belum Daftar Wajah</option>
          </select>
        </div>
      </div>
    </div>

    <!-- Users Table -->
    <div class="saas-card overflow-hidden">
      <div class="overflow-x-auto">
        <table class="w-full text-left text-sm">
          <thead class="border-b border-zinc-200/80 bg-zinc-50/80 font-mono text-[10px] uppercase tracking-wider text-zinc-500 dark:border-white/[0.06] dark:bg-white/[0.02] dark:text-[#71717a]">
            <tr>
              <th class="px-6 py-3.5 font-semibold">Pengguna</th>
              <th class="px-4 py-3.5 font-semibold">NIM &amp; Role</th>
              <th class="px-4 py-3.5 font-semibold">Status Wajah</th>
              <th class="px-4 py-3.5 font-semibold">Status Akun</th>
              <th class="px-4 py-3.5 font-semibold">Absensi</th>
              <th class="px-6 py-3.5 text-right font-semibold">Aksi</th>
            </tr>
          </thead>
          <tbody class="divide-y divide-zinc-200/70 dark:divide-white/[0.05]">
            <tr
              v-for="u in users"
              :key="u.id"
              class="transition-colors hover:bg-zinc-50/70 dark:hover:bg-white/[0.02]"
            >
              <td class="px-6 py-3.5">
                <p class="font-semibold text-zinc-900 dark:text-[#f5f5f4]">{{ u.full_name }}</p>
                <p class="font-mono text-[11px] text-zinc-500 dark:text-[#a1a1aa]">
                  @{{ u.username }} &middot; {{ u.email }}
                </p>
                <p v-if="u.department" class="text-[11px] text-zinc-400 dark:text-[#71717a]">{{ u.department }}</p>
              </td>
              <td class="px-4 py-3.5">
                <p class="font-mono text-xs font-bold text-zinc-800 dark:text-[#f5f5f4]">{{ u.nim }}</p>
                <span
                  class="mt-1 inline-block rounded-full border px-2 py-0.5 font-mono text-[9px] font-bold uppercase tracking-wider"
                  :class="
                    u.role === 'admin'
                      ? 'border-teal-500/25 bg-teal-500/10 text-teal-700 dark:border-[#2dd4bf]/25 dark:bg-[#2dd4bf]/10 dark:text-[#2dd4bf]'
                      : 'border-zinc-200 bg-zinc-100 text-zinc-600 dark:border-white/10 dark:bg-white/[0.04] dark:text-[#a1a1aa]'
                  "
                >
                  {{ u.role }}
                </span>
              </td>
              <td class="px-4 py-3.5">
                <StatusBadge :status="u.has_registered_face ? 'registered' : 'unregistered'" />
                <p class="mt-1 font-mono text-[10px] text-zinc-400 dark:text-[#71717a]">{{ u.face_sample_count }} sampel 128-d</p>
              </td>
              <td class="px-4 py-3.5">
                <StatusBadge :status="u.is_active ? 'active' : 'inactive'" />
              </td>
              <td class="px-4 py-3.5 font-mono text-xs font-bold text-zinc-700 dark:text-[#f5f5f4]">
                {{ u.attendance_count || 0 }}x
              </td>
              <td class="px-6 py-3.5">
                <div class="flex items-center justify-end gap-1">
                  <button
                    type="button"
                    class="cursor-pointer rounded-lg p-1.5 text-zinc-400 transition-colors hover:bg-zinc-100 hover:text-teal-600 dark:hover:bg-white/[0.06] dark:hover:text-[#2dd4bf]"
                    title="Lihat Riwayat Absensi"
                    @click="openHistoryModal(u)"
                  >
                    <History class="h-4 w-4" />
                  </button>
                  <button
                    type="button"
                    class="cursor-pointer rounded-lg p-1.5 text-zinc-400 transition-colors hover:bg-zinc-100 hover:text-teal-600 dark:hover:bg-white/[0.06] dark:hover:text-[#2dd4bf]"
                    title="Registrasi / Daftar Ulang Wajah"
                    @click="goRegisterFace(u)"
                  >
                    <ScanFace class="h-4 w-4" />
                  </button>
                  <button
                    v-if="u.has_registered_face"
                    type="button"
                    class="cursor-pointer rounded-lg p-1.5 text-zinc-400 transition-colors hover:bg-amber-500/10 hover:text-amber-500"
                    title="Reset Data Wajah"
                    @click="handleResetFace(u)"
                  >
                    <RotateCcw class="h-4 w-4" />
                  </button>
                  <button
                    type="button"
                    class="cursor-pointer rounded-lg p-1.5 text-zinc-400 transition-colors hover:bg-zinc-100 hover:text-teal-600 dark:hover:bg-white/[0.06] dark:hover:text-[#2dd4bf]"
                    title="Edit Pengguna"
                    @click="openEditModal(u)"
                  >
                    <Pencil class="h-4 w-4" />
                  </button>
                  <button
                    type="button"
                    class="cursor-pointer rounded-lg p-1.5 text-zinc-400 transition-colors hover:bg-amber-500/10 hover:text-amber-500"
                    :title="u.is_active ? 'Nonaktifkan Akun' : 'Aktifkan Akun'"
                    @click="handleToggleStatus(u)"
                  >
                    <Power class="h-4 w-4" />
                  </button>
                  <button
                    v-if="u.role !== 'admin'"
                    type="button"
                    class="cursor-pointer rounded-lg p-1.5 text-zinc-400 transition-colors hover:bg-red-500/10 hover:text-red-500"
                    title="Hapus Pengguna"
                    @click="handleDelete(u)"
                  >
                    <Trash2 class="h-4 w-4" />
                  </button>
                </div>
              </td>
            </tr>
            <tr v-if="!loading && !users.length">
              <td colspan="6" class="px-6 py-12 text-center font-mono text-xs italic text-zinc-400 dark:text-[#71717a]">
                [Tidak ada pengguna ditemukan dengan filter saat ini]
              </td>
            </tr>
          </tbody>
        </table>
      </div>

      <!-- Pagination -->
      <div
        v-if="meta.total > 0"
        class="flex items-center justify-between border-t border-zinc-200/80 px-6 py-3.5 text-xs text-zinc-500 dark:border-white/[0.06] dark:text-[#a1a1aa]"
      >
        <span class="font-mono text-[11px]">Menampilkan {{ users.length }} dari {{ meta.total }} pengguna</span>
        <div class="flex items-center gap-2">
          <button
            type="button"
            class="saas-btn-secondary px-3 py-1.5 text-[11px]"
            :disabled="meta.page <= 1"
            @click="fetchUsers(meta.page - 1)"
          >
            Sebelumnya
          </button>
          <span class="font-mono text-[11px]">Hal {{ meta.page }} / {{ Math.max(1, meta.total_pages) }}</span>
          <button
            type="button"
            class="saas-btn-secondary px-3 py-1.5 text-[11px]"
            :disabled="meta.page >= meta.total_pages"
            @click="fetchUsers(meta.page + 1)"
          >
            Berikutnya
          </button>
        </div>
      </div>
    </div>

    <!-- Create / Edit User Modal -->
    <ModalDialog
      :open="modalOpen"
      :title="editingUser ? 'Edit Pengguna' : 'Tambah Pengguna Baru'"
      :subtitle="editingUser ? `Mengubah data @${editingUser.username}` : 'Buat akun mahasiswa atau admin baru'"
      @close="modalOpen = false"
    >
      <form id="userForm" class="space-y-4" @submit.prevent="submitUser">
        <div class="grid grid-cols-1 gap-4 sm:grid-cols-2">
          <div>
            <label class="editorial-micro mb-1 block">Username *</label>
            <input
              v-model.trim="form.username"
              type="text"
              required
              :disabled="Boolean(editingUser)"
              class="saas-input"
              placeholder="username"
            />
          </div>
          <div>
            <label class="editorial-micro mb-1 block">NIM / ID *</label>
            <input v-model.trim="form.nim" type="text" required class="saas-input font-mono" placeholder="51422099" />
          </div>
        </div>

        <div>
          <label class="editorial-micro mb-1 block">Nama Lengkap *</label>
          <input v-model.trim="form.full_name" type="text" required class="saas-input" placeholder="Nama lengkap" />
        </div>

        <div class="grid grid-cols-1 gap-4 sm:grid-cols-2">
          <div>
            <label class="editorial-micro mb-1 block">Email *</label>
            <input v-model.trim="form.email" type="email" required class="saas-input" placeholder="email@domain.com" />
          </div>
          <div>
            <label class="editorial-micro mb-1 block">Role *</label>
            <select v-model="form.role" class="saas-input" required>
              <option value="student">Student</option>
              <option value="admin">Admin</option>
            </select>
          </div>
        </div>

        <div class="grid grid-cols-1 gap-4 sm:grid-cols-2">
          <div>
            <label class="editorial-micro mb-1 block">Departemen / Kelas</label>
            <input v-model.trim="form.department" type="text" class="saas-input" placeholder="Informatika / 3IA24" />
          </div>
          <div>
            <label class="editorial-micro mb-1 block">No. Telepon</label>
            <input v-model.trim="form.phone" type="text" class="saas-input" placeholder="0812..." />
          </div>
        </div>

        <div class="grid grid-cols-1 gap-4 sm:grid-cols-2">
          <div>
            <label class="editorial-micro mb-1 block">
              {{ editingUser ? 'Password Baru (Opsional)' : 'Password *' }}
            </label>
            <input
              v-model="form.password"
              type="password"
              :required="!editingUser"
              minlength="6"
              class="saas-input"
              :placeholder="editingUser ? 'Kosongkan jika tidak diubah' : 'Min. 6 karakter'"
            />
          </div>
          <div class="flex items-end pb-2">
            <label class="inline-flex cursor-pointer items-center gap-2.5 text-xs font-semibold text-zinc-700 dark:text-[#f5f5f4]">
              <input
                v-model="form.is_active"
                type="checkbox"
                class="h-4 w-4 rounded border-zinc-300 accent-[#2dd4bf]"
              />
              <span>Akun Aktif</span>
            </label>
          </div>
        </div>
      </form>

      <template #footer>
        <button type="button" class="saas-btn-secondary" @click="modalOpen = false">Batal</button>
        <button type="submit" form="userForm" class="saas-btn-primary" :disabled="saving">
          <Loader2 v-if="saving" class="h-3.5 w-3.5 animate-spin" />
          <span>{{ editingUser ? 'Simpan Perubahan' : 'Buat Pengguna' }}</span>
        </button>
      </template>
    </ModalDialog>

    <!-- User Attendance History Modal -->
    <ModalDialog
      :open="historyModalOpen"
      :title="`Riwayat Absensi: ${selectedUser?.full_name || ''}`"
      :subtitle="selectedUser ? `NIM ${selectedUser.nim} • @${selectedUser.username}` : ''"
      size="lg"
      @close="historyModalOpen = false"
    >
      <div v-if="historyLoading" class="py-10 text-center font-mono text-xs text-zinc-400">Memuat riwayat absensi...</div>
      <div v-else-if="!userAttendances.length" class="py-10 text-center font-mono text-xs italic text-zinc-400">
        [Pengguna ini belum memiliki riwayat absensi]
      </div>
      <div v-else class="overflow-x-auto">
        <table class="w-full text-left text-sm">
          <thead class="border-b border-zinc-200 font-mono text-[10px] uppercase text-zinc-500 dark:border-white/[0.06] dark:text-[#71717a]">
            <tr>
              <th class="py-2.5 pr-4">Tanggal</th>
              <th class="py-2.5 pr-4">Masuk</th>
              <th class="py-2.5 pr-4">Pulang</th>
              <th class="py-2.5 pr-4">Distance / Conf</th>
              <th class="py-2.5">Status</th>
            </tr>
          </thead>
          <tbody class="divide-y divide-zinc-200/70 dark:divide-white/[0.05]">
            <tr v-for="att in userAttendances" :key="att.id">
              <td class="py-2.5 pr-4 font-mono text-xs">{{ formatDate(att.attendance_date) }}</td>
              <td class="py-2.5 pr-4 font-mono text-xs">{{ formatTime(att.check_in_time) }}</td>
              <td class="py-2.5 pr-4 font-mono text-xs">{{ att.check_out_time ? formatTime(att.check_out_time) : '-' }}</td>
              <td class="py-2.5 pr-4 font-mono text-xs text-teal-600 dark:text-[#2dd4bf]">{{ att.match_distance }} ({{ att.confidence }}%)</td>
              <td class="py-2.5"><StatusBadge :status="att.status" /></td>
            </tr>
          </tbody>
        </table>
      </div>
    </ModalDialog>
  </div>
</template>

<script setup>
import { onMounted, reactive, ref } from 'vue'
import { useRouter } from 'vue-router'
import { History, Loader2, Pencil, Power, RotateCcw, ScanFace, Search, Trash2, UserPlus } from 'lucide-vue-next'
import StatusBadge from '@/components/ui/StatusBadge.vue'
import ModalDialog from '@/components/ui/ModalDialog.vue'
import { userService } from '@/services/endpoints'
import { useToastStore } from '@/stores/toast'
import { extractErrorMessage } from '@/services/api'
import { formatDate, formatTime } from '@/utils/format'

const router = useRouter()
const toast = useToastStore()

const users = ref([])
const loading = ref(false)
const saving = ref(false)
const meta = reactive({ page: 1, limit: 15, total: 0, total_pages: 1 })
const filters = reactive({ search: '', role: '', is_active: '', has_registered_face: '' })

const modalOpen = ref(false)
const editingUser = ref(null)
const form = reactive({
  username: '',
  nim: '',
  full_name: '',
  email: '',
  role: 'student',
  department: '',
  phone: '',
  password: '',
  is_active: true,
})

const historyModalOpen = ref(false)
const historyLoading = ref(false)
const selectedUser = ref(null)
const userAttendances = ref([])

let searchTimer = null
function debouncedFetch() {
  clearTimeout(searchTimer)
  searchTimer = setTimeout(() => fetchUsers(1), 300)
}

async function fetchUsers(page = 1) {
  loading.value = true
  try {
    const params = { page, limit: meta.limit }
    if (filters.search) params.search = filters.search
    if (filters.role) params.role = filters.role
    if (filters.is_active) params.is_active = filters.is_active
    if (filters.has_registered_face) params.has_registered_face = filters.has_registered_face

    const res = await userService.list(params)
    users.value = res.data || []
    Object.assign(meta, res.meta || { page: 1, limit: 15, total: 0, total_pages: 1 })
  } catch (err) {
    toast.error(extractErrorMessage(err, 'Gagal memuat daftar pengguna'))
  } finally {
    loading.value = false
  }
}

function openCreateModal() {
  editingUser.value = null
  Object.assign(form, {
    username: '',
    nim: '',
    full_name: '',
    email: '',
    role: 'student',
    department: '',
    phone: '',
    password: '',
    is_active: true,
  })
  modalOpen.value = true
}

function openEditModal(u) {
  editingUser.value = u
  Object.assign(form, {
    username: u.username,
    nim: u.nim,
    full_name: u.full_name,
    email: u.email,
    role: u.role,
    department: u.department || '',
    phone: u.phone || '',
    password: '',
    is_active: u.is_active,
  })
  modalOpen.value = true
}

async function submitUser() {
  saving.value = true
  try {
    if (editingUser.value) {
      const payload = {
        nim: form.nim,
        full_name: form.full_name,
        email: form.email,
        role: form.role,
        department: form.department,
        phone: form.phone,
        is_active: form.is_active,
      }
      if (form.password) payload.password = form.password
      await userService.update(editingUser.value.id, payload)
      toast.success('Data pengguna berhasil diperbarui.')
    } else {
      await userService.create({ ...form })
      toast.success('Pengguna baru berhasil ditambahkan.')
    }
    modalOpen.value = false
    fetchUsers(meta.page)
  } catch (err) {
    toast.error(extractErrorMessage(err, 'Gagal menyimpan pengguna'))
  } finally {
    saving.value = false
  }
}

async function handleToggleStatus(u) {
  try {
    const res = await userService.toggleStatus(u.id)
    toast.success(res.message || 'Status pengguna diubah.')
    fetchUsers(meta.page)
  } catch (err) {
    toast.error(extractErrorMessage(err, 'Gagal mengubah status pengguna'))
  }
}

async function handleResetFace(u) {
  if (!window.confirm(`Reset semua data encoding wajah untuk ${u.full_name} (${u.nim})?`)) return
  try {
    await userService.resetFaces(u.id)
    toast.success(`Data wajah ${u.full_name} berhasil direset.`)
    fetchUsers(meta.page)
  } catch (err) {
    toast.error(extractErrorMessage(err, 'Gagal mereset data wajah'))
  }
}

async function handleDelete(u) {
  if (!window.confirm(`Hapus akun ${u.full_name} (@${u.username}) beserta seluruh data biometriknya?`)) return
  try {
    await userService.remove(u.id)
    toast.success(`Pengguna ${u.full_name} berhasil dihapus.`)
    fetchUsers(meta.page)
  } catch (err) {
    toast.error(extractErrorMessage(err, 'Gagal menghapus pengguna'))
  }
}

function goRegisterFace(u) {
  router.push({ name: 'face-registration', query: { userId: String(u.id) } })
}

async function openHistoryModal(u) {
  selectedUser.value = u
  historyModalOpen.value = true
  historyLoading.value = true
  try {
    const res = await userService.attendances(u.id, { page: 1, limit: 30 })
    userAttendances.value = res.data || []
  } catch (err) {
    toast.error(extractErrorMessage(err, 'Gagal memuat riwayat absensi pengguna'))
  } finally {
    historyLoading.value = false
  }
}

onMounted(() => fetchUsers(1))
</script>
