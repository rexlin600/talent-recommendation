<script setup lang="ts">
import { selectRowControl } from './selectRow'
import RecordTable from '../../components/management/RecordTable.vue'
import { Link, Search } from '@element-plus/icons-vue'
import { computed, nextTick, onBeforeUnmount, ref, useId, watch } from 'vue'
import { entryCodeRule, languageTags, newRequestKey, showValue, skillKinds } from '../../api/knowledge'
import {
  catalogLabels,
  mappingActionLabels,
  mappingApi,
  type MappingDecision,
  type MappingOccurrence,
  type MappingReceipt,
  type NewTerm,
  type StandardTerm,
} from '../../api/mappings'
import RecordDrawer from '../../components/management/RecordDrawer.vue'
import { evidenceFieldLabel } from '../resumes/resumeProfileFields'
import MappingEvidence from './MappingEvidence.vue'

const props = defineProps<{
  items: MappingOccurrence[]
  selectedOnly?: boolean
  operations?: boolean
  scopeCount?: number
  scopeKey?: string
  bindingCandidates?: (StandardTerm & { aliases?: string[] })[]
  submitDecision?: (decision: MappingDecision) => Promise<MappingReceipt>
}>()
const emit = defineEmits<{ close: []; applied: [receipt: MappingReceipt] }>()

const actionEffects = {
  bind: '将所选出现项关联到已有标准词条。',
  create: '创建标准词条并关联所选出现项。',
  ignore: '将所选项标记为已忽略并记录理由。',
  defer: '将所选项标记为暂缓，供后续继续审核。',
} satisfies Record<MappingDecision['action'], string>
const formId = useId()
const action = ref<MappingDecision['action']>('bind')
const defaultReason = '人工审核'
const reason = ref(props.operations ? '' : defaultReason)
const label = ref('')
const code = ref('')
const qualifier = ref('')
const certificateType = ref<number | ''>('')
const validityMode = ref<'' | 'permanent' | 'months' | 'days'>('')
const validityCount = ref<number | ''>('')
const selectedLanguageTag = ref<(typeof languageTags)[number] | ''>('')
const publishAlias = ref(false)
const busy = ref(false)
const issue = ref('')
const issueElement = ref<HTMLElement>()

const searchDraft = ref('')
const searchQuery = ref('')
const searchPage = ref(1)
const candidateMode = ref(props.operations && !!props.bindingCandidates?.length)
const verifiedCandidates = ref<StandardTerm[]>()
const candidateAliases = computed(
  () => new Map(props.bindingCandidates?.map(term => [term.reference, term.aliases])),
)
const pageSize = computed(() => (props.operations ? 5 : 6))
const loadedPage = ref(0)
const termViewport = ref<HTMLElement>()
const terms = ref<StandardTerm[]>([])
const termCount = ref(0)
const termsBusy = ref(false)
const termsIssue = ref('')
const chosen = ref<StandardTerm | null>(null)
let searchRequest: AbortController | undefined
let previousSubmission: { payload: string; key: string } | undefined

const catalog = computed(() => {
  const first = props.items[0]?.catalog
  return props.items.every(item => item.catalog === first) ? first : undefined
})
const catalogLabel = computed(() => (catalog.value ? catalogLabels[catalog.value] : ''))
const availableActions = computed(() =>
  (['bind', 'create', 'ignore', 'defer'] as const).filter(
    value => catalog.value !== 'region' || value !== 'create',
  ),
)
const isBinding = computed(() => action.value === 'bind' || action.value === 'create')
const actionEffect = computed(() => {
  if (isBinding.value && props.items.some(item => item.jobId || item.talentId)) {
    return '审核通过后，受影响的画像将采用标准词条，新的对照和推荐将按更新后的词条核对。'
  }
  return actionEffects[action.value]
})
const resumeCount = computed(
  () => new Set(props.items.flatMap(item => (item.resumeId ? [item.resumeId] : []))).size,
)
const jobCount = computed(() => new Set(props.items.flatMap(item => (item.jobId ? [item.jobId] : []))).size)
const commonOriginal = computed(() => {
  const first = props.items[0]
  return first && props.items.every(item => item.termKey === first.termKey) ? first.original : ''
})
const originalTerms = computed(() => [...new Set(props.items.map(item => item.original))])
const invalidScope = computed(() => {
  if (props.scopeCount === 0) return '没有选中可处理的来源。'
  if (!props.items.length || (!props.submitDecision && props.items.length > 200))
    return '请选择 1 至 200 处出现项。'
  if (props.items.some(item => !item.editable)) return '所选范围含只读条目，请刷新并重新选择。'
  if (!catalog.value) return '请按词库分别提交。'
  return ''
})
const sourceQualifiers = computed(() =>
  props.items.map(item => item.qualifiers).filter(values => values.length),
)
const qualifierKey = (text: string) => text.normalize('NFKC').trim().replace(/\s+/g, ' ').toLowerCase()
const commonQualifiers = computed(() => [...new Set(sourceQualifiers.value[0] ?? [])].filter(qualifies))
const incompatibleScope = computed(
  () => isBinding.value && sourceQualifiers.value.length > 0 && commonQualifiers.value.length === 0,
)
const qualifierOptions = computed(() => {
  if (commonQualifiers.value.length) return commonQualifiers.value
  return catalog.value === 'skill' ? Object.keys(skillKinds) : []
})
const qualifierLabel = computed(() => {
  if (catalog.value === 'skill') return '技能种类'
  if (catalog.value === 'major') return '专业目录'
  if (catalog.value === 'certificate') return '颁发机构'
  return ''
})
const codeRule = computed(() => (catalog.value ? entryCodeRule(catalog.value) : undefined))
const requiresPickedTerm = computed(
  () => action.value === 'bind' || (action.value === 'create' && catalog.value === 'position'),
)
const picker = computed(() => {
  if (invalidScope.value || incompatibleScope.value) return undefined
  if (action.value === 'bind') return catalog.value
  if (action.value === 'create' && catalog.value === 'position') return 'industry'
  return undefined
})
const searchPages = computed(() => Math.max(1, Math.ceil(termCount.value / pageSize.value)))

function qualifies(value?: string | null) {
  const key = qualifierKey(value ?? '')
  return sourceQualifiers.value.every(group => group.some(option => qualifierKey(option) === key))
}

function readableError(cause: unknown, fallback: string) {
  return cause instanceof Error && cause.message ? cause.message : fallback
}

async function loadTerms(append = false) {
  if (append && (termsBusy.value || loadedPage.value >= searchPages.value)) return
  searchRequest?.abort()
  termsIssue.value = ''
  const page = append ? loadedPage.value + 1 : searchPage.value
  if (!append) {
    terms.value = []
    termCount.value = 0
    loadedPage.value = 0
    if (termViewport.value) termViewport.value.scrollTop = 0
  }
  const currentCatalog = picker.value
  if (!currentCatalog) {
    termsBusy.value = false
    termCount.value = 0
    return
  }
  const controller = new AbortController()
  searchRequest = controller
  termsBusy.value = true
  try {
    if (candidateMode.value && props.operations) {
      const suggested = props.bindingCandidates ?? []
      const verified =
        verifiedCandidates.value ??
        (
          await Promise.all(
            suggested.map(async candidate => {
              try {
                const response = await mappingApi.terms(
                  {
                    catalog: currentCatalog,
                    q: candidate.reference,
                    pageNo: 1,
                    pageSize: 5,
                  },
                  controller.signal,
                )
                return response.list.find(
                  term => term.reference === candidate.reference && qualifies(term.qualifier),
                )
              } catch (cause) {
                if (controller.signal.aborted) return undefined
                throw cause
              }
            }),
          )
        ).filter((term): term is StandardTerm => !!term)
      if (searchRequest !== controller || controller.signal.aborted) return
      if (!verified.length) {
        candidateMode.value = false
        return
      }
      const firstCandidateLoad = !verifiedCandidates.value
      verifiedCandidates.value = verified
      if (firstCandidateLoad && suggested.length === 1 && !chosen.value) chosen.value = verified[0]!
      const currentPage = verified.slice((page - 1) * pageSize.value, page * pageSize.value)
      terms.value = append ? [...terms.value, ...currentPage] : currentPage
      termCount.value = verified.length
      loadedPage.value = page
      return
    }
    const data = await mappingApi.terms(
      {
        catalog: currentCatalog,
        q: searchQuery.value || undefined,
        pageNo: page,
        pageSize: pageSize.value,
      },
      controller.signal,
    )
    if (searchRequest === controller && !controller.signal.aborted) {
      const existing = new Set(terms.value.map(term => term.reference))
      terms.value = append
        ? [...terms.value, ...data.list.filter(term => !existing.has(term.reference))]
        : data.list
      termCount.value = data.total
      loadedPage.value = page
    }
  } catch (cause) {
    if (searchRequest === controller && !controller.signal.aborted) {
      termsIssue.value = readableError(cause, '读取标准词条失败，请重试。')
    }
  } finally {
    if (searchRequest === controller && !controller.signal.aborted) termsBusy.value = false
  }
}

const pickerColumns = computed(() => [
  { key: 'term', label: '词条名称', width: 165, minWidth: 104, grow: true },
  { key: 'code', label: '编码', width: 118, minWidth: 92, grow: true },
  { key: 'description', label: candidateMode.value ? '别名 / 描述' : '描述', width: 188, minWidth: 110, grow: true },
])
const pickerRows = computed(() => terms.value.map(item => ({ id: item.reference, item })))

function loadMoreOnScroll(event: Event) {
  const viewport = event.currentTarget as HTMLElement
  if (viewport.scrollHeight - viewport.scrollTop - viewport.clientHeight < 16 && !termsIssue.value) {
    void loadTerms(true)
  }
}

function browseAllTerms() {
  candidateMode.value = false
  searchDraft.value = ''
  searchQuery.value = ''
  searchPage.value = 1
}

function findTerms() {
  const query = searchDraft.value.trim()
  if (candidateMode.value) {
    candidateMode.value = false
    searchQuery.value = query
    searchPage.value = 1
    return
  }
  if (query === searchQuery.value && searchPage.value === 1) {
    void loadTerms()
    return
  }
  searchQuery.value = query
  searchPage.value = 1
}

function showIssue(message: string) {
  issue.value = message
  void nextTick(() => issueElement.value?.focus())
}

async function submit() {
  const currentCatalog = catalog.value
  if (!currentCatalog || busy.value || invalidScope.value || incompatibleScope.value) return
  if (requiresPickedTerm.value && !chosen.value) {
    showIssue(action.value === 'bind' ? '请选择要绑定的启用词条。' : '请选择岗位所属的启用行业。')
    return
  }
  if (
    action.value === 'create' &&
    currentCatalog === 'certificate' &&
    (validityMode.value === 'months' || validityMode.value === 'days') &&
    (typeof validityCount.value !== 'number' ||
      !Number.isInteger(validityCount.value) ||
      validityCount.value < 1 ||
      validityCount.value > 65535)
  ) {
    showIssue('有效期请输入 1 至 65,535 之间的整数。')
    return
  }
  const duration = typeof validityCount.value === 'number' ? validityCount.value : undefined
  const newTerm: NewTerm | undefined =
    action.value === 'create'
      ? {
          label: label.value.trim(),
          code: code.value.trim() || undefined,
          qualifier: qualifier.value.trim() || undefined,
          industryCode: currentCatalog === 'position' ? chosen.value?.reference : undefined,
          languageTag: currentCatalog === 'language' ? selectedLanguageTag.value || undefined : undefined,
          certificateType: typeof certificateType.value === 'number' ? certificateType.value : undefined,
          validityMonths:
            currentCatalog === 'certificate'
              ? validityMode.value === 'permanent'
                ? 0
                : validityMode.value === 'months'
                  ? duration
                  : undefined
              : undefined,
          validityDays:
            currentCatalog === 'certificate' && validityMode.value === 'days' ? duration : undefined,
        }
      : undefined
  if (newTerm && currentCatalog === 'language' && !selectedLanguageTag.value) {
    showIssue('请填写语种。')
    return
  }
  if (newTerm && !newTerm.label) {
    showIssue('请填写标准名称。')
    return
  }
  const body = {
    action: action.value,
    catalog: currentCatalog,
    items: props.items.map(item => ({
      id: item.id,
      revision: item.revision,
      sense: item.sense || undefined,
      autoRevision: item.autoRevision || undefined,
    })),
    targetReference: action.value === 'bind' ? chosen.value?.reference : undefined,
    newTerm,
    selectedOnly: props.selectedOnly,
    publishAlias: action.value === 'bind' && publishAlias.value,
    reason: !props.operations && isBinding.value ? defaultReason : reason.value.trim() || defaultReason,
  }
  const payload = JSON.stringify([body, props.scopeKey])
  if (previousSubmission?.payload !== payload) previousSubmission = { payload, key: newRequestKey() }
  busy.value = true
  issue.value = ''
  try {
    const receipt = await (props.submitDecision ?? mappingApi.decide)({
      ...body,
      requestKey: previousSubmission.key,
    })
    emit('applied', receipt)
  } catch (cause) {
    showIssue(readableError(cause, '提交审核决定失败，请原样重试。'))
  } finally {
    busy.value = false
  }
}

function close() {
  if (!busy.value) emit('close')
}

function chooseTerm(term: StandardTerm) {
  chosen.value = term
  if (!props.operations) publishAlias.value = false
}

function resetAction(target: StandardTerm | null = null) {
  issue.value = ''
  chosen.value = target
  publishAlias.value = false
  searchPage.value = 1
  searchDraft.value =
    action.value === 'bind' && !props.operations ? target?.reference || commonOriginal.value : ''
  searchQuery.value = searchDraft.value
  if (action.value === 'create') {
    label.value = commonOriginal.value
    code.value = ''
    qualifier.value = commonQualifiers.value.length === 1 ? commonQualifiers.value[0]! : ''
    certificateType.value = ''
    validityMode.value = ''
    validityCount.value = ''
    selectedLanguageTag.value = ''
  }
}

const suggestion = props.items[0]?.suggestion
const consistentSuggestion =
  suggestion &&
  props.items.every(
    item =>
      item.suggestion?.action === suggestion.action &&
      item.suggestion.target?.reference === suggestion.target?.reference,
  ) &&
  (suggestion.action !== 'create' ||
    (!!commonOriginal.value && (!sourceQualifiers.value.length || commonQualifiers.value.length > 0)))
if (
  !props.operations &&
  consistentSuggestion &&
  availableActions.value.some(value => value === suggestion.action)
)
  action.value = suggestion.action
resetAction(consistentSuggestion && suggestion.action === action.value ? suggestion.target : undefined)

watch([action, catalog], () => resetAction())
watch([picker, searchQuery, searchPage, candidateMode], () => void loadTerms(), { immediate: true })
onBeforeUnmount(() => searchRequest?.abort())
</script>

<template>
  <RecordDrawer
    open
    :title="operations ? '绑定现有' : '处理词条映射'"
    :class="{ 'record-detail kb-entry-drawer': operations }"
    @close="close"
  >
    <form
      :aria-label="operations ? '当前词条决策' : undefined"
      :role="operations ? 'region' : undefined"
      :id="formId"
      class="drawer-stack mapping-decision"
      :class="{ 'entry-form decision-operations': operations }"
      :aria-busy="busy"
      @submit.prevent="submit"
    >
      <section v-if="!operations" class="detail-section scope-detail" :aria-labelledby="formId + '-scope'">
        <div class="detail-section-heading scope-heading">
          <h3 :id="formId + '-scope'">处理范围</h3>
          <span
            >{{ items.length }} 处词条<template v-if="resumeCount"> · {{ resumeCount }} 份简历</template
            ><template v-if="jobCount"> · {{ jobCount }} 个岗位</template></span
          >
        </div>
        <dl v-if="catalogLabel" class="scope-catalog">
          <dt>目标知识库</dt>
          <dd>{{ catalogLabel }}</dd>
        </dl>
        <ul
          v-if="items.length"
          class="scope-items"
          :class="{ 'scope-batch': items.length > 1 }"
          aria-label="所选词条来源"
          :tabindex="items.length > 1 ? 0 : undefined"
        >
          <li v-for="item in items" :key="item.id">
            <dl class="detail-facts scope-fields">
              <div>
                <dt>字段原文</dt>
                <dd class="scope-original">{{ item.original }}</dd>
              </div>
              <div v-if="item.jobId">
                <dt>岗位要求</dt>
                <dd>{{ item.candidateName || '岗位' }} #{{ item.jobId }}</dd>
              </div>
              <div v-else-if="item.talentId">
                <dt>人才画像</dt>
                <dd>人才 #{{ item.talentId }}</dd>
              </div>
              <div v-else>
                <dt>简历字段</dt>
                <dd>{{ evidenceFieldLabel(item.path) }}</dd>
              </div>
            </dl>
            <div class="scope-source">
              <span v-if="item.resumeId"
                >{{ item.candidateName }} #{{ item.resumeId }} ·
                {{ item.confirmed ? '已确认' : '待复核' }}</span
              >
              <span v-if="item.context">{{ item.context }}</span>
              <span v-if="item.qualifiers.length"
                ><span class="scope-label">适用限定</span> {{ item.qualifiers.join(' / ') }}</span
              >
            </div>
            <MappingEvidence :item="item" />
          </li>
        </ul>
        <p v-if="invalidScope" class="inline-error" role="alert">{{ invalidScope }}</p>
      </section>

      <p v-if="operations && invalidScope" class="inline-error" role="alert">{{ invalidScope }}</p>
      <fieldset v-if="!invalidScope" class="form-fieldset" :disabled="busy">
        <section
          :class="{ 'detail-section': !operations }"
          :aria-labelledby="operations ? undefined : formId + '-method'"
        >
          <h3 v-if="!operations" :id="formId + '-method'">处理方式</h3>
          <div v-if="!operations" class="decision-options" role="radiogroup" aria-label="审核选项">
            <label v-for="value in availableActions" :key="value">
              <input v-model="action" type="radio" :name="formId + '-action'" :value="value" />
              {{ mappingActionLabels[value] }}
            </label>
          </div>
          <p v-if="!operations" class="decision-effect" aria-live="polite">{{ actionEffect }}</p>
          <p v-if="incompatibleScope" class="inline-error" role="alert">
            所选字段的适用限定不同，请按限定分别绑定。
          </p>
          <div v-else-if="isBinding" :class="operations ? 'entry-sections' : 'decision-target'">
            <section v-if="operations" class="bind-context" aria-label="当前词条">
              <dl class="entry-context">
                <div>
                  <dt>知识库</dt>
                  <dd>{{ catalogLabel }}</dd>
                </div>
                <div>
                  <dt>原词</dt>
                  <dd>
                    <span v-for="original in originalTerms" :key="original">{{ original }}</span>
                  </dd>
                </div>
              </dl>
              <label class="check-label bind-alias">
                <input v-model="publishAlias" type="checkbox" />
                {{ originalTerms.length > 1 ? '将所选词条作为别名' : '将当前词条作为别名' }}
              </label>
            </section>
            <section v-if="action === 'create'" class="create-term-fields" aria-label="待新增词条">
              <h4>向「{{ catalogLabel }}」新增词条</h4>
              <div class="form-grid">
                <label class="form-field">
                  <span>{{ catalog === 'company' ? '统一社会信用代码 *' : '词条编码' }}</span>
                  <input
                    v-model.trim="code"
                    :maxlength="codeRule?.length ?? 64"
                    :pattern="codeRule?.pattern"
                    :required="catalog === 'company'"
                    :placeholder="codeRule?.hint || '留空时由系统分配'"
                  />
                </label>
                <label class="form-field">
                  <span>标准名称 *</span>
                  <input v-model="label" maxlength="192" required />
                </label>
                <label v-if="qualifierLabel" class="form-field">
                  <span
                    >{{ qualifierLabel
                    }}{{ catalog === 'major' && !qualifierOptions.length ? '' : ' *' }}</span
                  >
                  <select v-if="qualifierOptions.length" v-model="qualifier" required>
                    <option value="" disabled>请选择</option>
                    <option v-for="value in qualifierOptions" :key="value" :value="value">
                      {{ catalog === 'skill' ? showValue('skill_kind', value) : value }}
                    </option>
                  </select>
                  <input
                    v-else
                    v-model.trim="qualifier"
                    :maxlength="catalog === 'certificate' ? 192 : 32"
                    :required="catalog === 'certificate'"
                  />
                </label>
                <label v-if="catalog === 'language'" class="form-field"
                  ><span>语种 *</span>
                  <select v-model="selectedLanguageTag" required>
                    <option value="" disabled>请选择语种</option>
                    <option v-for="tag in languageTags" :key="tag" :value="tag">{{ tag }}</option>
                  </select>
                </label>
                <label v-if="catalog === 'certificate'" class="form-field">
                  <span>证书类型 *</span>
                  <select v-model="certificateType" required>
                    <option value="" disabled>请选择</option>
                    <option :value="1">职业资格</option>
                    <option :value="2">专业认证</option>
                    <option :value="3">其他证书</option>
                  </select>
                </label>
                <template v-if="catalog === 'certificate'">
                  <label class="form-field">
                    <span>有效期 <small class="field-hint">可选</small></span>
                    <select v-model="validityMode" @change="validityCount = ''">
                      <option value="">待核实</option>
                      <option value="permanent">长期有效</option>
                      <option value="months">按月</option>
                      <option value="days">按天</option>
                    </select>
                  </label>
                  <label v-if="validityMode === 'months' || validityMode === 'days'" class="form-field">
                    <span>{{ validityMode === 'months' ? '有效月数' : '有效天数' }}</span>
                    <input
                      v-model.number="validityCount"
                      type="number"
                      min="1"
                      max="65535"
                      step="1"
                      required
                    />
                  </label>
                </template>
              </div>
            </section>
            <section v-if="picker" class="decision-picker" aria-label="相关知识库">
              <div class="picker-heading">
                <h3 v-if="operations">
                  <Link aria-hidden="true" />{{ candidateMode ? '候选标准词条' : '选择标准词条' }}
                </h3>
                <h4 v-else>
                  {{
                    action === 'bind'
                      ? '从「' + catalogLabel + '」选择标准词条'
                      : '从「' + catalogLabels.industry + '」选择岗位所属行业 *'
                  }}
                </h4>
                <button
                  v-if="operations && candidateMode"
                  type="button"
                  class="text-button"
                  @click="browseAllTerms"
                >
                  浏览全部词条
                </button>
              </div>
              <div class="term-search">
                <label class="term-search-field">
                  <Search aria-hidden="true" />
                  <input
                    v-model="searchDraft"
                    type="search"
                    aria-label="搜索标准词条"
                    placeholder="名称、编码或别名"
                    maxlength="256"
                    @keydown.enter.prevent="findTerms"
                  />
                </label>
                <button class="term-search-button" type="button" @click="findTerms">搜索词条</button>
              </div>
              <p v-if="chosen && !operations" class="drawer-note chosen-term">
                已选择 {{ chosen.label }} · {{ chosen.reference
                }}<span v-if="chosen.qualifier"> · {{ chosen.qualifier }}</span>
              </p>
              <div
                v-if="operations"
                ref="termViewport"
                class="picker-viewport"
                role="region"
                aria-label="标准词条搜索结果"
                tabindex="0"
                @scroll.passive="loadMoreOnScroll"
              >
                <RecordTable v-if="terms.length"
                  table-id="knowledge-operations-bind-picker" label="相关知识库词条"
                  v-model:page="searchPage" v-model:page-size="pageSize" :total="termCount"
                  :columns="pickerColumns" :rows="pickerRows"
                  :row-class="({ item }) => ({ selected: chosen?.reference === item.reference })"
                  @row-click="(_, event) => selectRowControl(event)"
                  table-class="related-term-table" viewport-class="related-term-layout"
                  empty="没有匹配的启用词条。" header-only horizontal-table enforce-min-widths hide-empty hide-pagination
                >
                  <template #cell="{ row: { item: term }, column }">
                    <label v-if="column === 'term'">
                      <input
                        type="radio" data-row-select :name="formId + '-term'"
                        :checked="chosen?.reference === term.reference" :disabled="busy || !qualifies(term.qualifier)"
                        @change="chooseTerm(term)"
                      />
                      <span><strong>{{ term.label }}</strong>
                        <small v-if="term.qualifier">{{
                          catalog === 'skill' ? showValue('skill_kind', term.qualifier) : term.qualifier
                        }}</small>
                      </span>
                    </label>
                    <span v-else-if="column === 'code'" class="picker-code" :title="term.reference">{{ term.reference }}</span>
                    <template v-else-if="column === 'description'">
                      <small
                        v-if="candidateAliases.get(term.reference)?.length" class="picker-aliases"
                        :title="candidateAliases.get(term.reference)?.join('、')"
                      >别名：{{ candidateAliases.get(term.reference)?.join('、') }}</small>
                      <span
                        v-if="term.description || !candidateAliases.get(term.reference)?.length"
                        class="picker-description" :title="term.description || undefined"
                      >{{ term.description || '—' }}</span>
                    </template>
                  </template>
                </RecordTable>
                <p v-if="termsBusy" role="status" class="secondary picker-result-note">正在读取词条…</p>
                <div v-else-if="termsIssue" class="term-search-error picker-result-note">
                  <p class="inline-error" role="alert">{{ termsIssue }}</p>
                  <button class="text-button" type="button" @click="loadTerms(loadedPage > 0)">重试</button>
                </div>
                <p v-else-if="!terms.length" class="secondary picker-result-note">没有匹配的启用词条。</p>
                <button
                  v-else-if="loadedPage < searchPages"
                  class="text-button picker-more"
                  type="button"
                  @click="loadTerms(true)"
                >
                  加载更多词条
                </button>
              </div>
              <div v-if="operations" class="picker-selection" aria-label="已选词条">
                <p class="secondary" role="status">
                  {{ chosen ? '已选 1 个词条' : '未选择词条' }}
                </p>
                <ul v-if="chosen">
                  <li>
                    <button
                      type="button"
                      class="text-button"
                      :aria-label="'移除词条 ' + chosen.label"
                      @click="chosen = null"
                    >
                      {{ chosen.label }} <small>{{ chosen.reference }}</small>
                      <span aria-hidden="true">×</span>
                    </button>
                  </li>
                </ul>
              </div>
              <template v-if="!operations">
                <p v-if="termsBusy" role="status" class="secondary">正在读取词条…</p>
                <div v-else-if="termsIssue" class="term-search-error">
                  <p class="inline-error" role="alert">{{ termsIssue }}</p>
                  <button class="text-button" type="button" @click="loadTerms()">重试</button>
                </div>
                <ul v-else-if="terms.length" class="drawer-list term-choices" aria-label="标准词条结果">
                  <li v-for="term in terms" :key="term.reference" @click="selectRowControl">
                    <label>
                      <input
                        type="radio" data-row-select
                        :name="formId + '-term'"
                        :checked="chosen?.reference === term.reference"
                        :disabled="busy || (action === 'bind' && !qualifies(term.qualifier))"
                        @change="chooseTerm(term)"
                      />
                      <span
                        ><strong>{{ term.label }}</strong
                        ><small
                          >{{ term.reference
                          }}<template v-if="term.qualifier"> · {{ term.qualifier }}</template
                          ><template v-if="action === 'bind' && !qualifies(term.qualifier)">
                            · 限定不符</template
                          ></small
                        ></span
                      >
                    </label>
                  </li>
                </ul>
                <p v-else class="secondary">没有匹配的启用词条。</p>
                <div v-if="searchPages > 1 && !termsIssue" class="term-pagination" aria-label="词条分页">
                  <button
                    class="register-button"
                    type="button"
                    :disabled="termsBusy || searchPage <= 1"
                    @click="searchPage--"
                  >
                    上一页
                  </button>
                  <span>第 {{ searchPage }} / {{ searchPages }} 页</span>
                  <button
                    class="register-button"
                    type="button"
                    :disabled="termsBusy || searchPage >= searchPages"
                    @click="searchPage++"
                  >
                    下一页
                  </button>
                </div>
              </template>
            </section>
          </div>
        </section>

        <label v-if="operations" class="form-field">
          <span>操作说明</span>
          <input v-model="reason" maxlength="1000" :placeholder="defaultReason" />
        </label>
        <section
          v-else-if="!isBinding || !incompatibleScope"
          class="detail-section"
          :aria-labelledby="formId + '-settings'"
        >
          <h3 :id="formId + '-settings'">提交设置</h3>
          <label v-if="!isBinding" class="form-field">
            <span>处理理由（可选）</span>
            <textarea v-model="reason" rows="2" maxlength="1000" :placeholder="defaultReason" />
          </label>
          <label v-else-if="action === 'bind' && chosen" class="check-label">
            <input v-model="publishAlias" type="checkbox" />
            将当前词加入该标准词条的别名
          </label>
        </section>
      </fieldset>
      <p v-if="issue" ref="issueElement" class="inline-error submit-issue" tabindex="-1" role="alert">
        {{ issue }}
      </p>
    </form>
    <template #footer>
      <button class="register-button" type="button" :disabled="busy" @click="close">取消</button>
      <button
        class="register-button primary"
        type="submit"
        :form="formId"
        :disabled="busy || !!invalidScope || incompatibleScope || (operations && !chosen)"
      >
        {{
          busy
            ? '正在提交…'
            : operations
              ? '确认绑定现有 · ' + (scopeCount ?? items.length) + ' 处'
              : '确认提交'
        }}
      </button>
    </template>
  </RecordDrawer>
</template>

<style scoped>
.decision-operations .form-fieldset {
  gap: var(--section-gap);
}
.decision-operations .decision-picker {
  margin: 0;
  min-width: 0;
}
.decision-operations .picker-heading {
  margin-bottom: 12px;
}
.bind-context dd span {
  display: block;
}
.bind-alias {
  margin-top: 10px;
}
.mapping-decision {
  min-width: 0;
}
.scope-detail {
  --detail-title-color: var(--ink);
}
.scope-heading {
  flex-wrap: wrap;
  gap: 2px 8px;
  margin-bottom: 6px;
}
.scope-heading h3 {
  margin: 0;
}
.scope-heading h3,
.scope-catalog dt,
.scope-fields dt,
.scope-label {
  color: var(--detail-title-color);
}
.scope-heading span {
  color: var(--quiet);
  font-size: var(--font-size-caption);
}
.scope-catalog {
  display: flex;
  flex-wrap: wrap;
  align-items: baseline;
  gap: 2px 8px;
  margin: 0;
}
.scope-catalog dt {
  font-size: var(--font-size-meta);
}
.scope-catalog dd {
  margin: 0;
  color: var(--accent);
  font-weight: var(--font-weight-semibold);
}
.scope-items {
  margin: 8px 0 0;
  padding: 0;
  list-style: none;
}
.scope-items > li {
  padding-block: 7px;
  border-top: 1px solid var(--soft-rule);
}
.scope-items > li:last-child {
  padding-bottom: 0;
}
.scope-batch {
  max-height: 240px;
  overflow: auto;
}
.scope-fields {
  grid-template-columns: repeat(auto-fit, minmax(min(100%, 174px), 1fr));
}
.scope-original {
  color: var(--ink);
  font-size: var(--font-size-subheading);
  font-weight: var(--font-weight-strong);
}
.scope-source {
  display: grid;
  gap: 2px;
  margin-top: 5px;
  color: var(--quiet);
  font-size: var(--font-size-caption);
}
.decision-options {
  display: flex;
  flex-wrap: wrap;
  gap: 6px;
}
.decision-options label {
  display: inline-flex;
  align-items: center;
  gap: 5px;
  padding: 5px 8px;
  border: 1px solid var(--rule);
  border-radius: 5px;
  font-size: var(--font-size-meta);
  cursor: pointer;
}
.decision-options label:has(:checked) {
  border-color: var(--accent);
  color: var(--accent);
  background: var(--accent-soft);
  font-weight: var(--font-weight-semibold);
}
.decision-options input {
  margin: 0;
}
.detail-section .decision-effect {
  margin-top: 5px;
  color: var(--quiet);
  font-size: var(--font-size-meta);
}
.decision-target {
  margin-top: 8px;
  padding-top: 8px;
  border-top: 1px solid var(--soft-rule);
}
.picker-selection {
  margin-top: 10px;
  font-size: var(--font-size-meta);
}
.picker-selection small {
  margin-inline: 4px;
  color: var(--quiet);
  font-size: var(--font-size-caption);
}
.picker-selection p {
  margin: 0 0 5px;
}
.picker-selection ul {
  display: flex;
  flex-wrap: wrap;
  gap: 4px 6px;
  max-height: 5rem;
  overflow: auto;
  list-style: none;
  padding: 0;
  margin: 0;
}
.picker-selection li button {
  padding: 3px 7px;
  border-radius: 5px;
  background: var(--overlay-muted);
}
.picker-heading {
  display: flex;
  align-items: baseline;
  justify-content: space-between;
  gap: 8px;
}
.picker-aliases {
  display: block;
  color: var(--quiet);
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}
.picker-viewport {
  margin-top: 8px;
  max-height: min(13rem, 31dvh);
  overflow: auto;
  overscroll-behavior: contain;
  border: 1px solid var(--soft-rule);
  border-radius: 5px;
}
.picker-viewport :deep(.related-term-layout) { overflow: visible; }
.picker-viewport :deep(.related-term-table) {
  margin-top: 0;
  text-align: left;
}
.picker-viewport :deep(.related-term-table th) {
  position: sticky;
  top: 0;
  z-index: 1;
  color: var(--quiet);
  background: var(--desk);
  font-size: var(--font-size-meta);
  white-space: nowrap;
}
.picker-result-note,
.picker-more {
  margin: 0;
  padding: 8px;
}
.picker-more {
  display: block;
  width: 100%;
  text-align: center;
}
.picker-viewport :deep(.related-term-table th),
.picker-viewport :deep(.related-term-table td) {
  padding: 10px;
  border-bottom: 1px solid var(--soft-rule);
  vertical-align: top;
  overflow-wrap: anywhere;
}
.picker-viewport :deep(.related-term-table th[draggable]) { padding-inline-end: 14px; }
.picker-viewport :deep(.related-term-table td[data-column='code']) {
  font-variant-numeric: tabular-nums;
  color: var(--quiet);
  font-size: var(--font-size-meta);
}
.picker-code {
  display: block;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}
.picker-viewport :deep(.related-term-table td[data-column='description']) {
  font-size: var(--font-size-meta);
  color: var(--quiet);
}
.picker-viewport :deep(.related-term-table label) {
  display: flex;
  align-items: flex-start;
  gap: 6px;
}
.picker-viewport :deep(.related-term-table label:has(input:enabled)) { cursor: pointer; }
.picker-viewport :deep(.related-term-table label input) {
  flex: none;
  margin: 3px 0 0;
}
.picker-description {
  display: -webkit-box;
  -webkit-box-orient: vertical;
  -webkit-line-clamp: 2;
  overflow: hidden;
}
.picker-viewport :deep(.related-term-table tr:has(input[data-row-select]:enabled):hover),
.picker-viewport :deep(.related-term-table .selected) {
  background: var(--accent-soft);
}
.decision-target .decision-picker:not(:first-child) {
  margin-top: var(--section-gap, 8px);
}
.picker-viewport :deep(.related-term-table label small) {
  display: block;
  color: var(--quiet);
  font-size: var(--font-size-caption);
}
.term-search,
.term-search-error,
.term-pagination {
  display: flex;
  align-items: center;
  gap: 6px;
}
.term-search-field {
  display: flex;
  align-items: center;
  gap: 7px;
  flex: 1;
  min-width: 0;
  min-height: var(--control-height, 34px);
  padding-inline: 10px;
  border: 1px solid var(--control-border);
  border-radius: 5px;
  background: var(--paper);
  color: var(--quiet);
}
.term-search-field:focus-within {
  border-color: var(--focus);
  box-shadow: 0 0 0 3px #d4ece2;
}
.term-search-field input:focus-visible {
  outline: none;
}
.term-search-field svg {
  width: 16px;
  height: 16px;
  flex: none;
}
.term-search-field input {
  flex: 1;
  min-width: 0;
  width: 100%;
  border: 0;
  outline: none;
  padding: 0;
  background: none;
  color: var(--ink);
  font: inherit;
}
.term-search-button {
  min-height: var(--control-height, 34px);
  padding: 6px 12px;
  border: 0;
  border-radius: 5px;
  background: var(--accent);
  color: var(--paper);
  font: inherit;
  font-weight: var(--font-weight-semibold);
  cursor: pointer;
  white-space: nowrap;
}
.term-search-error {
  justify-content: space-between;
}
.term-search-error p {
  margin-block: 5px;
}
.term-choices {
  margin-top: 6px;
}
.term-choices li {
  padding-block: 4px;
}
.term-choices label {
  display: flex;
  flex: 1;
  align-items: flex-start;
  gap: 6px;
  min-width: 0;
}
.term-choices label > span {
  min-width: 0;
  overflow-wrap: anywhere;
}
.term-choices label:has(:checked) {
  color: var(--accent);
}
.term-choices label:has(:disabled) {
  color: var(--quiet);
}
.term-pagination {
  justify-content: end;
  margin-top: 6px;
  color: var(--quiet);
  font-size: var(--font-size-meta);
}
.chosen-term {
  padding: 5px 7px;
}
.submit-issue {
  margin: 0;
  padding: 6px 8px;
  scroll-margin-block: 8px;
}
</style>
