<script setup lang="ts">
import { computed, ref, watch } from 'vue'
import RecordDrawer from '../../components/management/RecordDrawer.vue'
import type { StandardTerm } from '../../api/mappings'
import {
  catalogs,
  directoryCode,
  newRequestKey,
  fields,
  methods,
  query,
  changeEntry,
  type Reference,
  type Entry,
  type Change,
  type TermHistory,
} from '../../api/knowledge'
import { apiErrorMessage } from '../../api/client'
import EntryOverview from './EntryOverview.vue'
import EntryEditor from './EntryEditor.vue'
import EntryTermSelect from './EntryTermSelect.vue'
import { selectedTerms, references } from './entryDraft'
import BusinessSources from './BusinessSources.vue'

type DetailTab = '词条详情' | '业务来源' | '操作记录'
const props = defineProps<{ term: Reference; showSources?: boolean; readOnly?: boolean }>()
const tabs = computed<DetailTab[]>(() =>
  props.showSources ? ['词条详情', '业务来源', '操作记录'] : ['词条详情', '操作记录'],
)
const emit = defineEmits<{ close: []; saved: [string] }>()
const tab = ref<DetailTab>('词条详情')
const events = ref<TermHistory[]>()
const eventError = ref('')
const eventTick = ref(0)
const term = ref<Reference>(props.term)
const trail = ref<Reference[]>([])
const row = ref<Entry>(),
  busy = ref(false),
  error = ref(''),
  tick = ref(0)
const subtitle = computed(() => {
  const catalog = catalogs[term.value.catalog]
  const entry = row.value
  if (!entry) return catalog
  const code = entry.catalog === 'company' ? entry.fields.company_code : directoryCode(entry)
  return code && code !== entry.fields.unified_code ? catalog + ' · ' + code : catalog
})
const editing = ref<Exclude<Change['action'], 'edit'>>()
const editingEntry = ref(false)
const mergeForm = ref<HTMLFormElement>()
const target = ref<StandardTerm[]>([])
const confirming = ref(false),
  reason = ref(''),
  requestKey = ref('')
const actions: Record<string, string> = {
  enable: '启用',
  disable: '停用',
  merge: '归一合并',
  edit: '编辑',
  bind: '绑定',
  alias: '发布别名',
  ignore: '忽略',
  defer: '暂缓',
  create: '新增',
  approve: '采纳',
  reject: '驳回',
  related: '关联',
  keep: '保留独立',
  uncertain: '待核实',
}
const supportsMerge = computed(() => !!row.value?.relations.standard_code)
function navigate(next: Reference) {
  trail.value.push(term.value)
  term.value = next
  tab.value = '词条详情'
}
watch(
  [term, tick],
  async (_, __, cleanup) => {
    const controller = new AbortController()
    cleanup(() => controller.abort())
    row.value = undefined
    error.value = ''
    editing.value = undefined
    editingEntry.value = false
    try {
      const data = await query<Entry>(
        '/entry',
        { catalog: term.value.catalog, reference: term.value.reference },
        controller.signal,
      )
      if (!controller.signal.aborted) row.value = data
    } catch (e) {
      if (!controller.signal.aborted) error.value = apiErrorMessage(e, '读取词条失败')
    }
  },
  { immediate: true },
)
watch(
  [tab, term, eventTick],
  async (_, __, cleanup) => {
    if (tab.value !== '操作记录') return
    const controller = new AbortController()
    cleanup(() => controller.abort())
    events.value = undefined
    eventError.value = ''
    try {
      const data = await query<TermHistory[]>('/entry/history', term.value, controller.signal)
      if (!controller.signal.aborted) events.value = data
    } catch (e) {
      if (!controller.signal.aborted) eventError.value = apiErrorMessage(e, '读取操作记录失败')
    }
  },
  { immediate: true },
)
function begin(action: Exclude<Change['action'], 'edit'>) {
  editing.value = action
  error.value = ''
  reason.value = ''
  target.value = action === 'merge' ? selectedTerms(row.value!, 'standard_code') : []
  confirming.value = action !== 'merge'
  requestKey.value = newRequestKey()
}
function saved(message: string) {
  emit('saved', message)
  tick.value++
}
async function commit() {
  const v = row.value,
    a = editing.value
  if (!v || !a || busy.value) return
  if (!confirming.value) {
    confirming.value = true
    return
  }
  busy.value = true
  error.value = ''
  try {
    const data = await changeEntry({
      catalog: v.catalog,
      reference: v.reference,
      revision: v.revision,
      version: v.version,
      action: a,
      relations: a === 'merge' ? { standard_code: references(target.value) } : {},
      reason: reason.value.trim() || actions[a] + '知识词条',
      requestKey: requestKey.value,
    })
    saved('已更新「' + v.label + '」，当前词库版本 ' + data.version)
  } catch (e) {
    error.value = apiErrorMessage(e, '保存失败')
  } finally {
    busy.value = false
  }
}
function goBack() {
  term.value = trail.value.pop()!
  tab.value = '词条详情'
}
function cancelEdit() {
  editing.value = undefined
  error.value = ''
}
</script>

<template>
  <EntryEditor
    v-if="editingEntry && row"
    :catalog="row.catalog"
    :entry="row"
    @close="editingEntry = false"
    @saved="saved"
    @reload="tick++"
  />
  <RecordDrawer
    v-else
    open
    expandable
    class="record-detail kb-entry-drawer"
    :title="row?.label || '词条详情'"
    :subtitle="subtitle"
    @close="!busy && emit('close')"
  >
    <template #heading-actions
      ><button v-if="trail.length && !editing" class="kb-link" @click="goBack">
        返回上一个词条
      </button></template
    >
    <template v-if="!editing" #tabs>
      <button v-for="t in tabs" :key="t" :aria-pressed="tab === t" @click="tab = t">{{ t }}</button>
    </template>
    <div class="kb-detail">
      <p v-if="error" class="kb-error" role="alert">
        {{ error }} <button class="kb-link" @click="tick++">重新读取</button>
      </p>
      <p v-if="!row && !error">正在读取…</p>
      <template v-if="row">
        <form v-if="editing" ref="mergeForm" class="kb-form" @submit.prevent="commit">
          <h3>{{ actions[editing] }}词条</h3>
          <div v-if="!confirming" class="form-field">
            <span>{{ fields.standard_code }}</span>
            <EntryTermSelect
              v-model="target"
              :catalog="row.catalog"
              :exclude="row.reference"
              :label="fields.standard_code"
              :append-to="mergeForm?.closest('dialog') ?? undefined"
              :popper-options="{ strategy: 'fixed' }"
              popper-class="register-filter-popper entry-options"
              fit-input-width
            />
          </div>
          <template v-else>
            <p>
              当前引用涉及 {{ row.counts.resume || 0 }} 份简历、{{ row.counts.talent || 0 }} 个人才和
              {{ row.counts.job || 0 }} 个岗位。
            </p>
            <p v-if="editing === 'disable'">停用后不再参与新的自动匹配，历史引用保留。</p>
            <p v-if="editing === 'merge'">
              归一目标为 {{ target[0]?.label }}。
              归一后保留原始编码，等价关系可用于资格核验。请确认含义与适用范围完全相同。
            </p>
            <label>操作说明<input v-model="reason" placeholder="可补充判断依据" maxlength="500" /></label>
          </template>
          <div class="kb-toolbar">
            <button class="kb-primary" :disabled="busy || (editing === 'merge' && !target.length)">
              {{ confirming ? '确认' + actions[editing] : '核对变更' }}
            </button>
            <button
              v-if="confirming && editing === 'merge'"
              class="kb-link"
              type="button"
              :disabled="busy"
              @click="confirming = false"
            >
              修改
            </button>
            <button type="button" class="kb-link" :disabled="busy" @click="cancelEdit">取消</button>
          </div>
        </form>
        <EntryOverview v-else-if="tab === '词条详情'" :row="row" @open="navigate" />
        <BusinessSources v-else-if="showSources && tab === '业务来源'" :term="term" @open="navigate" />
        <template v-else>
          <p v-if="eventError" class="kb-error" role="alert">
            {{ eventError }} <button class="kb-link" @click="eventTick++">重新读取</button>
          </p>
          <p v-else-if="!events" role="status">正在读取操作记录…</p>
          <p v-else-if="!events.length" class="kb-empty">暂无已记录的操作。</p>
          <article v-for="(item, i) in events" :key="i" class="kb-event">
            <b>{{ actions[item.action] || item.action }} · {{ methods[item.method] || item.method }}</b>
            　{{ item.scope === 'catalog' ? '全局词条' : '局部绑定' }}
            <p>{{ item.reason }}</p>
            <small>{{ item.at }} · {{ item.by }}</small>
          </article>
        </template>
      </template>
    </div>
    <template v-if="row && !editing && !readOnly" #footer>
      <RouterLink v-if="row.state === 3 && row.catalog === 'skill' && row.origin === 3" class="kb-link"
        :to="{ name: 'knowledge', query: { catalog: 'skill', candidateReference: row.reference } }"
        @click="emit('close')">查看关联业务来源</RouterLink>
      <RouterLink
        v-if="row.state === 3"
        class="kb-link"
        :to="{
          name: 'knowledge-management',
          query: { catalog: row.catalog, state: '3', reference: row.reference },
        }"
        @click="emit('close')"
        >查看待确认词条</RouterLink
      >
      <template v-else>
        <button v-if="row.state === 1 && supportsMerge" class="register-button" @click="begin('merge')">
          归一合并
        </button>
        <button class="register-button" @click="begin(row.state === 1 ? 'disable' : 'enable')">
          {{ row.state === 1 ? '停用' : '启用' }}
        </button>
        <button class="register-button primary" @click="editingEntry = true">编辑词条</button>
      </template>
    </template>
  </RecordDrawer>
</template>
