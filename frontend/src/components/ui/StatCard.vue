<template>
  <div class="saas-card-interactive p-5">
    <div class="flex items-start justify-between gap-3">
      <div class="min-w-0">
        <p class="editorial-micro leading-snug">{{ label }}</p>
        <p class="mt-2 font-mono text-2xl font-black tracking-tight" :class="valueClasses">
          {{ value }}
        </p>
        <p v-if="subtitle" class="mt-1.5 text-[11px] font-medium text-zinc-500 dark:text-[#71717a]">
          {{ subtitle }}
        </p>
      </div>
      <div
        class="flex h-10 w-10 shrink-0 items-center justify-center rounded-xl border"
        :class="toneClasses"
      >
        <component :is="icon" class="h-4 w-4" />
      </div>
    </div>
  </div>
</template>

<script setup>
import { computed } from 'vue'

const props = defineProps({
  label: { type: String, required: true },
  value: { type: [String, Number], required: true },
  subtitle: { type: String, default: '' },
  icon: { type: [Object, Function], required: true },
  tone: { type: String, default: 'indigo' },
})

const toneClasses = computed(() => {
  const map = {
    indigo: 'border-teal-500/25 bg-teal-500/10 text-teal-600 dark:border-[#2dd4bf]/20 dark:bg-[#2dd4bf]/10 dark:text-[#2dd4bf]',
    teal: 'border-teal-500/25 bg-teal-500/10 text-teal-600 dark:border-[#2dd4bf]/20 dark:bg-[#2dd4bf]/10 dark:text-[#2dd4bf]',
    emerald: 'border-emerald-500/25 bg-emerald-500/10 text-emerald-600 dark:border-emerald-400/20 dark:bg-emerald-500/10 dark:text-emerald-400',
    amber: 'border-amber-500/25 bg-amber-500/10 text-amber-600 dark:border-amber-400/20 dark:bg-amber-500/10 dark:text-amber-400',
    rose: 'border-red-500/25 bg-red-500/10 text-red-600 dark:border-red-400/20 dark:bg-red-500/10 dark:text-red-400',
    slate: 'border-zinc-200 bg-zinc-100 text-zinc-600 dark:border-white/10 dark:bg-white/[0.04] dark:text-[#a1a1aa]',
  }
  return map[props.tone] || map.indigo
})

const valueClasses = computed(() => {
  const map = {
    indigo: 'text-teal-700 dark:text-[#2dd4bf]',
    teal: 'text-teal-700 dark:text-[#2dd4bf]',
    emerald: 'text-emerald-700 dark:text-emerald-400',
    amber: 'text-amber-700 dark:text-amber-400',
    rose: 'text-red-700 dark:text-red-400',
    slate: 'text-zinc-900 dark:text-[#f5f5f4]',
  }
  return map[props.tone] || 'text-zinc-900 dark:text-[#f5f5f4]'
})
</script>
