<script setup lang="ts">
import { computed, ref, watch } from 'vue'
import { useRoute } from 'vue-router'
import { ArrowLeft, ArrowRight, Search } from '@element-plus/icons-vue'
import {
  catalogs,
  issues,
  methods,
  query,
  type Source,
  type Sources,
  type Reference,
} from '../../api/knowledge'
import {
  mappingStatuses,
  mappingSubjectLabels,
  type MappingOccurrence,
  type MappingReceipt,
  type StandardTerm,
} from '../../api/mappings'
import { apiErrorMessage } from '../../api/client'
import MappingDecisionPanel from './MappingDecisionPanel.vue'
import DuplicatePairs from './DuplicatePairs.vue'
import SkillCandidates from './SkillCandidates.vue'

const props = defineProps<{ manual?: boolean; term?: Reference }>()
defineEmits<{ open: [term: Reference] }>()
const route = useRoute()
const filter = (k: string) => (props.term ? '' : String(route.query[k] || ''))
const cat = ref(props.term?.catalog || filter('catalog')),
  subject = ref(filter('subjectType')),
  status = ref(filter('status'))
const issue = ref(''),
  q = ref(''),
  word = ref(''),
  owner = ref(''),
  ownerId = ref(''),
  sense = ref(''),
  page = ref(1),
  tick = ref(0)
const rows = ref<Sources>(),
  error = ref(''),
  busy = ref(false),
  note = ref(''),
  selected = ref<Source[]>([]),
  panel = ref<MappingOccurrence[]>()
const size = props.term ? 8 : 20
const pages = computed(() => Math.max(1, Math.ceil((rows.value?.total || 0) / size)))
const groupMode = computed(() => props.manual && !sense.value)
const skills = ref(filter('tab') === 'skills'),
  pairs = ref(filter('tab') === 'pairs'),
  code = ref(filter('code'))
const params = computed(() => ({
  catalog: cat.value,
  subjectType: subject.value,
  subjectId: ownerId.value,
  status: props.manual ? 'manual' : status.value,
  issue: issue.value,
  sense: sense.value,
  reference: props.term?.reference,
  q: word.value,
  grouped: groupMode.value ? 1 : 0,
}))
const eligible = computed(
  () =>
    rows.value?.list.filter(
      x => !x.path.startsWith('mention.') && (!selected.value.length || x.sense === selected.value[0]?.sense),
    ) || [],
)
const routes = { job: 'jobs', resume: 'resumes', talent: 'talents' }
function search() {
  word.value = q.value.trim()
  ownerId.value = owner.value.trim()
  page.value = 1
  tick.value++
}
function reset() {
  subject.value = status.value = issue.value = q.value = owner.value = sense.value = ''
  cat.value = props.term?.catalog || ''
  search()
}
function pick(row: Source) {
  if (row.path.startsWith('mention.')) {
    code.value = row.path.slice(8)
    skills.value = true
    return
  }
  sense.value = row.sense
  selected.value = []
  page.value = 1
}
watch(params, () => {
  selected.value = []
  page.value = 1
})
watch(
  [params, page, tick],
  async (_, __, cleanup) => {
    const controller = new AbortController()
    cleanup(() => controller.abort())
    selected.value = []
    rows.value = undefined
    busy.value = true
    error.value = ''
    try {
      const result = await query<Sources>(
        '/sources',
        { ...params.value, pageNo: page.value, pageSize: size },
        controller.signal,
      )
      if (!controller.signal.aborted) {
        rows.value = result
        page.value = Math.min(page.value, pages.value)
      }
    } catch (e) {
      if (!controller.signal.aborted) error.value = apiErrorMessage(e, '读取业务来源失败')
    } finally {
      if (!controller.signal.aborted) busy.value = false
    }
  },
  { immediate: true },
)
function decide(list: Source[], target?: StandardTerm) {
  panel.value = list.map(row => ({
    id: row.id,
    sense: row.sense,
    subjectType: row.subjectType,
    jobId: row.subjectType === 'job' ? row.subjectId : undefined,
    talentId: row.subjectType === 'talent' ? row.subjectId : undefined,
    resumeId: row.subjectType === 'resume' ? row.subjectId : undefined,
    revision: row.revision,
    autoRevision: row.autoRevision,
    current: true,
    editable: true,
    confirmed: row.confirmed,
    candidateName: row.owner || mappingSubjectLabels[row.subjectType],
    catalog: row.catalog,
    path: row.path,
    sourceField: row.field,
    original: row.original,
    termKey: row.termKey,
    context: row.context,
    qualifiers: row.qualifiers || [],
    status: row.status,
    reference: row.reference,
    suggestion: target ? { action: 'bind', target, reason: row.reason || '同库候选' } : undefined,
  }))
}
function applied(receipt: MappingReceipt) {
  panel.value = undefined
  selected.value = []
  note.value =
    '已处理 ' + receipt.applied + ' 处。' + receipt.conflicts.map(r => '#' + r.id + ' ' + r.reason).join('；')
  if (receipt.applied === rows.value?.total) sense.value = ''
  tick.value++
}
function showSkills() {
  pairs.value = false
  skills.value = true
  code.value = ''
}
function showPairs() {
  skills.value = false
  pairs.value = true
}
function returnToSource() {
  skills.value = false
  code.value = ''
}
</script>

<template>
  <div class="kb-main kb-sources">
    <div v-if="manual" class="kb-tabs">
      <button :aria-pressed="!skills && !pairs" @click="pairs = skills = false">按问题决策</button>
      <button :aria-pressed="skills" @click="showSkills">技能候选</button>
      <button :aria-pressed="pairs" @click="showPairs">同库去重与关联</button>
      <RouterLink :to="{ query: { view: 'term', status: 'all' } }">历史映射与纠错</RouterLink>
    </div>
    <DuplicatePairs v-if="pairs" @open="$emit('open', $event)" />
    <template v-else-if="skills"
      ><button v-if="code" class="kb-link" @click="returnToSource">返回来源</button
      ><SkillCandidates :key="code" :code="code || undefined"
    /></template>
    <template v-else>
      <form class="kb-toolbar" @submit.prevent="search">
        <label class="kb-search"
          ><Search /><input
            v-model="q"
            type="search"
            aria-label="原词或来源"
            placeholder="搜索原词或来源名称"
        /></label>
        <select v-if="!term" v-model="cat" aria-label="知识类别" @change="sense = ''">
          <option value="">全部知识库</option>
          <option v-for="(name, k) in catalogs" :key="k" :value="k">{{ name }}</option>
        </select>
        <select v-model="subject" aria-label="来源类型">
          <option value="">全部来源</option>
          <option v-for="(name, k) in mappingSubjectLabels" :key="k" :value="k">{{ name }}</option>
        </select>
        <input
          v-model="owner"
          class="kb-id"
          aria-label="业务编号"
          pattern="[1-9][0-9]{0,18}"
          placeholder="业务编号"
        />
        <select v-if="!manual" v-model="status" aria-label="映射状态">
          <option value="">全部状态</option>
          <option v-for="(name, k) in mappingStatuses" :key="k" :value="k">{{ name }}</option>
        </select>
        <select v-else v-model="issue" aria-label="问题分类" @change="sense = ''">
          <option value="">全部问题</option>
          <option v-for="(name, k) in issues" :key="k" :value="k">{{ name }}</option>
        </select>
        <button class="kb-primary">查询</button
        ><button class="kb-link" type="button" @click="reset">重置</button>
      </form>
      <p v-if="note" role="status" class="kb-ok">{{ note }}</p>
      <div v-if="manual && sense" class="kb-toolbar">
        <button class="kb-link" @click="sense = ''">返回问题列表</button>
        <button class="kb-link" :disabled="busy || !eligible.length" @click="selected = eligible">
          选中本页同义来源
        </button>
        <button class="kb-primary" :disabled="!selected.length || busy" @click="decide(selected)">
          批量决策（{{ selected.length }}）
        </button>
        <button
          v-for="option in selected[0]?.suggestion?.candidates"
          :key="option.reference"
          class="kb-chip"
          @click="decide(selected, option)"
        >
          绑定至 {{ option.label }}
        </button>
      </div>
      <p v-if="error" class="kb-error" role="alert">
        {{ error }} <button class="kb-link" @click="tick++">重试</button>
      </p>
      <div v-else class="kb-scroll" :aria-busy="busy">
        <table class="kb-table">
          <thead>
            <tr>
              <th v-if="manual && sense">选择</th>
              <th>业务原词 / 词库</th>
              <th>{{ groupMode ? '分类与范围' : '业务对象 / 来源字段' }}</th>
              <th>{{ groupMode ? '待核实的候选' : '标准词条 / 方式' }}</th>
              <th>脱敏证据与判断依据</th>
              <th>处理</th>
            </tr>
          </thead>
          <tbody>
            <tr v-for="item in rows?.list" :key="item.id">
              <td v-if="manual && sense">
                <input
                  v-model="selected"
                  type="checkbox"
                  :value="item"
                  :disabled="!eligible.includes(item)"
                  :aria-label="'选择来源 ' + item.id"
                />
              </td>
              <td>
                <strong>{{ item.original }}</strong
                ><small>{{ catalogs[item.catalog] }} · {{ mappingStatuses[item.status] }}</small
                ><small>{{ item.qualifiers?.join(' / ') }}</small>
              </td>
              <td v-if="groupMode">
                <strong>{{ issues[item.issue ?? ''] || '待核实' }}</strong
                ><small>{{ item.count }} 处来源</small>
              </td>
              <td v-else>
                <RouterLink :to="{ name: routes[item.subjectType], query: { id: item.subjectId } }"
                  >{{ mappingSubjectLabels[item.subjectType] }} #{{ item.subjectId }}</RouterLink
                >
                <small>{{ item.owner }}</small
                ><small>{{ item.field }}</small>
              </td>
              <td v-if="groupMode">
                {{ item.suggestion?.candidates?.map(v => v.label).join('、') || '需核对原文' }}
              </td>
              <td v-else>
                <button
                  v-if="item.reference && !term"
                  class="kb-link"
                  @click="$emit('open', { catalog: item.catalog, reference: item.reference })"
                >
                  {{ item.label || item.reference }}
                </button>
                <span v-else>{{ item.label || '—' }}</span
                ><small>{{ item.reference }} {{ item.method ? methods[item.method] : '' }}</small>
              </td>
              <td>
                <span class="kb-clamp" :title="item.context ?? undefined">{{ item.context }}</span
                ><small>{{ item.reason || '—' }}</small>
              </td>
              <td>
                <button v-if="groupMode" class="kb-link" @click="pick(item)">核对来源</button>
                <button
                  v-else-if="item.path.startsWith('mention.') && item.status === 'manual'"
                  class="kb-link"
                  @click="pick(item)"
                >
                  候选决策
                </button>
                <button
                  v-else-if="
                    !item.path.startsWith('mention.') &&
                    (item.status === 'manual' || item.autoRevision || item.status === 'deferred')
                  "
                  class="kb-link"
                  @click="decide([item])"
                >
                  {{ item.autoRevision ? '纠正' : '决策' }}
                </button>
                <span v-else>—</span>
              </td>
            </tr>
          </tbody>
        </table>
        <p v-if="!rows?.list.length" class="kb-empty">
          {{ busy ? '加载中…' : manual ? '当前范围内没有需要人工决策的问题。' : '暂无符合条件的业务引用。' }}
        </p>
      </div>
      <footer class="kb-pager">
        <span>共 {{ rows?.total || 0 }} {{ groupMode ? '组问题' : '处引用' }}</span>
        <button :disabled="busy || page <= 1" aria-label="上一页" @click="page--"><ArrowLeft /></button
        >{{ page }} / {{ pages
        }}<button :disabled="busy || page >= pages" aria-label="下一页" @click="page++">
          <ArrowRight />
        </button>
      </footer>
    </template>
    <MappingDecisionPanel
      v-if="panel"
      selected-only
      :items="panel"
      @close="panel = undefined"
      @applied="applied"
    />
  </div>
</template>
