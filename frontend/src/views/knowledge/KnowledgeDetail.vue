<script setup lang="ts">
import { computed, ref, watch } from 'vue'
import RecordDrawer from '../../components/management/RecordDrawer.vue'
import { mappingApi, type StandardTerm } from '../../api/mappings'
import {
  catalogs,
  fields,
  methods,
  states,
  origins,
  query,
  changeEntry,
  showValue,
  type Reference,
  type Entry,
  type Change,
} from '../../api/knowledge'
import { apiErrorMessage } from '../../api/client'
import BusinessSources from './BusinessSources.vue'

const props = defineProps<{ term: Reference; initialTab: string }>()
const emit = defineEmits<{ close: []; saved: [string] }>()
const tabs = ['基础信息', '别名与归一', '知识关系', '业务来源', '操作记录']
const tab = ref(props.initialTab)
const term = ref<Reference>(props.term)
const trail = ref<Reference[]>([])
const row = ref<Entry>(),
  busy = ref(false),
  error = ref(''),
  tick = ref(0)
const editing = ref<Change['action']>(),
  label = ref(''),
  aliases = ref(''),
  picker = ref(''),
  search = ref('')
const matches = ref<StandardTerm[]>([]),
  links = ref<Record<string, string[]>>({}),
  names = ref<Record<string, Record<string, string>>>({})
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
const relationKeys = computed(() =>
  Object.keys(row.value?.relations || {}).filter(k => k !== 'standard_code'),
)
function navigate(next: Reference) {
  trail.value.push(term.value)
  term.value = next
  tab.value = '基础信息'
}
watch(
  [term, tick],
  async (_, __, cleanup) => {
    const controller = new AbortController()
    cleanup(() => controller.abort())
    row.value = undefined
    error.value = ''
    editing.value = undefined
    try {
      row.value = await query<Entry>(
        '/entry',
        { catalog: term.value.catalog, reference: term.value.reference },
        controller.signal,
      )
    } catch (e) {
      if (!controller.signal.aborted) error.value = apiErrorMessage(e, '读取词条失败')
    }
  },
  { immediate: true },
)
function begin(action: Change['action']) {
  const v = row.value!
  editing.value = action
  label.value = v.label
  aliases.value = v.aliases.join('\n')
  error.value = ''
  picker.value = ''
  reason.value = ''
  search.value = ''
  links.value = {}
  names.value = {}
  for (const [k, r] of Object.entries(v.relations)) {
    links.value[k] = r.refs.map(String)
    names.value[k] = Object.fromEntries(r.refs.map((ref, i) => [ref, String(r.labels?.[i] ?? ref)]))
  }
  if (action === 'merge') picker.value = 'standard_code'
  confirming.value = ['disable', 'enable'].includes(action)
  requestKey.value = crypto.randomUUID()
}
watch([picker, search], (_, __, cleanup) => {
  matches.value = []
  if (!picker.value || !row.value) return
  const cat = row.value.relations[picker.value]!.catalog
  const ctrl = new AbortController()
  const timer = setTimeout(async () => {
    try {
      const data = await mappingApi.terms(
        { catalog: cat, q: search.value.trim() || undefined, pageSize: 12 },
        ctrl.signal,
      )
      if (!ctrl.signal.aborted)
        matches.value = data.list.filter(
          v => cat !== term.value.catalog || v.reference !== term.value.reference,
        )
    } catch (e) {
      if (!ctrl.signal.aborted) error.value = apiErrorMessage(e, '搜索失败')
    }
  }, 180)
  cleanup(() => {
    clearTimeout(timer)
    ctrl.abort()
  })
})
function add(v: StandardTerm) {
  const k = picker.value
  names.value[k]![v.reference] = v.label
  links.value[k] = k.endsWith('_json') ? [...new Set([...links.value[k]!, v.reference])] : [v.reference]
  picker.value = ''
  search.value = ''
}
const changes = computed(() =>
  Object.entries(links.value).filter(
    ([k, v]) => JSON.stringify(v) !== JSON.stringify(row.value?.relations[k]?.refs),
  ),
)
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
      label: a === 'edit' ? label.value.trim() : undefined,
      aliases:
        a === 'edit'
          ? aliases.value
              .split('\n')
              .map(x => x.trim())
              .filter(Boolean)
          : undefined,
      relations: Object.fromEntries(changes.value),
      reason: reason.value.trim() || actions[a] + '知识词条',
      requestKey: requestKey.value,
    })
    emit('saved', '已更新「' + v.label + '」，当前词库版本 ' + data.version)
    editing.value = undefined
    tick.value++
  } catch (e) {
    error.value = apiErrorMessage(e, '保存失败')
  } finally {
    busy.value = false
  }
}
function goBack() {
  term.value = trail.value.pop()!
  tab.value = '基础信息'
}
function chooseRelation(k: string) {
  picker.value = picker.value === k ? '' : k
  search.value = ''
}
function cancelEdit() {
  editing.value = undefined
  error.value = ''
  picker.value = ''
}
</script>

<template>
  <RecordDrawer
    open
    expandable
    :title="row?.label || '词条详情'"
    :subtitle="catalogs[term.catalog] + ' · ' + term.reference"
    @close="!busy && emit('close')"
  >
    <template #heading-actions
      ><button v-if="trail.length && !editing" class="kb-link" @click="goBack">
        返回上一个词条
      </button></template
    >
    <template v-if="!editing" #tabs
      ><div class="kb-tabs">
        <button v-for="t in tabs" :key="t" :aria-pressed="tab === t" @click="tab = t">{{ t }}</button>
      </div></template
    >
    <div class="kb-detail">
      <p v-if="error" class="kb-error" role="alert">
        {{ error }} <button class="kb-link" @click="tick++">重新读取</button>
      </p>
      <p v-if="!row && !error">正在读取…</p>
      <template v-if="row">
        <form v-if="editing" class="kb-form" @submit.prevent="commit">
          <h3>{{ actions[editing] }}词条</h3>
          <template v-if="!confirming">
            <template v-if="editing === 'edit'"
              ><label>标准名称<input v-model="label" required maxlength="192" /></label>
              <label>别名（每行一个）<textarea v-model="aliases" rows="3" /></label
            ></template>
            <div
              v-for="k in editing === 'merge' ? ['standard_code'] : Object.keys(row.relations)"
              :key="k"
              class="kb-edit-link"
            >
              <strong>{{ fields[k] }}</strong>
              <button
                v-for="id in links[k]"
                :key="id"
                class="kb-chip"
                type="button"
                :aria-label="'移除' + names[k]?.[id]"
                @click="links[k] = links[k]!.filter(x => x !== id)"
              >
                {{ names[k]?.[id] }} ×
              </button>
              <button class="kb-link" type="button" @click="chooseRelation(k)">
                {{ picker === k ? '收起' : '选择' + catalogs[row.relations[k]!.catalog] }}
              </button>
              <div v-if="picker === k" class="kb-picker">
                <input
                  v-model="search"
                  type="search"
                  aria-label="搜索关联目标"
                  placeholder="搜索名称、别名或编码"
                  @keydown.enter.prevent
                />
                <button v-for="v in matches" :key="v.reference" type="button" @click="add(v)">
                  {{ v.label }} <small>{{ v.reference }} {{ v.qualifier }}</small>
                </button>
                <small v-if="!matches.length">暂无匹配项</small>
              </div>
            </div>
          </template>
          <template v-else>
            <p>
              当前引用涉及 {{ row.counts.resume || 0 }} 份简历、{{ row.counts.talent || 0 }} 个人才和
              {{ row.counts.job || 0 }} 个岗位。
            </p>
            <p v-if="editing === 'disable'">停用后不再参与新的自动匹配，历史引用保留。</p>
            <p v-if="label !== row.label">标准名称改为 {{ label }}</p>
            <p v-if="aliases !== row.aliases.join('\n')">新别名清单为 {{ aliases || '空' }}</p>
            <p v-for="[k, refs] in changes" :key="k">
              {{ fields[k] }}更新为 {{ refs.map(id => names[k]?.[id]).join('、') || '空' }}
            </p>
            <p v-if="editing === 'merge' || changes.some(([k]) => k === 'standard_code')">
              归一后保留原始编码，等价关系可用于资格核验。请确认含义与适用范围完全相同。
            </p>
            <label>操作说明<input v-model="reason" placeholder="可补充判断依据" maxlength="500" /></label>
          </template>
          <div class="kb-toolbar">
            <button
              class="kb-primary"
              :disabled="busy || (editing === 'merge' && !links.standard_code?.length)"
            >
              {{ confirming ? '确认' + actions[editing] : '核对变更' }}
            </button>
            <button
              v-if="confirming && ['edit', 'merge'].includes(editing)"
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
        <dl v-else-if="tab === '基础信息'" class="kb-info">
          <dt>标准名称</dt>
          <dd>{{ row.label }}</dd>
          <dt>状态</dt>
          <dd>{{ states[row.state] }}</dd>
          <dt>知识来源</dt>
          <dd>{{ origins[row.origin] }}</dd>
          <dt>更新时间</dt>
          <dd>{{ row.updatedAt }}</dd>
          <template v-for="(value, k) in row.fields" :key="k"
            ><dt>{{ fields[k] }}</dt>
            <dd>{{ showValue(k, value) }}</dd></template
          >
          <dt>业务引用</dt>
          <dd>
            <button class="kb-link" @click="tab = '业务来源'">
              简历 {{ row.counts.resume || 0 }}　人才 {{ row.counts.talent || 0 }}　岗位
              {{ row.counts.job || 0 }}
            </button>
          </dd>
        </dl>
        <template v-else-if="tab === '别名与归一' || tab === '知识关系'">
          <dl class="kb-info">
            <template v-if="tab === '别名与归一'"
              ><dt>别名</dt>
              <dd>{{ row.aliases.join('、') || '暂无别名' }}</dd></template
            >
            <template v-for="k in tab === '别名与归一' ? ['standard_code'] : relationKeys" :key="k">
              <dt>{{ fields[k] }}</dt>
              <dd>
                <span v-if="!row.relations[k]?.refs.length">未设置</span>
                <button
                  v-for="(id, i) in row.relations[k]?.refs"
                  :key="id"
                  class="kb-chip"
                  @click="navigate({ catalog: row.relations[k]!.catalog, reference: String(id) })"
                >
                  {{ row.relations[k]?.labels?.[i] || id }}
                </button>
              </dd>
            </template>
          </dl>
          <p v-for="rule in row.rules" :key="rule.relation + rule.ref">
            特殊关系 {{ rule.relation }} · {{ rule.ref }} ·
            {{ !rule.enabled ? '停用' : rule.gate ? '允许资格核验' : '不用于资格核验' }}
          </p>
        </template>
        <BusinessSources v-else-if="tab === '业务来源'" :term="term" @open="navigate" />
        <template v-else>
          <p v-if="!row.history.length" class="kb-empty">暂无已记录的操作。</p>
          <article v-for="(item, i) in row.history" :key="i" class="kb-event">
            <b>{{ actions[item.action] || item.action }} · {{ methods[item.method] }}</b
            >　{{ item.scope === 'catalog' ? '全局词条' : '局部绑定' }}
            <p>{{ item.reason }}</p>
            <small>{{ item.at }} · {{ item.by }}</small>
          </article>
        </template>
      </template>
    </div>
    <template v-if="row && !editing" #footer>
      <div class="kb-toolbar">
        <RouterLink
          v-if="row.state === 3"
          class="kb-link"
          :to="{ query: { view: 'decisions', tab: 'skills', code: row.reference } }"
          @click="emit('close')"
          >查看技能候选</RouterLink
        >
        <template v-else>
          <button class="kb-primary" @click="begin('edit')">编辑词条</button>
          <button v-if="row.state === 1" class="kb-link" @click="begin('merge')">归一合并</button>
          <button class="kb-link" @click="begin(row.state === 1 ? 'disable' : 'enable')">
            {{ row.state === 1 ? '停用' : '启用' }}
          </button>
        </template>
      </div>
    </template>
  </RecordDrawer>
</template>
