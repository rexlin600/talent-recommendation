import { computed, ref, watch } from 'vue'

export function useRegister<T>(filtered: () => T[], belongs: (row: T, state: string) => boolean) {
  const tab = ref('')
  const page = ref(1)
  const pageSize = ref(window.matchMedia('(width > 880px) and (min-height: 1000px)').matches ? 20 : 10)
  const candidates = computed(filtered)
  const rows = computed(() => tab.value ? candidates.value.filter(row => belongs(row, tab.value)) : candidates.value)
  const count = (state: string) => state ? candidates.value.filter(row => belongs(row, state)).length : candidates.value.length
  const pages = computed(() => Math.max(1, Math.ceil(rows.value.length / pageSize.value)))
  const visible = computed(() => rows.value.slice((page.value - 1) * pageSize.value, page.value * pageSize.value))
  watch([tab, pageSize], () => { page.value = 1 })
  watch(pages, value => { page.value = Math.min(value, page.value) })
  return { tab, page, pageSize, rows, count, visible }
}

export interface FilterField {
  key: string
  label: string
  placeholder?: string
  hint?: string
  type?: 'number' | 'search'
  options?: string[]
  formatValue?: (value: string) => string
}
