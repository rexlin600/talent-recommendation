<script setup lang="ts">
import { onUnmounted, ref, watch } from 'vue'
import { apiErrorMessage } from '../../api/client'
import { factReview, type Review, type ReviewPage } from '../../api/factReview'
import RecordDrawer from '../../components/management/RecordDrawer.vue'
import RecordLink from '../../components/management/RecordLink.vue'
import { sections } from './parallelPresentation'
import FactReviewForm from './FactReviewForm.vue'

const props = defineProps<{ talentId?: string }>()
const emit = defineEmits<{ close: [changed: boolean] }>()
const states = {
  pending: '待审核',
  approved: '待发布',
  published: '已发布',
  rejected: '已驳回',
  revoked: '已撤回',
  invalid: '已失效',
}
const state = ref<Review['state']>('pending')
const data = ref<ReviewPage>()
const loading = ref(false)
const busy = ref(false)
const notice = ref('')
const error = ref('')
const editing = ref('')
let changed = false
let controller: AbortController | undefined
const title = (part: string) => data.value?.definitions.find(d => d.part === part)?.title
async function load(more = false) {
  controller?.abort()
  const current = (controller = new AbortController())
  editing.value = ''
  loading.value = true
  error.value = ''
  if (!more) data.value = undefined
  try {
    const page = await factReview.list(
      { talentId: props.talentId, state: state.value, cursor: data.value?.nextCursor ?? undefined },
      current.signal,
    )
    if (!current.signal.aborted)
      data.value = { ...page, items: [...(data.value?.items ?? []), ...page.items] }
  } catch (cause) {
    if (!current.signal.aborted) error.value = apiErrorMessage(cause, '暂时无法读取个人事实。')
  } finally {
    if (!current.signal.aborted) loading.value = false
  }
}
function saved(item: Review) {
  notice.value = '审核已提交 · ' + states[item.state]
  changed ||= item.state !== 'rejected'
  void load()
}
watch(
  [state, () => props.talentId],
  () => {
    notice.value = ''
    void load()
  },
  { immediate: true },
)
onUnmounted(() => controller?.abort())
</script>

<template>
  <RecordDrawer
    open
    expandable
    title="人才事实审核"
    :subtitle="talentId ? '当前人才' : '全部可审核人才'"
    @close="!busy && emit('close', changed)"
  >
    <div class="review-list">
      <header>
        <label
          >审核状态
          <select v-model="state" :disabled="busy">
            <option v-for="(label, key) in states" :key="key" :value="key">{{ label }}</option>
          </select></label
        >
        <button class="text-button" type="button" :disabled="loading || busy" @click="load()">
          重新读取
        </button>
      </header>
      <p>只确认本人材料中有依据的事实。审核不更改岗位分值，也不会把客户偏好写进人才画像。</p>
      <p v-if="notice" role="status">{{ notice }}</p>
      <p v-if="error" class="warning" role="alert">{{ error }}</p>
      <p v-if="!loading && !error && !data?.items.length">暂无{{ states[state] }}的事实。</p>
      <article v-for="item in data?.items" :key="item.id">
        <header>
          <RecordLink :to="{ name: 'talents', query: { id: item.talentId } }"
            >人才 #{{ item.talentId }}</RecordLink
          >
          <span>{{ sections[item.section] }} · 第 {{ item.revision }} 版</span>
          <strong>{{ states[item.state] }}</strong>
        </header>
        <h4 v-if="item.description">{{ item.description }}</h4>
        <blockquote>{{ item.evidence || '当前记录无可展示的原文。' }}</blockquote>
        <p v-if="item.value">
          {{ title(item.value.part) }} ·
          {{ item.value.valueCode ?? item.value.valueNum ?? item.value.valueDate ?? '已核实' }}
        </p>
        <p v-if="item.reason">审核理由 · {{ item.reason }}</p>
        <FactReviewForm
          v-if="data && editing === item.id"
          :entry="item"
          :definitions="data.definitions"
          @loading="busy = $event"
          @saved="saved"
          @cancel="editing = ''"
        />
        <button
          v-else-if="['pending', 'approved', 'published'].includes(item.state)"
          class="text-button"
          type="button"
          :disabled="!!editing || loading || busy"
          @click="editing = item.id"
        >
          {{ item.state === 'pending' ? '核实与审核' : '撤回事实' }}
        </button>
      </article>
      <p v-if="loading" role="status">正在核对来源…</p>
      <button
        v-else-if="data?.nextCursor"
        type="button"
        class="register-button"
        :disabled="!!editing || busy"
        @click="load(true)"
      >
        加载更多
      </button>
    </div>
  </RecordDrawer>
</template>
<style scoped>
.review-list {
  padding: 20px;
  overflow-wrap: anywhere;
}
header {
  display: flex;
  align-items: center;
  gap: 12px;
  flex-wrap: wrap;
}
header strong {
  margin-left: auto;
  color: var(--accent);
}
select {
  padding: 6px 12px;
  border: 1px solid var(--control-border);
  background: var(--paper);
  color: var(--ink);
}
article {
  margin: 12px 0;
  border-top: 1px solid var(--rule);
  padding-top: 14px;
}
h4 {
  margin: 10px 0;
}
p,
blockquote {
  color: var(--quiet);
}
blockquote {
  margin: 10px 0;
  padding: 4px 10px;
  border-left: 2px solid var(--rule);
}
.warning {
  color: var(--candidate-red);
}
</style>
