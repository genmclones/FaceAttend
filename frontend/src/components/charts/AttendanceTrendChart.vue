<template>
  <div class="h-72 w-full">
    <Bar :data="chartData" :options="chartOptions" />
  </div>
</template>

<script setup>
import { computed } from 'vue'
import { Bar } from 'vue-chartjs'
import {
  BarElement,
  CategoryScale,
  Chart as ChartJS,
  Legend,
  LinearScale,
  Title,
  Tooltip,
} from 'chart.js'
import { useThemeStore } from '@/stores/theme'

ChartJS.register(CategoryScale, LinearScale, BarElement, Title, Tooltip, Legend)

const props = defineProps({
  series: { type: Array, default: () => [] },
})

const theme = useThemeStore()

const chartData = computed(() => ({
  labels: props.series.map((p) => p.label),
  datasets: [
    {
      label: 'Hadir Tepat Waktu',
      data: props.series.map((p) => p.present),
      backgroundColor: '#2dd4bf',
      borderRadius: 6,
      maxBarThickness: 26,
    },
    {
      label: 'Terlambat',
      data: props.series.map((p) => p.late),
      backgroundColor: '#fbbf24',
      borderRadius: 6,
      maxBarThickness: 26,
    },
  ],
}))

const chartOptions = computed(() => {
  const tickColor = theme.isDark ? '#71717a' : '#52525b'
  const gridColor = theme.isDark ? 'rgba(255,255,255,0.06)' : 'rgba(24,24,27,0.08)'
  return {
    responsive: true,
    maintainAspectRatio: false,
    plugins: {
      legend: {
        position: 'top',
        align: 'end',
        labels: {
          color: theme.isDark ? '#a1a1aa' : '#3f3f46',
          usePointStyle: true,
          boxWidth: 8,
          font: { size: 11, family: 'Outfit, sans-serif', weight: '600' },
        },
      },
      tooltip: {
        backgroundColor: theme.isDark ? '#0c0c0b' : '#18181b',
        borderColor: 'rgba(255,255,255,0.1)',
        borderWidth: 1,
        padding: 10,
        cornerRadius: 10,
        titleFont: { family: 'Outfit, sans-serif', weight: '700' },
        bodyFont: { family: 'JetBrains Mono, monospace', size: 11 },
      },
    },
    scales: {
      x: {
        stacked: true,
        grid: { display: false },
        ticks: { color: tickColor, font: { size: 10, family: 'JetBrains Mono, monospace' } },
      },
      y: {
        stacked: true,
        beginAtZero: true,
        ticks: {
          stepSize: 1,
          precision: 0,
          color: tickColor,
          font: { size: 10, family: 'JetBrains Mono, monospace' },
        },
        grid: { color: gridColor },
      },
    },
  }
})
</script>
