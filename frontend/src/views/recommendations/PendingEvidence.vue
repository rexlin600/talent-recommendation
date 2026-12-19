<script setup lang="ts">
import { onUnmounted, ref, watch } from 'vue'
import RecordDrawer from '../../components/management/RecordDrawer.vue'
import RecordLink from '../../components/management/RecordLink.vue'
import { request, apiErrorMessage } from '../../api/client'
import type { components } from '../../api/schema'
import DecisionEvidence from './DecisionEvidence.vue'
const props = defineProps<{ job: string; run: string; canReview?: boolean }>()
defineEmits<{ close: []; review: [id: string] }>()
const page = ref<components['schemas']['Page_ReviewCandidate_']>()
const error = ref('')
const loading = ref(false)
let active: AbortController | undefined
async function load(pageNo: number) {
  active?.abort()
  const controller = (active = new AbortController())
  loading.value = true
  error.value = ''
  page.value = undefined
  try {
    const data = await request<components['schemas']['Page_ReviewCandidate_']>(
      '/jobs/' + encodeURIComponent(props.job) + '/review-candidates',
      {
        signal: controller.signal,
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ pageNo, pageSize: 10, runId: props.run }),
      },
      '/v1/recommendations',
    )
    if (!controller.signal.aborted) page.value = data
  } catch (e) {
    if (!controller.signal.aborted) error.value = apiErrorMessage(e, '待核结果读取失败，请重新读取岗位。')
  } finally {
    if (!controller.signal.aborted) loading.value = false
  }
}
watch(
  () => [props.job, props.run],
  () => void load(1),
  { immediate: true },
)
onUnmounted(() => active?.abort())
</script>
<template>
  <RecordDrawer
    open
    expandable
    title="职责待核实"
    subtitle="以下人才已参与排名，包含正式推荐和候补。未核实的职责不计分。"
    @close="$emit('close')"
  >
    <section class="checks">
      <p v-if="loading" role="status">正在核对来源…</p>
      <p v-else-if="error" role="alert">{{ error }}</p>
      <template v-else-if="page">
        <p v-if="!page.list.length">没有待核记录。</p>
        <article v-for="row in page.list" :key="row.talentId">
          <header>
            <RecordLink :to="{ name: 'talents', query: { id: row.talentId } }">{{
              row.displayName || '查看人才'
            }}</RecordLink>
            <b>{{ row.status === 'incomplete' ? '材料缺件' : '待核实' }}</b>
            <button v-if="canReview" type="button" class="text-button" @click="$emit('review', row.talentId)">
              核对事实
            </button>
          </header>
          <p>{{ row.reason }}</p>
          <div v-for="item in row.items" :key="item.requirementId">
            <strong
              ><template v-if="item.keyGroup">重点组 {{ item.keyGroup }} · </template>{{ item.label }}</strong
            >
            <p>{{ item.reason }}</p>
            <DecisionEvidence :refs="item.evidenceRefs" :talent="row.talentId" />
          </div>
        </article>
        <nav v-if="page.total > page.pageSize">
          <button
            type="button"
            class="text-button"
            :disabled="page.pageNo === 1"
            @click="load(page.pageNo - 1)"
          >
            上一页
          </button>
          第 {{ page.pageNo }} 页 · 共 {{ page.total }} 人
          <button
            type="button"
            class="text-button"
            :disabled="page.pageNo * page.pageSize >= page.total"
            @click="load(page.pageNo + 1)"
          >
            下一页
          </button>
        </nav>
      </template>
    </section>
  </RecordDrawer>
</template>
<style scoped>
.checks {
  padding: 0 20px 16px;
  overflow-wrap: anywhere;
}
article {
  border-bottom: 1px solid var(--rule);
  padding: 16px 0;
}
p {
  margin: 6px 0;
  color: var(--quiet);
}
header,
nav {
  display: flex;
  align-items: center;
  gap: 12px;
}
nav {
  justify-content: center;
  margin-top: 12px;
}
header button {
  margin-left: auto;
}
b {
  color: var(--candidate-orange);
}
</style>
