<script setup lang="ts">
import RecordLink from '../../components/management/RecordLink.vue'
import { onBeforeUnmount, ref, watch } from 'vue'
import { talentApi, talentErrorMessage, type SupplementCandidate } from '../../api/talents'
import { sourceTypeLabels } from './sourceRegister'

const props = defineProps<{ talentId: string }>()
const emit = defineEmits<{ changed: [] }>()
const rows = ref<SupplementCandidate[]>([])
const selected = ref<SupplementCandidate>()
const reason = ref('')
const busy = ref(false)
const error = ref('')
const refresh = ref(0)
let mutation: AbortController | undefined
watch(
  [() => props.talentId, refresh],
  async ([id], _, cleanup) => {
    const request = new AbortController()
    cleanup(() => request.abort())
    rows.value = []
    error.value = ''
    selected.value = undefined
    busy.value = true
    try {
      const result = await talentApi.supplements(id, request.signal)
      if (!request.signal.aborted) rows.value = result
    } catch (cause) {
      if (!request.signal.aborted) error.value = talentErrorMessage(cause, '无法读取补充事实。')
    } finally {
      if (!request.signal.aborted) busy.value = false
    }
  },
  { immediate: true },
)
function select(row: SupplementCandidate) {
  selected.value = row
  reason.value = ''
}
async function save() {
  const row = selected.value
  if (!row || busy.value || !reason.value.trim()) return
  const request = new AbortController()
  mutation = request
  busy.value = true
  error.value = ''
  try {
    await talentApi.decideSupplement(
      props.talentId,
      {
        resumeId: row.resumeId,
        recordId: row.recordId,
        sourceType: row.sourceType,
        contentHash: row.contentHash,
        revision: row.revision,
        supplementId: row.supplementId,
        adopt: !row.supplementId,
        reason: reason.value.trim(),
      },
      request.signal,
    )
    if (!request.signal.aborted) emit('changed')
  } catch (cause) {
    if (!request.signal.aborted) error.value = talentErrorMessage(cause, '无法保存采纳决定。')
  } finally {
    if (!request.signal.aborted) busy.value = false
  }
}
onBeforeUnmount(() => mutation?.abort())
</script>

<template>
  <section class="supplement-review" aria-label="补充事实采纳">
    <h3>补充事实采纳</h3>
    <p v-if="error" role="alert">
      {{ error }} <button type="button" class="text-button" @click="refresh++">刷新</button>
    </p>
    <p v-else-if="!rows.length">{{ busy ? '正在读取补充事实…' : '关联简历暂无可采纳的补充事实。' }}</p>
    <ul v-else>
      <li v-for="row in rows" :key="row.sourceType + row.recordId">
        <div>
          <strong>{{ row.label }}</strong> <span>{{ row.supplementId ? '已采纳' : '待采纳' }}</span>
        </div>
        <p v-if="row.detail">{{ row.detail }}</p>
        <RecordLink :to="{ name: 'resumes', query: { id: row.resumeId, fromTalent: talentId } }">
          {{ sourceTypeLabels[row.sourceType] }} · 简历 #{{ row.resumeId }} · 修订 {{ row.revision }}
        </RecordLink>
        <button type="button" class="text-button" :disabled="busy" @click="select(row)">
          {{ row.supplementId ? '撤销采纳' : '采纳到画像' }}
        </button>
        <form v-if="selected === row" @submit.prevent="save">
          <label
            >{{ row.supplementId ? '撤销理由' : '采纳依据' }}
            <input v-model="reason" maxlength="500" required />
          </label>
          <button type="submit" class="register-button primary" :disabled="busy || !reason.trim()">
            确认{{ row.supplementId ? '撤销' : '采纳' }}
          </button>
          <button type="button" class="register-button" :disabled="busy" @click="selected = undefined">
            取消
          </button>
        </form>
      </li>
    </ul>
  </section>
</template>

<style scoped>
.supplement-review {
  margin-top: 12px;
  padding: 14px;
  border: 1px solid var(--rule);
  border-radius: 8px;
  background: var(--paper);
}
.supplement-review h3 {
  margin: 0;
  font-size: var(--font-size-subheading);
}
.supplement-review ul {
  margin: 8px 0 0;
  padding: 0;
  list-style: none;
}
.supplement-review li {
  padding: 9px 0;
  border-top: 1px solid var(--rule);
  overflow-wrap: anywhere;
}
.supplement-review p {
  margin: 4px 0;
}
.supplement-review a,
.supplement-review span {
  color: var(--quiet);
  font-size: var(--font-size-meta);
}
.supplement-review button {
  margin-inline-start: 6px;
}
.supplement-review form {
  display: flex;
  align-items: end;
  flex-wrap: wrap;
  gap: 6px;
  margin-top: 8px;
}
.supplement-review label {
  display: grid;
  gap: 3px;
}
</style>
