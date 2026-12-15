<script setup lang="ts">
import { computed, ref, watch } from 'vue'
import type { components } from '../../api/schema'
import { mappingApi } from '../../api/mappings'
import { request, apiErrorMessage, withQuery } from '../../api/client'

const props = defineProps<{ code?: string }>()
type S = components['schemas']
type Candidate = S['SkillCandidate']
const kinds = {
  SKILL: '专业技能',
  TOOL: '工具',
  METHOD: '方法',
  EXPERIENCE: '经历能力',
  CONDITION: '条件术语',
} as const
const initialSearch =
  typeof window.history.state?.mappingSearch === 'string'
    ? (window.history.state.mappingSearch as string)
    : ''
const manual = ref(!props.code)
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
const batch = ref<Candidate[]>([])
const pick = ref<Candidate | null>(null),
  action = ref<S['SkillDecision']['action']>('approve'),
  selectedKind = ref<Candidate['kind']>('SKILL')
const targetQuery = ref(''),
  target = ref(''),
  targets = ref<S['StandardTerm'][]>([])
const endpoint = '/v1/knowledge/skill-candidates'
watch([manual, kind, state, search], () => {
  page.value = 1
})
watch(
  [manual, kind, state, search, page, tick],
  async (_, __, cleanup) => {
    const abort = new AbortController()
    cleanup(() => abort.abort())
    batch.value = []
    results.value = null
    error.value = ''
    pick.value = null
    try {
      results.value = await request(
        withQuery('', {
          code: props.code,
          kind: kind.value || undefined,
          state: state.value,
          manualOnly: state.value === 3 && manual.value ? 1 : undefined,
          q: search.value || undefined,
          pageNo: page.value,
          pageSize: 12,
        }),
        { signal: abort.signal },
        endpoint,
      )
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
  if (busy.value || !batch.value.length) return
  const items = [...batch.value]
  const effect = value === 'approve' ? '按当前类型采纳' : '停用'
  if (!window.confirm('确认' + effect + items.length + ' 个技能候选？' + items.map(x => x.label).join('、')))
    return
  busy.value = true
  let applied = 0
  let issue = ''
  try {
    for (const row of items) {
      await request<S['SkillDecisionReceipt']>(
        '/' + encodeURIComponent(row.code) + '/decisions',
        {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({ action: value }),
        },
        endpoint,
      )
      applied++
    }
  } catch (e) {
    issue = apiErrorMessage(e, '请刷新后核对未处理的词条')
  } finally {
    busy.value = false
    message.value = '已处理 ' + applied + ' / ' + items.length + ' 个技能候选。' + issue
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
    tick.value++
  } catch (e) {
    error.value = apiErrorMessage(e, '技能候选操作失败')
  } finally {
    busy.value = false
  }
}
</script>
<template>
  <section class="management-page skills">
    <header class="register-heading">
      <div class="workspace-title"><h1>技能候选审核</h1></div>
      <RouterLink class="text-button" :to="{ name: 'knowledge' }">运营总览</RouterLink>
      <RouterLink class="text-button" :to="{ query: { view: 'term', catalog: 'skill' } }"
        >查看词条映射</RouterLink
      >
    </header>
    <form class="filters" @submit.prevent="search = typed.trim()">
      <label
        >状态<select v-model="state">
          <option :value="3">待审核</option>
          <option :value="1">已启用</option>
          <option :value="2">已停用</option>
        </select></label
      >
      <label v-if="state === 3"><input v-model="manual" type="checkbox" />仅待人工审核</label>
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
    <div v-if="state === 3 && results?.list.length && !code" class="filters">
      <button class="register-button" :disabled="busy || !batch.length" @click="decideBatch('approve')">
        批量采纳（{{ batch.length }}）
      </button>
      <button class="text-button" :disabled="busy || !batch.length" @click="decideBatch('reject')">
        停用所选
      </button>
    </div>
    <p v-if="message" role="status">{{ message }}</p>
    <p v-if="error" role="alert">{{ error }}</p>
    <p v-if="!results && !error" role="status">正在读取技能候选…</p>
    <p v-if="results && !results.list.length">暂无符合条件的技能词条。</p>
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
                  :value="row"
                  type="checkbox"
                  :disabled="busy"
                  :aria-label="'选择' + row.label"
                />
                {{ row.label }}
                <p v-if="row.reviewNote">{{ row.reviewNote }}</p>
              </td>
              <td>{{ kinds[row.kind] }}</td>
              <td class="counts">岗位 {{ row.jobCount }}<br />人才 {{ row.talentCount }}</td>
              <td>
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
