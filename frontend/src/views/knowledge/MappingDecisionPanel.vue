<script setup lang="ts">
import { Search } from '@element-plus/icons-vue'
import { computed, nextTick, onBeforeUnmount, ref, useId, watch } from 'vue'
import { entryCodeRule, languageTags, showValue, skillKinds } from '../../api/knowledge'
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
  initialAction?: MappingDecision['action']
  actionLocked?: boolean
  inline?: boolean
  scopeCount?: number
  scopeKey?: string
  submitDecision?: (decision: MappingDecision) => Promise<MappingReceipt>
}>()
const emit = defineEmits<{ close: []; applied: [receipt: MappingReceipt] }>()

const actionEffects = {
  bind: '将所选出现项关联到已有标准词条。',
  create: '创建标准词条并关联所选出现项。',
  ignore: '将所选项标记为已忽略并记录理由。',
  defer: '将所选项标记为暂缓，供后续继续审核。',
} satisfies Record<MappingDecision['action'], string>
const inlineActionLabels = {
  create: '新增',
  bind: '绑定现有',
  ignore: '忽略',
  defer: '暂缓',
} satisfies Record<MappingDecision['action'], string>

const formId = useId()
const action = ref<MappingDecision['action']>('bind')
const defaultReason = '人工审核'
const reason = ref(defaultReason)
const label = ref('')
const code = ref('')
const qualifier = ref('')
const certificateType = ref<number | ''>('')
const selectedLanguageTag = ref<(typeof languageTags)[number] | ''>('')
const publishAlias = ref(false)
const busy = ref(false)
const issue = ref('')
const issueElement = ref<HTMLElement>()

const searchDraft = ref('')
const searchQuery = ref('')
const searchPage = ref(1)
const pageSize = props.inline ? 4 : 6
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
  (props.inline
    ? (['create', 'bind', 'ignore'] as const)
    : (['bind', 'create', 'ignore', 'defer'] as const)
  ).filter(
    value => (!props.inline || value !== 'defer') && (catalog.value !== 'region' || value !== 'create'),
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
const invalidScope = computed(() => {
  if (props.scopeCount === 0) return '没有选中来源，请在左侧至少保留一处。'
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
const picker = computed(() => {
  if (invalidScope.value || incompatibleScope.value) return undefined
  if (action.value === 'bind') return catalog.value
  if (action.value === 'create' && catalog.value === 'position') return 'industry'
  return undefined
})
const searchPages = computed(() => Math.max(1, Math.ceil(termCount.value / pageSize)))

function qualifies(value?: string | null) {
  const key = qualifierKey(value ?? '')
  return sourceQualifiers.value.every(group => group.some(option => qualifierKey(option) === key))
}

function readableError(cause: unknown, fallback: string) {
  return cause instanceof Error && cause.message ? cause.message : fallback
}

async function loadTerms() {
  searchRequest?.abort()
  termsIssue.value = ''
  terms.value = []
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
    const data = await mappingApi.terms(
      {
        catalog: currentCatalog,
        q: searchQuery.value || undefined,
        pageNo: searchPage.value,
        pageSize,
      },
      controller.signal,
    )
    if (searchRequest === controller && !controller.signal.aborted) {
      terms.value = data.list
      termCount.value = data.total
    }
  } catch (cause) {
    if (searchRequest === controller && !controller.signal.aborted) {
      termsIssue.value = readableError(cause, '读取标准词条失败，请重试。')
    }
  } finally {
    if (searchRequest === controller && !controller.signal.aborted) termsBusy.value = false
  }
}

function findTerms() {
  const query = searchDraft.value.trim()
  if (query === searchQuery.value && searchPage.value === 1) {
    void loadTerms()
    return
  }
  searchQuery.value = query
  searchPage.value = 1
}

function requestKey() {
  if (typeof crypto.randomUUID === 'function') return crypto.randomUUID()
  const bytes = crypto.getRandomValues(new Uint8Array(16))
  bytes[6] = (bytes[6]! & 15) | 64
  bytes[8] = (bytes[8]! & 63) | 128
  const hex = Array.from(bytes, value => value.toString(16).padStart(2, '0')).join('')
  return [hex.slice(0, 8), hex.slice(8, 12), hex.slice(12, 16), hex.slice(16, 20), hex.slice(20)].join('-')
}

function showIssue(message: string) {
  issue.value = message
  void nextTick(() => issueElement.value?.focus())
}

async function submit() {
  const currentCatalog = catalog.value
  if (!currentCatalog || busy.value || invalidScope.value || incompatibleScope.value) return
  if (picker.value && !chosen.value) {
    showIssue(action.value === 'bind' ? '请选择要绑定的启用词条。' : '请选择岗位所属的启用行业。')
    return
  }
  const newTerm: NewTerm | undefined =
    action.value === 'create'
      ? {
          label: label.value.trim(),
          code: code.value.trim() || undefined,
          qualifier: qualifier.value.trim() || undefined,
          industryCode: currentCatalog === 'position' ? chosen.value?.reference : undefined,
          languageTag: currentCatalog === 'language' ? selectedLanguageTag.value || undefined : undefined,
          certificateType: typeof certificateType.value === 'number' ? certificateType.value : undefined,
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
    reason: isBinding.value ? defaultReason : reason.value.trim() || defaultReason,
  }
  const payload = JSON.stringify([body, props.scopeKey])
  if (previousSubmission?.payload !== payload) previousSubmission = { payload, key: requestKey() }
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
  publishAlias.value = false
}

function resetAction(target: StandardTerm | null = null) {
  issue.value = ''
  chosen.value = target
  publishAlias.value = false
  searchPage.value = 1
  searchDraft.value = action.value === 'bind' ? target?.reference || commonOriginal.value : ''
  searchQuery.value = searchDraft.value
  if (action.value === 'create') {
    label.value = commonOriginal.value
    code.value = ''
    qualifier.value = commonQualifiers.value.length === 1 ? commonQualifiers.value[0]! : ''
    certificateType.value = ''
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
if (props.initialAction && availableActions.value.some(value => value === props.initialAction))
  action.value = props.initialAction
else if (consistentSuggestion && availableActions.value.some(value => value === suggestion.action))
  action.value = suggestion.action
resetAction(consistentSuggestion && suggestion.action === action.value ? suggestion.target : undefined)

watch([action, catalog], () => resetAction())
watch([picker, searchQuery, searchPage], () => void loadTerms(), { immediate: true })
onBeforeUnmount(() => searchRequest?.abort())
</script>

<template>
  <component
    :is="inline ? 'div' : RecordDrawer"
    v-bind="inline ? {} : { open: true, title: '处理词条映射' }"
    @close="close"
  >
    <form
      :id="formId"
      class="drawer-stack mapping-decision"
      :class="{ 'decision-inline': inline }"
      :aria-busy="busy"
      @submit.prevent="submit"
    >
      <section v-if="!inline" class="detail-section scope-detail" :aria-labelledby="formId + '-scope'">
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

      <p v-if="inline && invalidScope" class="inline-error" role="alert">{{ invalidScope }}</p>
      <fieldset v-if="!invalidScope" class="form-fieldset" :disabled="busy">
        <section class="detail-section" :aria-labelledby="inline ? undefined : formId + '-method'">
          <h3 v-if="!inline" :id="formId + '-method'">处理方式</h3>
          <div v-if="!actionLocked" class="decision-options" role="radiogroup" aria-label="审核选项">
            <label v-for="value in availableActions" :key="value">
              <input v-model="action" type="radio" :name="formId + '-action'" :value="value" />
              {{ inline ? inlineActionLabels[value] : mappingActionLabels[value] }}
            </label>
          </div>
          <p v-if="!inline" class="decision-effect" aria-live="polite">{{ actionEffect }}</p>
          <p v-if="incompatibleScope" class="inline-error" role="alert">
            所选字段的适用限定不同，请按限定分别绑定。
          </p>
          <div v-else-if="isBinding" class="decision-target">
            <template v-if="action === 'create'">
              <h4>向「{{ catalogLabel }}」新增词条</h4>
              <div class="form-grid">
                <label class="form-field">
                  <span>标准名称 *</span>
                  <input v-model="label" maxlength="192" required />
                </label>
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
                <label v-if="catalog === 'language'" class="form-field"><span>语种 *</span>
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
              </div>
            </template>
            <div v-if="picker" class="decision-picker">
              <h4>
                {{
                  action === 'bind'
                    ? `从「${catalogLabel}」选择标准词条`
                    : `从「${catalogLabels.industry}」选择岗位所属行业 *`
                }}
              </h4>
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
              <p v-if="chosen" class="drawer-note chosen-term">
                已选择 {{ chosen.label }} · {{ chosen.reference
                }}<span v-if="chosen.qualifier"> · {{ chosen.qualifier }}</span>
              </p>
              <p v-if="termsBusy" role="status" class="secondary">正在读取词条…</p>
              <div v-else-if="termsIssue" class="term-search-error">
                <p class="inline-error" role="alert">{{ termsIssue }}</p>
                <button class="text-button" type="button" @click="loadTerms">重试</button>
              </div>
              <ul v-else-if="terms.length" class="drawer-list term-choices" aria-label="标准词条结果">
                <li v-for="term in terms" :key="term.reference">
                  <label>
                    <input
                      type="radio"
                      :name="formId + '-term'"
                      :checked="chosen?.reference === term.reference"
                      :disabled="action === 'bind' && !qualifies(term.qualifier)"
                      @change="chooseTerm(term)"
                    />
                    <span
                      ><strong>{{ term.label }}</strong
                      ><small
                        >{{ term.reference }}<template v-if="term.qualifier"> · {{ term.qualifier }}</template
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
            </div>
          </div>
        </section>

        <section
          v-if="
            inline
              ? !isBinding || (action === 'bind' && chosen && !incompatibleScope)
              : !isBinding || !incompatibleScope
          "
          class="detail-section"
          :aria-labelledby="inline ? undefined : formId + '-settings'"
        >
          <h3 v-if="!inline" :id="formId + '-settings'">提交设置</h3>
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
      <div v-if="inline" class="inline-decision-footer">
        <button class="inline-submit" type="submit" :disabled="busy || !!invalidScope || incompatibleScope">
          {{
            busy
              ? '正在提交…'
              : '确认' + inlineActionLabels[action] + ' · ' + (scopeCount ?? items.length) + ' 处'
          }}
        </button>
      </div>
    </form>
    <template v-if="!inline" #footer>
      <button class="register-button" type="button" :disabled="busy" @click="close">取消</button>
      <button
        class="register-button primary"
        type="submit"
        :form="formId"
        :disabled="busy || !!invalidScope || incompatibleScope"
      >
        {{ busy ? '正在提交…' : '确认提交' }}
      </button>
    </template>
  </component>
</template>

<style scoped>
.inline-decision-footer {
  display: flex;
  justify-content: flex-end;
}
.decision-inline .detail-section {
  border: 0;
  background: transparent;
  padding: 6px 0;
}
.decision-inline .decision-options label {
  position: relative;
  padding: 6px 11px;
  white-space: nowrap;
}
.decision-inline .decision-options input {
  position: absolute;
  clip-path: inset(50%);
  width: 1px;
  height: 1px;
  overflow: hidden;
}
.decision-inline .decision-options label:focus-within {
  outline: 2px solid var(--focus);
  outline-offset: 2px;
}
.decision-inline .decision-options label:not(:has(:checked)) {
  border-color: var(--rule);
}
.inline-submit {
  padding: 7px 14px;
  border: 1px solid var(--accent);
  border-radius: 6px;
  background: var(--accent);
  color: var(--paper);
  font: inherit;
  font-weight: var(--font-weight-semibold);
  cursor: pointer;
}
.inline-submit:disabled {
  opacity: 0.55;
  cursor: not-allowed;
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
.decision-picker:not(:first-child) {
  margin-top: 8px;
}
.mapping-decision input:is([type='radio'], [type='checkbox']) {
  accent-color: var(--accent);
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
  min-height: 34px;
  padding-inline: 10px;
  border: 1px solid var(--control-border);
  border-radius: 5px;
  background: var(--paper);
  color: var(--quiet);
}
.term-search-field:focus-within {
  outline: 2px solid var(--focus);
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
  min-height: 34px;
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
