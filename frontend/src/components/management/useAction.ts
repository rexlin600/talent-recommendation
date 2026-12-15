import { onUnmounted, ref } from 'vue'

export function useAction() {
  const error = ref('')
  const busy = ref(false)
  const notice = ref('')
  let timer: ReturnType<typeof setTimeout>
  onUnmounted(() => clearTimeout(timer))

  async function run(action: () => Promise<void>, success: string) {
    if (busy.value) return
    busy.value = true
    error.value = ''
    try {
      await action()
      notice.value = success
      clearTimeout(timer)
      timer = setTimeout(() => {
        notice.value = ''
      }, 3200)
    } catch (cause) {
      error.value = cause instanceof Error ? cause.message : '操作失败，请重试。'
    } finally {
      busy.value = false
    }
  }

  return { error, busy, notice, run }
}
