<script lang="ts">
import type { InjectionKey } from 'vue'

export type RecordLocation =
  | { name: 'jobs'; query: { id: string; tab?: 'portrait'; requirement?: string } }
  | { name: 'talents'; query: { id: string; tab?: 'comparison'; job?: string } }
  | { name: 'resumes'; query: { id: string; fromTalent?: string; proof?: string } }

export const openRecordKey: InjectionKey<(location: RecordLocation) => void> = Symbol('openRecord')
</script>

<script setup lang="ts">
import { inject } from 'vue'
import { useRouter } from 'vue-router'

const props = defineProps<{ to: RecordLocation }>()
const openRecord = inject(openRecordKey, null)
const router = useRouter()

function open(event: MouseEvent) {
  // Preserve the real URL for copy-link, middle click and opening a separate tab.
  if (
    !openRecord ||
    event.defaultPrevented ||
    event.button !== 0 ||
    event.metaKey ||
    event.ctrlKey ||
    event.shiftKey ||
    event.altKey
  )
    return
  event.preventDefault()
  openRecord(props.to)
}
</script>

<template>
  <a v-if="openRecord" :href="router.resolve(to).href" aria-haspopup="dialog" @click="open"><slot /></a>
  <RouterLink v-else :to="to"><slot /></RouterLink>
</template>
