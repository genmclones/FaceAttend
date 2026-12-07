<template>
  <div class="relative flex h-64 items-center justify-center">
    <Doughnut :data="chartData" :options="chartOptions" />
    <div class="pointer-events-none absolute inset-0 flex flex-col items-center justify-center pb-6">
      <span class="font-mono text-2xl font-black text-teal-700 dark:text-[#2dd4bf]">{{ rate }}%</span>
      <span class="font-mono text-[9px] font-bold uppercase tracking-widest text-zinc-500 dark:text-[#71717a]">
        Kehadiran
      </span>
    </div>
  </div>
</template>

<script setup>
import { computed } from 'vue'
import { Doughnut } from 'vue-chartjs'
import { ArcElement, Chart as ChartJS, Legend, Tooltip } from 'chart.js'
import { useThemeStore } from '@/stores/theme'

ChartJS.register(ArcElement, Tooltip, Legend)

const props = defineProps({
  present: { type: Number, default: 0 },
  late: { type: Number, default: 0 },
  notCheckedIn: { type: Number, default: 0 },
  rate: { type: Number, default: 0 },
})

const theme = useThemeStore()

const chartData = computed(() => ({
  labels: ['Hadir', 'Terlambat', 'Belum Absen'],
  datasets: [
    {
      data: [props.present, props.late, props.notCheckedIn],
      backgroundColor: ['#2dd4bf', '#fbbf24', theme.isDark ? '#1e1e1c' : '#e4e4e7'],
      borderWidth: 0,
      hoverOffset: 4,
    },
  ],
}))

const chartOptions = computed(() => ({
  responsive: true,
  maintainAspectRatio: false,
  cutout: '74%',
  plugins: {
    legend: {
      position: 'bottom',
      labels: {
        color: theme.isDark ? '#a1a1aa' : '#52525b',
        usePointStyle: true,
        padding: 14,
        font: { size: 11, family: 'Outfit, sans-serif', weight: '600' },
      },
    },
    tooltip: {
      backgroundColor: theme.isDark ? '#0c0c0b' : '#18181b',
      borderColor: 'rgba(255,255,255,0.1)',
      borderWidth: 1,
      cornerRadius: 10,
      bodyFont: { family: 'JetBrains Mono, monospace', size: 11 },
    },
  },
}))
</script>
