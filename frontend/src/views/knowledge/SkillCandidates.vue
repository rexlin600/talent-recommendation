<script setup lang="ts">
import { computed, onBeforeUnmount, ref, watch } from 'vue'
import type { components } from '../../api/schema'
import { skillKinds as kinds } from '../../api/knowledge'
import { mappingApi } from '../../api/mappings'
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
const selecting = ref(false)
let selectionRequest: AbortController | undefined
const pageCodes = computed(() => results.value?.list.map(row => row.code) ?? [])
const pageSelected = computed(
  () => !!pageCodes.value.length && pageCodes.value.every(code => batch.value.includes(code)),
)
const selectedHere = computed(() => pageCodes.value.some(code => batch.value.includes(code)))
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
const targetQuery = ref(''),
  target = ref(''),
  targets = ref<S['StandardTerm'][]>([])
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
  pick.value = pick.value?.code === row.code ? null : row
  selectedKind.value = row.kind
  action.value = 'approve'
  target.value = ''
  targets.value = []
  targetQuery.value = ''
  error.value = ''
}
watch([targetQuery, action, selectedKind], async (_, __, cleanup) => {
  const abort = new AbortController()
  cleanup(() => abort.abort())
  target.value = ''
  targets.value = []
  if (action.value !== 'merge') return
  try {
    const matches = await mappingApi.terms(
      { catalog: 'skill', q: targetQuery.value || undefined, pageSize: 50 },
      abort.signal,
    )
    targets.value = matches.list.filter(row => row.qualifier === selectedKind.value)
  } catch (e) {
    if (!abort.signal.aborted) error.value = apiErrorMessage(e, '技能候选操作失败')
  }
})
async function decideBatch(value: 'approve' | 'reject') {
  if (selecting.value || busy.value || !batch.value.length) return
  const items = [...batch.value]
  const effect = value === 'approve' ? '按当前类型采纳' : '停用'
  if (!window.confirm('确认' + effect + '已选中的 ' + items.length + ' 个技能候选？')) return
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
  if (!pick.value || busy.value) return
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
          targetCode: action.value === 'merge' ? target.value : undefined,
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
        @click="decideBatch('approve')"
      >
        批量采纳（{{ batch.length }}）
      </button>
      <button
        class="text-button"
        :disabled="busy || selecting || !batch.length"
        @click="decideBatch('reject')"
      >
        停用所选
      </button>
    </div>
    <p v-if="message" role="status">{{ message }}</p>
    <p v-if="error" role="alert">{{ error }}</p>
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
          <template v-for="row in results.list" :key="row.code">
            <tr>
              <td class="term">
                <input
                  v-if="state === 3 && !code"
                  v-model="batch"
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
                  v-for="source in pick?.code === row.code
                    ? row.sources
                    : row.sources.filter(
                        (item, i, list) =>
                          i === list.findIndex(source => source.subjectType === item.subjectType),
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
                  <div>
                    <span :title="source.sourceField">{{ source.excerpt }}</span
                    ><small v-if="pick?.code === row.code" class="origin"
                      >{{ source.sourceField }} · 画像版本 {{ source.portraitVersion }}</small
                    >
                  </div>
                </div>
              </td>
              <td>
                <button type="button" class="text-button" @click="select(row)">
                  {{ pick?.code === row.code ? '收起' : row.state === 3 ? '审核' : '详情' }}
                </button>
              </td>
            </tr>
            <tr v-if="pick?.code === row.code && row.state === 3">
              <td colspan="5">
                <form class="decision" @submit.prevent="decide">
                  <label
                    >处置<select v-model="action">
                      <option value="approve">采纳为标准词</option>
                      <option value="merge">合并为已有词的别名</option>
                      <option value="reject">停用候选</option>
                    </select></label
                  >
                  <label v-if="action !== 'reject'"
                    >审核类型<select v-model="selectedKind">
                      <option v-for="(text, value) in kinds" :key="value" :value="value">{{ text }}</option>
                    </select></label
                  >
                  <template v-if="action === 'merge'"
                    ><input
                      v-model="targetQuery"
                      aria-label="查找已有标准词"
                      placeholder="查找已有标准词"
                    /><select v-model="target" aria-label="合并目标" required>
                      <option disabled value="">选择标准词</option>
                      <option v-for="item in targets" :value="item.reference" :key="item.reference">
                        {{ item.label }}
                      </option>
                    </select></template
                  >
                  <button class="register-button" :disabled="busy || (action === 'merge' && !target)">
                    确认审核
                  </button>
                </form>
              </td>
            </tr>
          </template>
        </tbody>
      </table>
    </div>
    <nav v-if="results" class="pager" aria-label="技能候选分页">
      <button class="register-button" :disabled="page === 1" @click="page--">上一页</button
      ><span>第 {{ page }} / {{ lastPage }} 页</span
      ><button class="register-button" :disabled="page >= lastPage" @click="page++">下一页</button>
    </nav>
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
.decision,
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
.filters,
.decision {
  padding: 12px 16px;
}
.filters label,
.decision label {
  display: flex;
  align-items: center;
  gap: 8px;
}
.filters strong {
  margin-left: auto;
  color: #24695e;
}
input,
select {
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
.origin {
  color: #536764;
  overflow-wrap: anywhere;
}
.pager {
  justify-content: flex-end;
}
</style>
