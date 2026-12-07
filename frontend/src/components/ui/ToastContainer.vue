<template>
  <div class="pointer-events-none fixed right-4 top-20 z-[100] flex w-full max-w-sm flex-col gap-2.5">
    <TransitionGroup
      enter-active-class="transition duration-200 ease-out"
      enter-from-class="translate-y-2 opacity-0"
      enter-to-class="translate-y-0 opacity-100"
      leave-active-class="transition duration-150 ease-in"
      leave-from-class="opacity-100"
      leave-to-class="translate-x-4 opacity-0"
    >
      <div
        v-for="item in toast.items"
        :key="item.id"
        class="pointer-events-auto flex items-start gap-3 rounded-2xl border bg-white/95 p-4 shadow-2xl backdrop-blur-xl dark:bg-[#111110]/95"
        :class="borderClass(item.type)"
      >
        <component :is="iconOf(item.type)" class="mt-0.5 h-4 w-4 shrink-0" :class="iconClass(item.type)" />
        <div class="min-w-0 flex-1">
          <p v-if="item.title" class="text-xs font-bold uppercase tracking-wider text-zinc-900 dark:text-[#f5f5f4]">
            {{ item.title }}
          </p>
          <p class="mt-0.5 text-xs leading-relaxed text-zinc-600 dark:text-[#a1a1aa]">{{ item.message }}</p>
        </div>
        <button
          type="button"
          class="cursor-pointer rounded-full p-1 text-zinc-400 hover:bg-zinc-100 hover:text-zinc-700 dark:hover:bg-white/[0.06] dark:hover:text-[#f5f5f4]"
          @click="toast.remove(item.id)"
        >
          <X class="h-3.5 w-3.5" />
        </button>
      </div>
    </TransitionGroup>
  </div>
</template>

<script setup>
import { AlertTriangle, CheckCircle2, Info, X, XCircle } from 'lucide-vue-next'
import { useToastStore } from '@/stores/toast'

const toast = useToastStore()

function iconOf(type) {
  if (type === 'success') return CheckCircle2
  if (type === 'error') return XCircle
  if (type === 'warning') return AlertTriangle
  return Info
}

function iconClass(type) {
  if (type === 'success') return 'text-emerald-600 dark:text-[#2dd4bf]'
  if (type === 'error') return 'text-red-600 dark:text-red-400'
  if (type === 'warning') return 'text-amber-600 dark:text-amber-400'
  return 'text-sky-600 dark:text-[#2dd4bf]'
}

function borderClass(type) {
  if (type === 'success') return 'border-emerald-200 dark:border-[#2dd4bf]/25'
  if (type === 'error') return 'border-red-200 dark:border-red-500/30'
  if (type === 'warning') return 'border-amber-200 dark:border-amber-500/30'
  return 'border-zinc-200 dark:border-white/10'
}
</script>
