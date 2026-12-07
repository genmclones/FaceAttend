<template>
  <Teleport to="body">
    <Transition
      enter-active-class="transition duration-200 ease-out"
      enter-from-class="opacity-0"
      enter-to-class="opacity-100"
      leave-active-class="transition duration-150 ease-in"
      leave-from-class="opacity-100"
      leave-to-class="opacity-0"
    >
      <div
        v-if="open"
        class="fixed inset-0 z-50 flex items-center justify-center bg-black/75 p-4 backdrop-blur-sm"
        @click.self="$emit('close')"
      >
        <div class="bezel-outer flex max-h-[90vh] w-full flex-col" :class="maxWidthClass">
          <div class="bezel-inner flex max-h-full flex-col overflow-hidden">
            <div class="flex items-center justify-between border-b border-zinc-200/80 px-6 py-4 dark:border-white/[0.06]">
              <div>
                <h3 class="text-base font-extrabold tracking-tight text-zinc-900 dark:text-[#f5f5f4]">{{ title }}</h3>
                <p v-if="subtitle" class="mt-0.5 font-mono text-[11px] text-zinc-500 dark:text-[#71717a]">{{ subtitle }}</p>
              </div>
              <button
                type="button"
                class="cursor-pointer rounded-full border border-transparent p-1.5 text-zinc-400 transition-colors hover:border-zinc-200 hover:bg-zinc-100 hover:text-zinc-700 dark:hover:border-white/10 dark:hover:bg-white/[0.06] dark:hover:text-[#f5f5f4]"
                @click="$emit('close')"
              >
                <X class="h-4 w-4" />
              </button>
            </div>

            <div class="overflow-y-auto px-6 py-5">
              <slot />
            </div>

            <div
              v-if="$slots.footer"
              class="flex items-center justify-end gap-2.5 border-t border-zinc-200/80 bg-zinc-50/70 px-6 py-3.5 dark:border-white/[0.06] dark:bg-[#0c0c0b]/70"
            >
              <slot name="footer" />
            </div>
          </div>
        </div>
      </div>
    </Transition>
  </Teleport>
</template>

<script setup>
import { computed, onBeforeUnmount, watch } from 'vue'
import { X } from 'lucide-vue-next'

const props = defineProps({
  open: { type: Boolean, default: false },
  title: { type: String, required: true },
  subtitle: { type: String, default: '' },
  size: { type: String, default: 'md' },
})

const emit = defineEmits(['close'])

const maxWidthClass = computed(() => {
  const map = { sm: 'max-w-md', md: 'max-w-xl', lg: 'max-w-3xl', xl: 'max-w-5xl' }
  return map[props.size] || map.md
})

function onKey(e) {
  if (e.key === 'Escape' && props.open) emit('close')
}

watch(
  () => props.open,
  (val) => {
    if (val) window.addEventListener('keydown', onKey)
    else window.removeEventListener('keydown', onKey)
  }
)

onBeforeUnmount(() => window.removeEventListener('keydown', onKey))
</script>
