<template>
  <div class="relative flex min-h-screen flex-col overflow-x-hidden bg-[#f8faf9] text-zinc-900 transition-colors duration-300 dark:bg-[#050505] dark:text-[#f5f5f4]">
    <!-- Editorial Sticky Header -->
    <header class="sticky top-0 z-40 border-b border-zinc-200/80 bg-[#f8faf9]/85 backdrop-blur-xl transition-colors duration-300 dark:border-white/[0.06] dark:bg-[#050505]/85">
      <div class="mx-auto flex h-16 max-w-6xl items-center justify-between px-4 sm:px-6">
        <RouterLink
          to="/"
          class="inline-flex items-center gap-2.5 rounded-full border border-zinc-200/90 bg-white/90 px-3.5 py-1.5 shadow-xs transition-premium hover:border-teal-500/40 dark:border-white/10 dark:bg-white/[0.04] dark:shadow-none dark:hover:border-[#2dd4bf]/35"
        >
          <span class="h-2 w-2 rounded-full bg-teal-600 animate-pulse shadow-[0_0_8px_rgba(45,212,191,0.75)] dark:bg-[#2dd4bf]" />
          <span class="font-sans text-xs font-black uppercase tracking-tighter text-zinc-900 dark:text-[#f5f5f4]">FACEATTEND</span>
          <span class="font-mono text-[9px] font-bold uppercase tracking-widest text-zinc-500 dark:text-[#71717a]">LABS</span>
        </RouterLink>

        <div class="flex items-center gap-2 sm:gap-3">
          <nav
            class="flex items-center gap-1 rounded-full border border-zinc-200/90 bg-white/85 p-1 shadow-xs backdrop-blur-md dark:border-white/10 dark:bg-white/[0.04] dark:shadow-none"
            aria-label="Navigasi Utama"
          >
            <RouterLink
              to="/"
              class="rounded-full bg-zinc-900 px-3 py-1.5 text-xs font-bold text-white transition-premium dark:bg-white/10 dark:text-[#f5f5f4]"
            >
              Beranda
            </RouterLink>
            <template v-if="!auth.isAuthenticated">
              <RouterLink
                to="/login"
                class="rounded-full px-3 py-1.5 text-xs font-semibold text-zinc-600 transition-premium hover:text-zinc-900 dark:text-[#a1a1aa] dark:hover:text-[#f5f5f4]"
              >
                Masuk
              </RouterLink>
              <RouterLink
                to="/register"
                class="hidden rounded-full px-3 py-1.5 text-xs font-semibold text-zinc-600 transition-premium hover:text-zinc-900 sm:inline-flex dark:text-[#a1a1aa] dark:hover:text-[#f5f5f4]"
              >
                Daftar
              </RouterLink>
            </template>
            <template v-else>
              <RouterLink
                :to="dashboardPath"
                class="rounded-full px-3 py-1.5 text-xs font-semibold text-teal-700 transition-premium hover:text-teal-600 dark:text-[#2dd4bf] dark:hover:text-[#5eead4]"
              >
                Dashboard
              </RouterLink>
            </template>
          </nav>

          <button
            type="button"
            class="flex h-9 w-9 cursor-pointer items-center justify-center rounded-full border border-zinc-200/90 bg-white text-zinc-600 transition-premium hover:border-teal-500/40 hover:text-teal-600 dark:border-white/10 dark:bg-white/[0.04] dark:text-[#a1a1aa] dark:hover:border-[#2dd4bf]/40 dark:hover:text-[#2dd4bf]"
            :title="theme.isDark ? 'Beralih ke Mode Terang' : 'Beralih ke Mode Gelap'"
            @click="theme.toggle()"
          >
            <Sun v-if="theme.isDark" class="h-4 w-4" />
            <Moon v-else class="h-4 w-4" />
          </button>
        </div>
      </div>
    </header>

    <main class="relative z-10 flex-1">
      <!-- Hero Showcase Section -->
      <section class="relative mx-auto flex min-h-[82vh] max-w-6xl flex-col justify-center px-4 py-14 sm:px-6 lg:py-20">
        <!-- Ambient Glow Orbs -->
        <div
          class="pointer-events-none absolute right-6 top-10 h-[420px] w-[420px] rounded-full bg-teal-500/15 blur-[140px] animate-pulse dark:bg-[#2dd4bf]/[0.07]"
        />
        <div
          class="pointer-events-none absolute bottom-10 -left-16 h-[300px] w-[300px] rounded-full bg-emerald-500/10 blur-[120px] animate-pulse dark:bg-[#2dd4bf]/[0.05]"
          style="animation-delay: 2s"
        />

        <!-- Hairline Corner Brackets -->
        <div class="pointer-events-none absolute left-4 top-6 hidden h-5 w-5 border-l border-t border-zinc-300/90 sm:block dark:border-white/10" />
        <div class="pointer-events-none absolute right-4 top-6 hidden h-5 w-5 border-r border-t border-zinc-300/90 sm:block dark:border-white/10" />
        <div class="pointer-events-none absolute bottom-6 left-4 hidden h-5 w-5 border-b border-l border-zinc-300/90 sm:block dark:border-white/10" />
        <div class="pointer-events-none absolute bottom-6 right-4 hidden h-5 w-5 border-b border-r border-zinc-300/90 sm:block dark:border-white/10" />

        <div class="relative z-10 grid grid-cols-1 items-center gap-12 lg:grid-cols-12">
          <!-- Left Column: Editorial Typography & CTAs -->
          <div class="animate-fade-up space-y-6 lg:col-span-7">
            <div class="flex flex-wrap items-center gap-2.5">
              <span class="font-mono text-[10px] font-black uppercase tracking-[0.28em] text-zinc-500 dark:text-[#71717a]">
                FACEATTEND LABS &middot; REAL-TIME COMPUTER VISION
              </span>
              <span class="rounded-full border border-teal-600/25 bg-teal-500/10 px-3 py-0.5 font-mono text-[9px] font-bold uppercase tracking-widest text-teal-700 dark:border-[#2dd4bf]/20 dark:bg-[#2dd4bf]/5 dark:text-[#2dd4bf]">
                v2.0 &middot; Biometric Core
              </span>
            </div>

            <h1 class="font-sans text-4xl font-extrabold leading-[1.03] tracking-tighter text-zinc-900 sm:text-5xl xl:text-6xl dark:text-[#f5f5f4]">
              Verifikasi Wajah <br />
              <span class="text-teal-600 dark:text-[#2dd4bf]">Cepat &amp; Presisi.</span>
            </h1>

            <p class="max-w-[54ch] text-sm leading-relaxed text-zinc-600 sm:text-base dark:text-[#a1a1aa]">
              Platform absensi biometrik modern berbasis Golang REST API, Vue 3, dan MySQL dengan enkripsi AES-256-GCM,
              ekstraksi embedding 128-dimensi dlib ResNet, pencocokan Euclidean Distance, serta anti-spoofing liveness real-time.
            </p>

            <!-- Action CTAs -->
            <div class="flex flex-wrap items-center gap-3 pt-2">
              <template v-if="!auth.isAuthenticated">
                <RouterLink to="/login" class="saas-btn-primary px-6 py-3">
                  <LogIn class="h-4 w-4" />
                  <span>Masuk Workspace</span>
                </RouterLink>
                <RouterLink to="/login?mode=face" class="saas-btn-secondary px-5 py-3">
                  <ScanFace class="h-4 w-4 text-teal-600 dark:text-[#2dd4bf]" />
                  <span>Login dengan Wajah</span>
                </RouterLink>
                <RouterLink
                  to="/register"
                  class="px-3 py-2 font-mono text-xs font-bold text-teal-700 transition-colors hover:underline dark:text-[#2dd4bf]"
                >
                  Daftar Akun &rarr;
                </RouterLink>
              </template>
              <template v-else>
                <RouterLink :to="dashboardPath" class="saas-btn-primary px-6 py-3">
                  <LayoutDashboard class="h-4 w-4" />
                  <span>Buka Dashboard</span>
                </RouterLink>
                <RouterLink to="/attendance/camera" class="saas-btn-secondary px-5 py-3">
                  <Camera class="h-4 w-4 text-teal-600 dark:text-[#2dd4bf]" />
                  <span>Kamera Absensi</span>
                </RouterLink>
              </template>
            </div>
          </div>

          <!-- Right Column: Floating Biometric Deck (bisindo_translator_web mockup style) -->
          <div class="relative flex h-[370px] items-center justify-center select-none sm:h-[400px] lg:col-span-5">
            <!-- Floating Card 1: engine_core.sh (Top Left) -->
            <div class="animate-float-1 absolute left-0 top-2 z-20 w-[225px] rounded-2xl border border-zinc-200/90 bg-white/95 p-4 shadow-lg backdrop-blur-md sm:left-2 dark:border-white/[0.08] dark:bg-[#0f0f0e]/95 dark:shadow-2xl">
              <div class="mb-2.5 flex items-center gap-1.5 border-b border-zinc-200/80 pb-2 dark:border-white/[0.06]">
                <span class="h-2 w-2 rounded-full bg-red-400/75" />
                <span class="h-2 w-2 rounded-full bg-yellow-400/75" />
                <span class="h-2 w-2 rounded-full bg-emerald-400/75" />
                <span class="ml-1.5 font-mono text-[9px] text-zinc-500 dark:text-[#71717a]">engine_core.sh</span>
              </div>
              <div class="space-y-1 font-mono text-[10px] text-emerald-700 dark:text-emerald-400">
                <p class="text-zinc-500 dark:text-[#71717a]">&gt; face-engine --status</p>
                <p>&#10003; dlib_resnet_v1 (128D)</p>
                <p>&#10003; AES-256-GCM Vault</p>
                <p class="text-teal-600 dark:text-[#2dd4bf]">&#10003; L2 Tolerance: 0.45</p>
              </div>
            </div>

            <!-- Floating Card 2: Center Biometric Core Badge -->
            <div class="animate-float-2 bezel-outer absolute left-1/2 top-1/2 z-30 flex h-[116px] w-[116px] -translate-x-1/2 -translate-y-1/2 items-center justify-center">
              <div class="bezel-inner flex h-full w-full flex-col items-center justify-center gap-1.5 bg-teal-50/70 dark:bg-[#2dd4bf]/[0.06]">
                <ScanFace class="h-6 w-6 text-teal-600 dark:text-[#2dd4bf]" />
                <span class="font-mono text-[8px] font-black uppercase tracking-widest text-teal-700 dark:text-[#2dd4bf]">
                  128-D ResNet
                </span>
              </div>
            </div>

            <!-- Floating Card 3: Parameters (Top Right) -->
            <div class="animate-float-3 absolute right-0 top-6 z-10 w-[195px] rounded-2xl border border-zinc-200/90 bg-white/95 p-4 shadow-lg backdrop-blur-md sm:right-2 dark:border-white/[0.08] dark:bg-[#0f0f0e]/95 dark:shadow-2xl">
              <div class="mb-3 flex items-center justify-between">
                <span class="font-mono text-[9px] font-bold uppercase tracking-widest text-zinc-500 dark:text-[#71717a]">Parameters</span>
                <span class="h-1.5 w-1.5 rounded-full bg-teal-600 animate-pulse dark:bg-[#2dd4bf]" />
              </div>
              <div class="space-y-2 text-[10px]">
                <div class="flex items-center justify-between border-b border-zinc-200/80 pb-1.5 dark:border-white/[0.06]">
                  <span class="text-zinc-500 dark:text-[#a1a1aa]">Embedding Dim</span>
                  <span class="font-mono font-bold text-zinc-900 dark:text-[#f5f5f4]">128-D</span>
                </div>
                <div class="flex items-center justify-between border-b border-zinc-200/80 pb-1.5 dark:border-white/[0.06]">
                  <span class="text-zinc-500 dark:text-[#a1a1aa]">Distance Metric</span>
                  <span class="font-mono font-bold text-teal-600 dark:text-[#2dd4bf]">Euclidean</span>
                </div>
                <div class="flex items-center justify-between">
                  <span class="text-zinc-500 dark:text-[#a1a1aa]">Anti-Spoofing</span>
                  <span class="font-mono font-bold text-emerald-600 dark:text-emerald-400">68-Pt EAR</span>
                </div>
              </div>
            </div>

            <!-- Floating Card 4: Code Block (Bottom Right) -->
            <div class="animate-float-1 absolute bottom-2 right-2 z-20 w-[230px] rounded-2xl border border-zinc-200/90 bg-white/95 p-4 shadow-lg backdrop-blur-md sm:right-4 dark:border-white/[0.08] dark:bg-[#0f0f0e]/95 dark:shadow-2xl">
              <div class="mb-2 flex items-center justify-between">
                <span class="font-mono text-[9px] font-bold text-teal-600 dark:text-[#2dd4bf]">verify.go</span>
                <span class="font-mono text-[8px] uppercase text-zinc-400 dark:text-[#71717a]">L2 Match</span>
              </div>
              <pre class="overflow-hidden font-mono text-[9.5px] leading-relaxed text-zinc-600 dark:text-[#a1a1aa]"><code><span class="text-sky-600 dark:text-sky-400">dist</span> := Euclidean(probe, vault)
<span class="text-purple-600 dark:text-purple-400">if</span> dist &lt;= <span class="text-amber-600 dark:text-amber-300">0.45</span> {
  <span class="text-emerald-600 dark:text-emerald-400">return</span> IssueJWT(user)
}</code></pre>
            </div>
          </div>
        </div>
      </section>

      <!-- Horizontal Marquee Banner -->
      <div class="relative z-20 w-full overflow-hidden border-y border-zinc-200/80 bg-white/70 py-4 backdrop-blur-xs select-none dark:border-white/[0.06] dark:bg-white/[0.015]">
        <div class="animate-marquee flex w-max gap-12 whitespace-nowrap font-mono text-[10px] font-bold uppercase tracking-widest text-zinc-500 dark:text-[#71717a]">
          <span>REALTIME FACE RECOGNITION &bull; 128-D DLIB RESNET &bull; AES-256-GCM VAULT &bull; EUCLIDEAN DISTANCE &bull; 68-PT EAR LIVENESS &bull; GOLANG REST API &bull; VUE 3 &bull; MYSQL &bull;</span>
          <span>REALTIME FACE RECOGNITION &bull; 128-D DLIB RESNET &bull; AES-256-GCM VAULT &bull; EUCLIDEAN DISTANCE &bull; 68-PT EAR LIVENESS &bull; GOLANG REST API &bull; VUE 3 &bull; MYSQL &bull;</span>
        </div>
      </div>

      <!-- Architecture & Core Capabilities Section -->
      <section id="arsitektur" class="border-b border-zinc-200/80 bg-white/40 px-4 py-20 sm:px-6 dark:border-white/[0.06] dark:bg-black/25">
        <div class="mx-auto max-w-6xl space-y-14">
          <!-- 4-Step Pipeline -->
          <div>
            <div class="mb-10 border-b border-zinc-200/80 pb-6 dark:border-white/[0.06]">
              <span class="editorial-kicker">BIOMETRIC PIPELINE</span>
              <h2 class="mt-2 text-2xl font-extrabold tracking-tight text-zinc-900 sm:text-3xl dark:text-[#f5f5f4]">
                Arsitektur &amp; Alur Verifikasi
              </h2>
              <p class="mt-1.5 max-w-[62ch] text-xs text-zinc-600 sm:text-sm dark:text-[#a1a1aa]">
                Setiap frame webcam melewati pemeriksaan kualitas, verifikasi keaktifan wajah, ekstraksi vektor 128-D,
                hingga pencocokan terenkripsi di backend Golang.
              </p>
            </div>

            <div class="grid grid-cols-1 gap-5 sm:grid-cols-2 lg:grid-cols-4">
              <div
                v-for="step in pipelineSteps"
                :key="step.num"
                class="saas-card-interactive flex flex-col gap-3 p-6"
              >
                <span class="font-mono text-[10px] font-black tracking-widest text-teal-600 dark:text-[#2dd4bf]">
                  {{ step.num }}
                </span>
                <h3 class="text-sm font-bold text-zinc-900 dark:text-[#f5f5f4]">{{ step.title }}</h3>
                <p class="text-xs leading-relaxed text-zinc-600 dark:text-[#a1a1aa]">{{ step.desc }}</p>
              </div>
            </div>
          </div>

          <!-- 3 Core Features + Bottom CTA -->
          <div class="grid grid-cols-1 gap-5 lg:grid-cols-3">
            <div
              v-for="feature in featureCards"
              :key="feature.title"
              class="saas-card p-6"
            >
              <div class="mb-4 flex h-10 w-10 items-center justify-center rounded-xl border border-teal-500/25 bg-teal-500/10 text-teal-600 dark:border-[#2dd4bf]/25 dark:bg-[#2dd4bf]/10 dark:text-[#2dd4bf]">
                <component :is="feature.icon" class="h-5 w-5" />
              </div>
              <h3 class="text-sm font-bold text-zinc-900 dark:text-[#f5f5f4]">{{ feature.title }}</h3>
              <p class="mt-1.5 text-xs leading-relaxed text-zinc-600 dark:text-[#a1a1aa]">{{ feature.desc }}</p>
            </div>
          </div>

          <div class="bezel-outer">
            <div class="bezel-inner flex flex-col items-start justify-between gap-6 p-6 sm:flex-row sm:items-center sm:p-8">
              <div>
                <span class="editorial-kicker">READY TO ACCESS</span>
                <h3 class="mt-1.5 text-xl font-extrabold tracking-tight text-zinc-900 dark:text-[#f5f5f4]">
                  Mulai Sesi Absensi atau Masuk dengan Wajah Anda
                </h3>
                <p class="mt-1 text-xs text-zinc-600 dark:text-[#a1a1aa]">
                  Gunakan akun terdaftar untuk masuk dengan password maupun pengenalan wajah secara langsung.
                </p>
              </div>
              <div class="flex flex-wrap gap-3">
                <RouterLink :to="auth.isAuthenticated ? dashboardPath : '/login'" class="saas-btn-primary">
                  <LogIn class="h-4 w-4" />
                  <span>{{ auth.isAuthenticated ? 'Buka Dashboard' : 'Halaman Login' }}</span>
                </RouterLink>
                <RouterLink v-if="!auth.isAuthenticated" to="/register" class="saas-btn-secondary">
                  <UserPlus class="h-4 w-4" />
                  <span>Daftar Akun</span>
                </RouterLink>
              </div>
            </div>
          </div>
        </div>
      </section>
    </main>

    <!-- Editorial Footer -->
    <footer class="relative z-10 border-t border-zinc-200/80 px-4 py-6 text-center font-mono text-[10px] tracking-wider text-zinc-500 dark:border-white/[0.06] dark:text-[#71717a]">
      FACEATTEND PRO &mdash; GOLANG + VUE 3 + MYSQL &copy; {{ new Date().getFullYear() }}
    </footer>
  </div>
</template>

<script setup>
import { computed } from 'vue'
import { RouterLink } from 'vue-router'
import {
  BarChart3,
  Camera,
  LayoutDashboard,
  Lock,
  LogIn,
  Moon,
  ScanFace,
  Sun,
  UserPlus,
} from 'lucide-vue-next'
import { useAuthStore } from '@/stores/auth'
import { useThemeStore } from '@/stores/theme'

const auth = useAuthStore()
const theme = useThemeStore()

const dashboardPath = computed(() => (auth.isAdmin ? '/admin/dashboard' : '/dashboard'))

const pipelineSteps = [
  {
    num: '01 / CAPTURE',
    title: 'Webcam Quality Gate',
    desc: 'Frame kamera diperiksa kecerahan, ketajaman blur, serta posisi wajah tunggal sebelum dikirim ke engine.',
  },
  {
    num: '02 / EMBEDDING',
    title: '128-D dlib ResNet',
    desc: 'Layanan inferensi mengekstrak vektor biometrik 128 dimensi yang kompatibel dengan encoding historis.',
  },
  {
    num: '03 / LIVENESS',
    title: '68-Pt Anti-Spoofing',
    desc: 'Analisis multi-frame Eye Aspect Ratio dan variasi gerakan mencegah pemalsuan dengan foto atau layar.',
  },
  {
    num: '04 / VERIFIKASI',
    title: 'Euclidean & JWT Session',
    desc: 'Backend Golang mencocokkan jarak L2 <= 0.45 terhadap vault terenkripsi dan menerbitkan sesi JWT aman.',
  },
]

const featureCards = [
  {
    icon: ScanFace,
    title: 'Login & Absensi Real-Time',
    desc: 'Deteksi wajah langsung dari browser desktop untuk masuk akun maupun mencatat absensi masuk dan pulang.',
  },
  {
    icon: Lock,
    title: 'Vault Biometrik AES-256-GCM',
    desc: 'Seluruh embedding wajah 128-D disimpan terenkripsi dengan AES-256-GCM dan proteksi rate limit IP.',
  },
  {
    icon: BarChart3,
    title: 'Telemetri & Laporan Ekspor',
    desc: 'Dashboard analitik kehadiran 14 hari, audit log keamanan, serta ekspor rekap CSV dan Excel.',
  },
]
</script>
