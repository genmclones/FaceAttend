<template>
  <div class="relative flex min-h-screen flex-col overflow-x-hidden bg-[#f8faf9] text-zinc-900 transition-colors duration-300 dark:bg-[#050505] dark:text-[#f5f5f4]">
    <!-- Top Bar -->
    <header class="sticky top-0 z-40 border-b border-zinc-200/80 bg-[#f8faf9]/85 backdrop-blur-xl transition-colors duration-300 dark:border-white/[0.06] dark:bg-[#050505]/85">
      <div class="mx-auto flex h-16 max-w-6xl items-center justify-between px-4 sm:px-6">
        <RouterLink
          to="/"
          title="Kembali ke Beranda"
          class="inline-flex items-center gap-2.5 rounded-full border border-zinc-200/90 bg-white/90 px-3.5 py-1.5 shadow-xs transition-premium hover:border-teal-500/40 dark:border-white/10 dark:bg-white/[0.04] dark:shadow-none dark:hover:border-[#2dd4bf]/35"
        >
          <span class="h-2 w-2 rounded-full bg-teal-600 animate-pulse shadow-[0_0_8px_rgba(45,212,191,0.75)] dark:bg-[#2dd4bf]" />
          <span class="font-sans text-xs font-black uppercase tracking-tighter text-zinc-900 dark:text-[#f5f5f4]">FACEATTEND</span>
          <span class="font-mono text-[9px] font-bold uppercase tracking-widest text-teal-600 dark:text-[#2dd4bf]">PRO</span>
        </RouterLink>

        <div class="flex items-center gap-2 sm:gap-3">
          <nav
            class="flex items-center gap-1 rounded-full border border-zinc-200/90 bg-white/85 p-1 shadow-xs backdrop-blur-md dark:border-white/10 dark:bg-white/[0.04] dark:shadow-none"
            aria-label="Navigasi Autentikasi"
          >
            <RouterLink
              to="/login"
              class="rounded-full px-3 py-1.5 text-xs font-semibold transition-premium"
              :class="
                route.name === 'login'
                  ? 'bg-teal-600 text-white shadow-xs dark:bg-[#2dd4bf] dark:text-[#050505]'
                  : 'text-zinc-600 hover:text-zinc-900 dark:text-[#a1a1aa] dark:hover:text-[#f5f5f4]'
              "
            >
              Masuk
            </RouterLink>
            <RouterLink
              to="/register"
              class="rounded-full px-3 py-1.5 text-xs font-semibold transition-premium"
              :class="
                route.name === 'register'
                  ? 'bg-teal-600 text-white shadow-xs dark:bg-[#2dd4bf] dark:text-[#050505]'
                  : 'text-zinc-600 hover:text-zinc-900 dark:text-[#a1a1aa] dark:hover:text-[#f5f5f4]'
              "
            >
              Daftar
            </RouterLink>
          </nav>

          <button
            type="button"
            class="flex h-9 w-9 cursor-pointer items-center justify-center rounded-full border border-zinc-200/90 bg-white text-zinc-600 transition-premium hover:border-teal-500/40 hover:text-teal-600 dark:border-white/10 dark:bg-white/[0.04] dark:text-[#a1a1aa] dark:hover:border-[#2dd4bf]/40 dark:hover:text-[#2dd4bf]"
            :title="theme.isDark ? 'Mode Terang' : 'Mode Gelap'"
            @click="theme.toggle()"
          >
            <Sun v-if="theme.isDark" class="h-4 w-4" />
            <Moon v-else class="h-4 w-4" />
          </button>
        </div>
      </div>
    </header>

    <!-- Single Centered Auth Container (No Split Screen) -->
    <main class="relative flex flex-1 items-center justify-center overflow-hidden px-4 py-10 sm:px-6">
      <div
        class="pointer-events-none absolute right-10 top-8 h-[380px] w-[380px] rounded-full bg-teal-500/12 blur-[140px] animate-pulse dark:bg-[#2dd4bf]/[0.06]"
      />
      <div
        class="pointer-events-none absolute bottom-8 left-10 h-[280px] w-[280px] rounded-full bg-emerald-500/10 blur-[120px] animate-pulse dark:bg-[#2dd4bf]/[0.04]"
        style="animation-delay: 2s"
      />

      <div class="pointer-events-none absolute left-6 top-6 hidden h-5 w-5 border-l border-t border-zinc-300/80 md:block dark:border-white/10" />
      <div class="pointer-events-none absolute right-6 top-6 hidden h-5 w-5 border-r border-t border-zinc-300/80 md:block dark:border-white/10" />
      <div class="pointer-events-none absolute bottom-6 left-6 hidden h-5 w-5 border-b border-l border-zinc-300/80 md:block dark:border-white/10" />
      <div class="pointer-events-none absolute bottom-6 right-6 hidden h-5 w-5 border-b border-r border-zinc-300/80 md:block dark:border-white/10" />

      <div
        class="relative z-10 mx-auto w-full animate-fade-up"
        :class="route.name === 'register' ? 'max-w-lg' : 'max-w-md'"
      >
        <RouterView />
      </div>
    </main>

    <!-- Footer -->
    <footer class="relative z-10 border-t border-zinc-200/80 px-4 py-5 text-center font-mono text-[10px] tracking-wider text-zinc-500 dark:border-white/[0.06] dark:text-[#71717a]">
      FACEATTEND PRO &mdash; REAL-TIME FACE RECOGNITION ATTENDANCE SYSTEM
    </footer>
  </div>
</template>

<script setup>
import { RouterLink, RouterView, useRoute } from 'vue-router'
import { Moon, Sun } from 'lucide-vue-next'
import { useThemeStore } from '@/stores/theme'

const route = useRoute()
const theme = useThemeStore()
</script>
