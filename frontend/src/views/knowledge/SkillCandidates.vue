<script setup lang="ts">
import { selectRowControl } from './selectRow'
import { Document, Link } from '@element-plus/icons-vue'
import { computed, onBeforeUnmount, ref, useId, watch } from 'vue'
import RecordDrawer from '../../components/management/RecordDrawer.vue'
import DecisionConfirmation from './DecisionConfirmation.vue'
import EntryTermSelect from './EntryTermSelect.vue'
import './knowledge.css'
import type { components } from '../../api/schema'
import { skillKinds as kinds, states } from '../../api/knowledge'
import { request, apiErrorMessage, withQuery } from '../../api/client'

const props = defineProps<{ code?: string }>()
type S = components['schemas']
type Candidate = S['SkillCandidate']
const initialSearch =
  typeof window.history.state?.mappingSearch === 'string'
    ? (window.history.state.mappingSearch as string)
    : ''
const manual = ref(false)
const kind = ref(''),
  state = ref(3),
  typed = ref(initialSearch),
  search = ref(initialSearch),
  page = ref(1),
  tick = ref(0)
const results = ref<S['Page_SkillCandidate_'] | null>(null),
  error = ref(''),
  message = ref(''),
  busy = ref(false)
const batch = ref<string[]>([])
const batchAction = ref<'approve' | 'reject'>()
const selecting = ref(false)
let selectionRequest: AbortController | undefined
const pageCodes = computed(() => results.value?.list.map(row => row.code) ?? [])
const pageSelected = computed(
  () => !!pageCodes.value.length && pageCodes.value.every(code => batch.value.includes(code)),
)
const selectedOnPage = computed(() => results.value?.list.filter(row => batch.value.includes(row.code)) ?? [])
const selectedHere = computed(() => selectedOnPage.value.length > 0)
function clearSelection() {
  selectionRequest?.abort()
  batch.value = []
}
onBeforeUnmount(() => selectionRequest?.abort())
function togglePage(checked: boolean) {
  const selected = new Set(batch.value)
  for (const code of pageCodes.value) {
    if (checked) selected.add(code)
    else selected.delete(code)
  }
  batch.value = [...selected]
}
const pick = ref<Candidate | null>(null),
  action = ref<S['SkillDecision']['action']>('approve'),
  selectedKind = ref<Candidate['kind']>('SKILL')
const formId = useId()
const form = ref<HTMLFormElement>()
const target = ref<S['StandardTerm'][]>([])
const reviewing = computed(() => pick.value?.state === 3)
const needsTarget = computed(() => action.value === 'merge' && !target.value.length)
const endpoint = '/v1/knowledge/operations/skill-candidates'
function queryCandidates(pageNo: number, pageSize: number, signal: AbortSignal) {
  return request<S['Page_SkillCandidate_']>(
    withQuery('', {
      code: props.code,
      kind: kind.value || undefined,
      state: state.value,
      manualOnly: state.value === 3 && manual.value ? 1 : undefined,
      includeUnlinked: state.value === 3 && !manual.value ? 1 : undefined,
      q: search.value || undefined,
      pageNo,
      pageSize,
    }),
    { signal },
    endpoint,
  )
}
watch(
  [manual, kind, state, search, () => props.code],
  () => {
    clearSelection()
    page.value = 1
  },
  { flush: 'sync' },
)
async function selectFiltered() {
  if (busy.value || selecting.value || !results.value?.total || state.value !== 3) return
  const controller = new AbortController()
  selectionRequest = controller
  const expected = results.value.total
  selecting.value = true
  error.value = ''
  try {
    const codes = new Set<string>()
    const size = 100
    for (let number = 1; number <= Math.ceil(expected / size); number++) {
      const result = await queryCandidates(number, size, controller.signal)
      if (controller.signal.aborted) return
      if (result.total !== expected) throw new Error('筛选结果有变化，请刷新后重新全选。')
      for (const item of result.list) codes.add(item.code)
    }
    if (codes.size !== expected) throw new Error('筛选结果有变化，请刷新后重新全选。')
    batch.value = [...codes]
  } catch (e) {
    if (!controller.signal.aborted) error.value = apiErrorMessage(e, '读取全部筛选结果失败')
  } finally {
    if (selectionRequest === controller) {
      selectionRequest = undefined
      selecting.value = false
    }
  }
}
watch(
  [manual, kind, state, search, page, tick, () => props.code],
  async (_, __, cleanup) => {
    const abort = new AbortController()
    cleanup(() => abort.abort())
    results.value = null
    error.value = ''
    pick.value = null
    try {
      const data = await queryCandidates(page.value, 12, abort.signal)
      if (abort.signal.aborted) return
      results.value = data
      if (props.code && results.value?.list[0]) select(results.value.list[0])
      const last = Math.max(1, Math.ceil((results.value?.total || 0) / 12))
      if (page.value > last) page.value = last
    } catch (e) {
      if (!abort.signal.aborted) error.value = apiErrorMessage(e, '技能候选操作失败')
    }
  },
  { immediate: true },
)
const lastPage = computed(() => Math.max(1, Math.ceil((results.value?.total || 0) / 12)))
function select(row: Candidate) {
  pick.value = row
  selectedKind.value = row.kind
  action.value = 'approve'
  target.value = []
  error.value = ''
}
function close() {
  if (busy.value) return
  pick.value = null
  error.value = ''
}
watch([action, selectedKind], () => {
  target.value = []
})
async function decideBatch() {
  const value = batchAction.value
  if (!value || selecting.value || busy.value || !batch.value.length) return
  const items = [...batch.value]
  busy.value = true
  let applied = 0
  let issue = ''
  const conflicts: { code: string; reason: string }[] = []
  try {
    for (let i = 0; i < items.length; i += 100) {
      const result = await request<{ applied: number; conflicts: { code: string; reason: string }[] }>(
        '/batch-decisions',
        {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({ codes: items.slice(i, i + 100), action: value }),
        },
        endpoint,
      )
      applied += result.applied
      conflicts.push(...result.conflicts)
    }
  } catch (e) {
    issue = apiErrorMessage(e, '请刷新后核对未处理的词条')
  } finally {
    busy.value = false
    batchAction.value = undefined
    clearSelection()
    const summary = conflicts
      .slice(0, 3)
      .map(row => row.code + '：' + row.reason)
      .join('；')
    message.value =
      '已处理 ' +
      applied +
      ' / ' +
      items.length +
      ' 个技能候选。' +
      (conflicts.length ? '未处理 ' + conflicts.length + ' 个。' + summary + '。' : '') +
      issue
    tick.value++
  }
}
async function decide() {
  if (!pick.value || !reviewing.value || busy.value || needsTarget.value) return
  busy.value = true
  error.value = ''
  try {
    const result = await request<S['SkillDecisionReceipt']>(
      '/' + encodeURIComponent(pick.value.code) + '/decisions',
      {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          action: action.value,
          kind: selectedKind.value,
          targetCode: action.value === 'merge' ? target.value[0].reference : undefined,
        }),
      },
      endpoint,
    )
    message.value =
      '已处理「' +
      pick.value.label +
      '」 · 已更新 ' +
      result.jobsUpdated +
      ' 个岗位，' +
      result.talentsQueued +
      ' 个人才画像待重建'
    clearSelection()
    tick.value++
  } catch (e) {
    error.value = apiErrorMessage(e, '技能候选操作失败')
  } finally {
    busy.value = false
  }
}
</script>
<template>
  <section class="management-page skills" aria-label="技能候选审核">
    <form class="filters" @submit.prevent="!busy && (search = typed.trim())">
      <label
        >状态<select v-model="state">
          <option :value="3">待审核</option>
          <option :value="1">已启用</option>
          <option :value="2">已停用</option>
        </select></label
      >
      <label v-if="state === 3"><input v-model="manual" type="checkbox" />仅显示有待人工审核来源的词条</label>
      <label
        >技能类型<select v-model="kind">
          <option value="">全部类型</option>
          <option v-for="(text, value) in kinds" :key="value" :value="value">{{ text }}</option>
        </select></label
      >
      <input v-model="typed" type="search" aria-label="搜索技能名称" placeholder="搜索技能名称" />
      <button class="register-button">搜索</button
      ><strong v-if="results">共 {{ results.total }} 个词条</strong>
    </form>
    <div v-if="state === 3 && !code && (results?.list.length || batch.length)" class="filters">
      <label>
        <input
          type="checkbox"
          :checked="pageSelected"
          :indeterminate.prop="selectedHere && !pageSelected"
          :disabled="busy || selecting || !pageCodes.length"
          @change="togglePage(($event.target as HTMLInputElement).checked)"
        />
        全选当前页
      </label>
      <button
        class="text-button"
        type="button"
        :disabled="busy || selecting || !results?.total"
        @click="selectFiltered"
      >
        {{ selecting ? '正在读取全部候选…' : '选择全部筛选结果（' + (results?.total ?? '—') + '）' }}
      </button>
      <button v-if="batch.length" class="text-button" type="button" :disabled="busy" @click="clearSelection">
        清空选择
      </button>
      <strong>已选 {{ batch.length }} 个</strong>
      <button
        class="register-button"
        :disabled="busy || selecting || !batch.length"
        @click="batchAction = 'approve'"
      >
        批量采纳（{{ batch.length }}）
      </button>
      <button
        class="text-button"
        :disabled="busy || selecting || !batch.length"
        @click="batchAction = 'reject'"
      >
        停用所选
      </button>
    </div>
    <p v-if="message" role="status">{{ message }}</p>
    <p v-if="error && !pick" role="alert">{{ error }}</p>
    <p v-if="!results && !error" role="status">正在读取技能候选…</p>
    <p v-if="state === 3 && !manual" class="candidate-context">
      这里列出待确认的技能词条，包括暂无当前画像来源的候选。没有原文证据时，请先核对词义再采纳或绑定。
    </p>
    <p v-if="results && !results.list.length">
      {{
        manual
          ? '暂无带待人工审核来源的技能词条。可取消勾选，查看其他待确认候选。'
          : '暂无符合条件的技能词条。'
      }}
    </p>
    <div v-if="results?.list.length" class="table-wrap">
      <table>
        <thead>
          <tr>
            <th>技能术语</th>
            <th>类型</th>
            <th>画像来源</th>
            <th>原文证据</th>
            <th>操作</th>
          </tr>
        </thead>
        <tbody>
          <tr v-for="row in results.list" :key="row.code" @click="selectRowControl">
            <td class="term">
              <input
                v-if="state === 3 && !code"
                v-model="batch" data-row-select
                :value="row.code"
                type="checkbox"
                :disabled="busy || selecting"
                :aria-label="'选择' + row.label"
              />
              {{ row.label }}
            </td>
            <td>{{ kinds[row.kind] }}</td>
            <td class="counts">
              <template v-if="row.jobCount || row.talentCount"
                >岗位 {{ row.jobCount }}<br />人才 {{ row.talentCount }}</template
              >
              <span v-else>暂无当前画像来源</span>
            </td>
            <td>
              <span v-if="!row.sources.length">—</span>
              <div
                v-for="source in row.sources.filter(
                  (item, i, list) => i === list.findIndex(source => source.subjectType === item.subjectType),
                )"
                :key="source.subjectType + source.subjectId"
                class="source"
              >
                <RouterLink
                  :to="{
                    name: source.subjectType === 'job' ? 'jobs' : 'talents',
                    query: { id: source.subjectId },
                  }"
                  >{{ source.subjectType === 'job' ? '岗位' : '人才' }} #{{ source.subjectId }}</RouterLink
                >
                <span :title="source.sourceField">{{ source.excerpt }}</span>
              </div>
            </td>
            <td>
              <button type="button" class="text-button" @click="select(row)">
                {{ row.state === 3 ? '审核' : '详情' }}
              </button>
            </td>
          </tr>
        </tbody>
      </table>
    </div>
    <nav v-if="results" class="pager" aria-label="技能候选分页">
      <button class="register-button" :disabled="page === 1" @click="page--">上一页</button
      ><span>第 {{ page }} / {{ lastPage }} 页</span
      ><button class="register-button" :disabled="page >= lastPage" @click="page++">下一页</button>
    </nav>
    <DecisionConfirmation
      v-if="batchAction"
      :title="batchAction === 'approve' ? '批量采纳技能候选' : '批量停用技能候选'"
      subtitle="技能词库"
      :confirm-label="batchAction === 'approve' ? '确认采纳' : '确认停用'"
      :busy="busy"
      @confirm="decideBatch"
      @close="batchAction = undefined"
    >
      <dl class="entry-context">
        <div>
          <dt>已选技能候选</dt>
          <dd>{{ batch.length }} 个</dd>
        </div>
        <div>
          <dt>处置方式</dt>
          <dd>{{ batchAction === 'approve' ? '按当前类型采纳为标准词' : '停用所选候选' }}</dd>
        </div>
      </dl>
      <p v-if="batch.length > selectedOnPage.length">
        本页已选 {{ selectedOnPage.length }} 个，另有
        {{ batch.length - selectedOnPage.length }} 个来自其他页面。
      </p>
      <ul class="batch-preview">
        <li v-for="row in selectedOnPage" :key="row.code">
          {{ row.label }} <small>{{ kinds[row.kind] }} · {{ row.code }}</small>
        </li>
      </ul>
    </DecisionConfirmation>
    <RecordDrawer
      v-if="pick"
      open
      class="record-detail kb-entry-drawer"
      :title="reviewing ? '审核技能候选' : '技能候选详情'"
      :subtitle="'技能 · ' + pick.code"
      @close="close"
    >
      <form
        ref="form"
        :id="formId"
        class="entry-form entry-sections"
        :aria-busy="busy"
        @submit.prevent="decide"
      >
        <section class="form-grid">
          <dl class="entry-context full-field" aria-label="候选信息">
            <div>
              <dt>技能类别</dt>
              <dd>{{ kinds[pick.kind] }}</dd>
            </div>
            <div>
              <dt>候选名称</dt>
              <dd>{{ pick.label }}</dd>
            </div>
          </dl>
          <template v-if="reviewing">
            <h3 class="full-field"><Document aria-hidden="true" />审核信息</h3>
            <label class="form-field" :class="{ 'full-field': action === 'reject' }">
              <span>处置方式</span>
              <select v-model="action" :disabled="busy">
                <option value="approve">采纳为标准词</option>
                <option value="merge">合并为已有词的别名</option>
                <option value="reject">停用候选</option>
              </select>
            </label>
            <label v-if="action !== 'reject'" class="form-field">
              <span>审核类型</span>
              <select v-model="selectedKind" :disabled="busy">
                <option v-for="(text, value) in kinds" :key="value" :value="value">{{ text }}</option>
              </select>
            </label>
            <div v-if="action === 'merge'" class="form-field full-field">
              <label :for="formId + '-target'" class="required"
                >合并目标<small>（仅可选择同一审核类型的标准词）</small></label
              >
              <EntryTermSelect
                :id="formId + '-target'"
                v-model="target"
                catalog="skill"
                label="合并目标"
                :qualifier="selectedKind"
                :exclude="pick.code"
                :append-to="form?.closest('dialog') ?? undefined"
                :popper-options="{ strategy: 'fixed' }"
                popper-class="register-filter-popper entry-options"
                fit-input-width
                :show-arrow="false"
                :offset="4"
                default-first-option
                :disabled="busy"
              />
            </div>
          </template>
          <span v-else class="kb-state" :class="'state-' + pick.state">{{ states[pick.state] }}</span>
        </section>
        <section class="evidence">
          <h3>
            <Link aria-hidden="true" />画像来源
            <small>岗位 {{ pick.jobCount }} · 人才 {{ pick.talentCount }}</small>
          </h3>
          <p v-if="!pick.sources.length" class="candidate-context">暂无原文证据</p>
          <article v-for="(source, index) in pick.sources" :key="index">
            <RouterLink
              class="kb-link"
              :to="{
                name: source.subjectType === 'job' ? 'jobs' : 'talents',
                query: { id: source.subjectId },
              }"
              >{{ source.subjectType === 'job' ? '岗位' : '人才' }} #{{ source.subjectId }}</RouterLink
            >
            <small>{{ source.sourceField }} · 画像版本 {{ source.portraitVersion }}</small>
            <p>{{ source.excerpt }}</p>
          </article>
        </section>
      </form>
      <template #footer>
        <p v-if="error" class="entry-error" role="alert">{{ error }}</p>
        <button type="button" class="register-button" :disabled="busy" @click="close">
          {{ reviewing ? '取消' : '关闭' }}
        </button>
        <button
          v-if="reviewing"
          type="submit"
          class="register-button primary"
          :form="formId"
          :disabled="busy || needsTarget"
        >
          {{ busy ? '正在提交…' : '确认审核' }}
        </button>
      </template>
    </RecordDrawer>
  </section>
</template>
<style scoped>
.candidate-context {
  color: var(--quiet);
  margin-block: 0;
}
.skills {
  display: flex;
  flex-direction: column;
  gap: 14px;
  min-width: 0;
}
.filters,
.pager {
  display: flex;
  align-items: center;
  gap: 12px;
  flex-wrap: wrap;
}
.filters,
.table-wrap {
  border: 1px solid #d4e1df;
  border-radius: 8px;
  background: white;
}
.filters {
  padding: 12px 16px;
}
.filters label {
  display: flex;
  align-items: center;
  gap: 8px;
}
.filters strong {
  margin-left: auto;
  color: #24695e;
}
.skills input,
.skills select {
  font: inherit;
  border: 1px solid #b6cbc5;
  border-radius: 4px;
  padding: 5px 9px;
  max-width: 100%;
}
.table-wrap {
  overflow: auto;
}
table {
  border-collapse: collapse;
  width: 100%;
  font-size: var(--font-size-body);
}
th,
td {
  padding: 10px 14px;
  border-bottom: 1px solid #e0e8e5;
  text-align: left;
  vertical-align: top;
}
th {
  background: #f0f6f4;
  color: #3b5755;
  white-space: nowrap;
}
.term {
  min-width: 110px;
  max-width: 250px;
  font-weight: var(--font-weight-semibold);
}
.counts,
.source a,
td:nth-child(2) {
  white-space: nowrap;
}
.source {
  display: flex;
  align-items: baseline;
  gap: 8px;
  max-width: 850px;
  margin-bottom: 3px;
}
.source a {
  color: #196b60;
}
.source span {
  display: -webkit-box;
  -webkit-line-clamp: 2;
  -webkit-box-orient: vertical;
  overflow: hidden;
}
.batch-preview {
  margin: 0;
  padding: 0;
  list-style: none;
}
.batch-preview li {
  display: flex;
  justify-content: space-between;
  gap: 12px;
  padding-block: 8px;
  border-bottom: 1px solid var(--soft-rule);
}
.evidence {
  display: grid;
  gap: 12px;
  overflow-wrap: anywhere;
}
.evidence article small {
  margin-left: 8px;
}
.evidence article p {
  margin: 4px 0 0;
  white-space: pre-wrap;
}
.pager {
  justify-content: flex-end;
}
</style>
