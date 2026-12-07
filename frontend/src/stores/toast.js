import { defineStore } from 'pinia'
import { ref } from 'vue'

let counter = 0

export const useToastStore = defineStore('toast', () => {
  const items = ref([])

  function push({ title = '', message, type = 'info', duration = 4500 }) {
    const id = ++counter
    items.value.push({ id, title, message, type })
    if (duration > 0) {
      setTimeout(() => remove(id), duration)
    }
    return id
  }

  function remove(id) {
    items.value = items.value.filter((item) => item.id !== id)
  }

  return {
    items,
    push,
    remove,
    success: (message, title = 'Berhasil') => push({ title, message, type: 'success' }),
    error: (message, title = 'Gagal') => push({ title, message, type: 'error', duration: 6000 }),
    warning: (message, title = 'Perhatian') => push({ title, message, type: 'warning', duration: 5000 }),
    info: (message, title = 'Informasi') => push({ title, message, type: 'info' }),
  }
})
