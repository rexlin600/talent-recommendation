import { ref, watch, type WatchSource } from 'vue'
import { apiErrorMessage } from '../api/client'
import { operationRecordsApi } from '../api/operationRecords'
import type { components } from '../api/schema'

/** Operation logs are loaded on demand and never kept across record changes. */
export function useOperationRecords(
  purpose: 'resume' | 'job',
  id: WatchSource<string>,
  active: WatchSource<boolean>,
  refresh: WatchSource<string | number | undefined>,
) {
  const records = ref<components['schemas']['OperationRecord'][]>([])
  const error = ref('')
  const loading = ref(false)

  watch(
    [id, active, refresh],
    ([recordId, visible], _, onCleanup) => {
      records.value = []
      error.value = ''
      loading.value = visible
      if (!visible) return
      const controller = new AbortController()
      onCleanup(() => controller.abort())
      void operationRecordsApi
        .list(purpose, recordId, controller.signal)
        .then(items => {
          if (!controller.signal.aborted) records.value = items
        })
        .catch(cause => {
          if (!controller.signal.aborted) error.value = apiErrorMessage(cause, '无法读取操作记录。')
        })
        .finally(() => {
          if (!controller.signal.aborted) loading.value = false
        })
    },
    { immediate: true },
  )
  return { records, error, loading }
}
