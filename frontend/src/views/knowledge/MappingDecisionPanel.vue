<script setup lang="ts">
import { computed, nextTick, onBeforeUnmount, ref, useId, watch } from 'vue'
import {
  catalogLabels,
  mappingActionLabels,
  mappingApi,
  type CatalogName,
  type MappingDecision,
  type MappingOccurrence,
  type MappingReceipt,
  type NewTerm,
  type StandardTerm,
} from '../../api/mappings'
import RecordDrawer from '../../components/management/RecordDrawer.vue'
import { evidenceFieldLabel } from '../resumes/resumeProfileFields'
import MappingEvidence from './MappingEvidence.vue'

const props = defineProps<{ items: MappingOccurrence[]; selectedOnly?: boolean }>()
const emit = defineEmits<{ close: []; applied: [receipt: MappingReceipt] }>()

const actionEffects = {
  bind: '将所选出现项关联到已有标准词条。',
  create: '创建标准词条并关联所选出现项。',
  ignore: '将所选项标记为已忽略并记录理由。',
  defer: '将所选项标记为暂缓，供后续继续审核。',
} satisfies Record<MappingDecision['action'], string>
const skillKinds: Record<string, string> = {
  SKILL: '技能',
  TOOL: '工具',
  METHOD: '方法',
  EXPERIENCE: '经验',
  CONDITION: '条件',
}
const codeRules: Partial<Record<CatalogName, { pattern: string; length: number; hint: string }>> = {
  company: { pattern: '[0-9A-Z]{18}', length: 18, hint: '18 位统一社会信用代码' },
  position: { pattern: 'ZW[0-9]{6}', length: 8, hint: 'ZW 开头，后接 6 位数字' },
  industry: { pattern: 'HY[0-9]{6}', length: 8, hint: 'HY 开头，后接 6 位数字' },
  function: { pattern: '[0-9A-Z]{8}', length: 8, hint: '8 位大写字母或数字' },
  major: { pattern: '[0-9A-Z]{8}', length: 8, hint: '8 位大写字母或数字' },
}

const formId = useId()
const action = ref<MappingDecision['action']>('bind')
const defaultReason = '人工审核'
const reason = ref(defaultReason)
const label = ref('')
const code = ref('')
const qualifier = ref('')
const certificateType = ref<number | ''>('')
const publishAlias = ref(false)
const busy = ref(false)
const issue = ref('')
const issueElement = ref<HTMLElement>()

const searchDraft = ref('')
const searchQuery = ref('')
const searchPage = ref(1)
const pageSize = 6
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
const invalidScope = computed(() => {
  if (!props.items.length || props.items.length > 200) return '请选择 1 至 200 处出现项。'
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
const codeRule = computed(() => (catalog.value ? codeRules[catalog.value] : undefined))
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
          certificateType: typeof certificateType.value === 'number' ? certificateType.value : undefined,
        }
      : undefined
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
    publishAlias: isBinding.value && publishAlias.value,
    reason: isBinding.value ? defaultReason : reason.value.trim() || defaultReason,
  }
  const payload = JSON.stringify(body)
  if (previousSubmission?.payload !== payload) previousSubmission = { payload, key: requestKey() }
  busy.value = true
  issue.value = ''
  try {
    const receipt = await mappingApi.decide({ ...body, requestKey: previousSubmission.key })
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
if (consistentSuggestion) action.value = suggestion.action
resetAction(consistentSuggestion ? suggestion.target : undefined)

watch([action, catalog], () => resetAction())
watch([picker, searchQuery, searchPage], () => void loadTerms(), { immediate: true })
onBeforeUnmount(() => searchRequest?.abort())
</script>

<template>
  <RecordDrawer open title="处理词条映射" @close="close">
    <form :id="formId" class="drawer-stack mapping-decision" :aria-busy="busy" @submit.prevent="submit">
      <section class="detail-section scope-detail" :aria-labelledby="formId + '-scope'">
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

      <fieldset v-if="!invalidScope" class="form-fieldset" :disabled="busy">
        <section class="detail-section" :aria-labelledby="formId + '-method'">
          <h3 :id="formId + '-method'">处理方式</h3>
          <div class="decision-options" role="radiogroup" aria-label="审核选项">
            <label v-for="value in availableActions" :key="value">
              <input v-model="action" type="radio" :name="formId + '-action'" :value="value" />
              {{ mappingActionLabels[value] }}
            </label>
          </div>
          <p class="decision-effect" aria-live="polite">{{ actionEffect }}</p>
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
                <label v-if="catalog !== 'certificate'" class="form-field">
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
                      {{ catalog === 'skill' ? skillKinds[value] || value : value }}
                    </option>
                  </select>
                  <input
                    v-else
                    v-model.trim="qualifier"
                    :maxlength="catalog === 'certificate' ? 192 : 32"
                    :required="catalog === 'certificate'"
                  />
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
                <input
                  v-model="searchDraft"
                  type="search"
                  aria-label="搜索标准词条"
                  placeholder="名称、编码或别名"
                  maxlength="256"
                  @keydown.enter.prevent="findTerms"
                />
                <button class="register-button" type="button" @click="findTerms">搜索词条</button>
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
                      @change="chosen = term"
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
          v-if="!isBinding || !incompatibleScope"
          class="detail-section"
          :aria-labelledby="formId + '-settings'"
        >
          <h3 :id="formId + '-settings'">提交设置</h3>
          <label v-if="!isBinding" class="form-field">
            <span>处理理由（可选）</span>
            <textarea v-model="reason" rows="2" maxlength="1000" :placeholder="defaultReason" />
          </label>
          <label v-else class="check-label">
            <input v-model="publishAlias" type="checkbox" />
            将原词登记为别名，供后续简历解析和两侧画像归一使用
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
        :disabled="busy || !!invalidScope || incompatibleScope"
      >
        {{ busy ? '正在提交…' : '确认提交' }}
      </button>
    </template>
  </RecordDrawer>
</template>

<style scoped>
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
.term-search input {
  flex: 1;
  min-width: 0;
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
