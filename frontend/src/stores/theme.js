import { defineStore } from 'pinia'
import { ref } from 'vue'

export const useThemeStore = defineStore('theme', () => {
  const stored = localStorage.getItem('fa_theme')
  const isDark = ref(stored ? stored === 'dark' : true)

  function applyTheme() {
    if (typeof document !== 'undefined') {
      document.documentElement.classList.toggle('dark', isDark.value)
    }
  }

  function toggle() {
    isDark.value = !isDark.value
    localStorage.setItem('fa_theme', isDark.value ? 'dark' : 'light')
    applyTheme()
  }

  applyTheme()

  return { isDark, toggle, applyTheme }
})
