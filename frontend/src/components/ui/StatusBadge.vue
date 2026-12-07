<template>
  <span
    class="inline-flex whitespace-nowrap items-center gap-1.5 rounded-full border px-2.5 py-0.5 font-mono text-[10px] font-bold uppercase tracking-wider"
    :class="classes"
  >
    <span class="h-1.5 w-1.5 rounded-full" :class="dotClass" />
    {{ label }}
  </span>
</template>

<script setup>
import { computed } from 'vue'

const props = defineProps({
  status: { type: String, required: true },
})

const config = computed(() => {
  const map = {
    present: {
      label: 'Hadir',
      classes: 'border-emerald-500/25 bg-emerald-500/10 text-emerald-700 dark:border-emerald-400/20 dark:bg-emerald-500/10 dark:text-emerald-400',
      dot: 'bg-emerald-500 dark:bg-emerald-400',
    },
    late: {
      label: 'Terlambat',
      classes: 'border-amber-500/25 bg-amber-500/10 text-amber-700 dark:border-amber-400/20 dark:bg-amber-500/10 dark:text-amber-400',
      dot: 'bg-amber-500 dark:bg-amber-400',
    },
    absent: {
      label: 'Tidak Hadir',
      classes: 'border-red-500/25 bg-red-500/10 text-red-700 dark:border-red-400/20 dark:bg-red-500/10 dark:text-red-400',
      dot: 'bg-red-500 dark:bg-red-400',
    },
    excused: {
      label: 'Izin',
      classes: 'border-sky-500/25 bg-sky-500/10 text-sky-700 dark:border-sky-400/20 dark:bg-sky-500/10 dark:text-sky-400',
      dot: 'bg-sky-500 dark:bg-sky-400',
    },
    active: {
      label: 'Aktif',
      classes: 'border-emerald-500/25 bg-emerald-500/10 text-emerald-700 dark:border-emerald-400/20 dark:bg-emerald-500/10 dark:text-emerald-400',
      dot: 'bg-emerald-500 dark:bg-emerald-400',
    },
    inactive: {
      label: 'Nonaktif',
      classes: 'border-red-500/25 bg-red-500/10 text-red-700 dark:border-red-400/20 dark:bg-red-500/10 dark:text-red-400',
      dot: 'bg-red-500 dark:bg-red-400',
    },
    registered: {
      label: 'Terdaftar',
      classes: 'border-teal-500/30 bg-teal-500/10 text-teal-700 dark:border-[#2dd4bf]/25 dark:bg-[#2dd4bf]/10 dark:text-[#2dd4bf]',
      dot: 'bg-teal-600 dark:bg-[#2dd4bf]',
    },
    unregistered: {
      label: 'Belum Daftar',
      classes: 'border-amber-500/25 bg-amber-500/10 text-amber-700 dark:border-amber-400/20 dark:bg-amber-500/10 dark:text-amber-400',
      dot: 'bg-amber-500 dark:bg-amber-400',
    },
    success: {
      label: 'Berhasil',
      classes: 'border-emerald-500/25 bg-emerald-500/10 text-emerald-700 dark:border-emerald-400/20 dark:bg-emerald-500/10 dark:text-emerald-400',
      dot: 'bg-emerald-500 dark:bg-emerald-400',
    },
    failure: {
      label: 'Gagal',
      classes: 'border-red-500/25 bg-red-500/10 text-red-700 dark:border-red-400/20 dark:bg-red-500/10 dark:text-red-400',
      dot: 'bg-red-500 dark:bg-red-400',
    },
    warning: {
      label: 'Peringatan',
      classes: 'border-amber-500/25 bg-amber-500/10 text-amber-700 dark:border-amber-400/20 dark:bg-amber-500/10 dark:text-amber-400',
      dot: 'bg-amber-500 dark:bg-amber-400',
    },
  }
  return (
    map[props.status] || {
      label: props.status,
      classes: 'border-zinc-300 bg-zinc-100 text-zinc-700 dark:border-white/10 dark:bg-white/[0.04] dark:text-[#a1a1aa]',
      dot: 'bg-zinc-400',
    }
  )
})

const label = computed(() => config.value.label)
const classes = computed(() => config.value.classes)
const dotClass = computed(() => config.value.dot)
</script>
