import { defineStore } from 'pinia'
import { ref } from 'vue'
import { fetchHealth } from '../api/health'

export const useConnectionStore = defineStore('connection', () => {
  const state = ref<'idle' | 'checking' | 'online' | 'offline'>('idle')

  async function check() {
    if (state.value === 'checking') return

    state.value = 'checking'
    try {
      await fetchHealth()
      state.value = 'online'
    } catch {
      state.value = 'offline'
    }
  }

  return { state, check }
})
