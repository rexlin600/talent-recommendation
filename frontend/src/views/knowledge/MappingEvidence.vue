<script setup lang="ts">
import { parsingApi } from '../../api/parsing'
import { computed, onBeforeUnmount, ref, watch } from 'vue'
import { type ParseEvidence } from '../../api/resumes'
import { ApiError, apiErrorMessage } from '../../api/client'
import type { MappingOccurrence } from '../../api/mappings'

const props = defineProps<{ item: MappingOccurrence }>()
const open = ref(false)
const busy = ref(false)
const failed = ref('')
const evidence = ref<ParseEvidence['evidence']>()
let request: AbortController | undefined
const matches = computed(() => evidence.value?.filter(entry => entry.field === props.item.sourceField) ?? [])
async function load() {
  if (!props.item.resumeId || !props.item.parseTaskId || busy.value || evidence.value) return
  request?.abort()
  const current = new AbortController()
  request = current
  busy.value = true
  failed.value = ''
  try {
    const data = await parsingApi.evidence(
      'resume',
      props.item.resumeId,
      props.item.parseTaskId,
      current.signal,
    )
    if (!current.signal.aborted)
      evidence.value = data.evidence.filter(entry => entry.field === props.item.sourceField)
  } catch (error) {
    if (current.signal.aborted) return
    if (error instanceof ApiError && error.status === 404) evidence.value = []
    else failed.value = apiErrorMessage(error, '证据加载失败。')
  } finally {
    if (!current.signal.aborted) busy.value = false
  }
}
watch(
  () => props.item.id,
  () => {
    request?.abort()
    open.value = false
    busy.value = false
    failed.value = ''
    evidence.value = undefined
  },
)
onBeforeUnmount(() => request?.abort())
function toggle() {
  open.value = !open.value
  if (open.value) void load()
}
</script>
<template>
  <div v-if="item.resumeId && item.parseTaskId" class="field-evidence">
    <button type="button" class="text-button" :aria-expanded="open" @click="toggle">原文证据</button>
    <div v-if="open" class="quotes">
      <span v-if="busy">正在读取…</span>
      <span v-else-if="failed" role="alert"
        >{{ failed }} <button type="button" class="text-button" @click="load">重试</button></span
      >
      <template v-else-if="matches.length"
        ><blockquote v-for="(entry, index) in matches" :key="index">
          {{ entry.quote }}<cite>{{ entry.location }}</cite>
        </blockquote></template
      >
      <span v-else>本次解析没有记录该字段的引文。</span>
    </div>
  </div>
</template>
<style scoped>
.field-evidence {
  margin-top: 2px;
}
.field-evidence button {
  font-size: var(--font-size-caption);
}
.quotes {
  margin-block: 5px;
  padding: 7px 9px;
  background: var(--desk);
  border-inline-start: 3px solid var(--candidate-blue);
  font-size: var(--font-size-body);
  color: var(--ink);
  overflow-wrap: anywhere;
}
blockquote {
  margin: 0;
  white-space: pre-wrap;
}
blockquote + blockquote {
  margin-block-start: 6px;
  padding-block-start: 6px;
  border-block-start: 1px solid var(--rule);
}
cite {
  display: block;
  margin-block-start: 3px;
  color: var(--quiet);
  font-style: normal;
  font-size: var(--font-size-caption);
}
</style>
