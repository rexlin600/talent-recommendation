<script setup lang="ts">
import { computed, nextTick, onBeforeUnmount, ref, watch } from 'vue'
import { EditPen, Search, Suitcase, Warning } from '@element-plus/icons-vue'
import { ApiError } from '../../api/client'
import {
  talentApi,
  talentErrorMessage,
  type FitTarget,
  type JobComparison,
  type JobOption,
} from '../../api/talents'
import { hardChecks } from '../recommendations/reviewPresentation'
import RecommendationOccupation from '../recommendations/RecommendationOccupation.vue'
import JobOccupationalTarget from '../jobs/JobOccupationalTarget.vue'
import JobMatchResults from '../../components/management/JobMatchResults.vue'

const props = defineProps<{ talentId: string; profileVersion: number; initialJobId?: string }>()
const emit = defineEmits<{ refresh: [] }>()
const mode = ref<'manual' | 'catalog'>('catalog')
const title = ref('')
const required = ref('')
const preferred = ref('')
const bonus = ref('')
const search = ref('')
const options = ref<JobOption[]>([])
const selected = ref('')
const selectedJob = computed(() => options.value.find(job => job.id === selected.value))
const result = ref<JobComparison>()
const loading = ref(false)
const searching = ref(false)
const optionsError = ref('')
const error = ref('')
const conflict = ref(false)
const optionsRevision = ref(0)
const firstField = ref<HTMLInputElement>()
const resultHeading = ref<HTMLElement>()
let request: AbortController | undefined
function conditions(value: string) {
  return [
    ...new Set(
      value
        .split(/\r?\n/)
        .map(line => line.trim())
        .filter(Boolean),
    ),
  ]
}
const requiredLines = computed(() => conditions(required.value))
const preferredLines = computed(() => conditions(preferred.value))
const bonusLines = computed(() => conditions(bonus.value))
const conditionLists = computed(() => [requiredLines.value, preferredLines.value, bonusLines.value])
const invalid = computed(() =>
  conditionLists.value.some(lines => lines.length > 30 || lines.some(line => line.length > 192)),
)
const ready = computed(() =>
  mode.value === 'catalog'
    ? !!selectedJob.value
    : !!title.value.trim() && !invalid.value && conditionLists.value.some(lines => lines.length),
)
const conclusion = computed(() => {
  const all = result.value?.results ?? []
  const { hard, allowedUnknown, qualified } = hardChecks(all)
  if (!all.length) return '此岗位尚未登记可对照的条件'
  if (!hard.length) return '该岗位未设置硬性条件'
  if (hard.some(row => row.state === 'gap')) return '存在不满足的硬性条件，未通过推荐门槛'
  if (!qualified) return '部分硬性条件缺少证据，未通过推荐门槛'
  if (allowedUnknown.length) return '通过硬性筛选，允许缺证的项目未计入命中'
  return '硬性条件均满足'
})
function resetResult() {
  request?.abort()
  result.value = undefined
  error.value = ''
  conflict.value = false
  loading.value = false
}
watch([mode, title, required, preferred, bonus, selected, search], resetResult, { flush: 'sync' })
watch(
  () => [props.talentId, props.profileVersion, props.initialJobId],
  () => {
    resetResult()
    mode.value = 'catalog'
    title.value = ''
    required.value = ''
    preferred.value = ''
    bonus.value = ''
    selected.value = ''
    search.value = ''
    if (props.initialJobId) {
      void requestComparison({
        kind: 'catalog',
        jobId: props.initialJobId,
        expectedProfileVersion: props.profileVersion,
      })
    }
  },
  { immediate: true },
)
watch(
  [mode, search, optionsRevision, () => props.talentId],
  ([inputMode, term], _, onCleanup) => {
    optionsError.value = ''
    options.value = []
    selected.value = ''
    searching.value = false
    if (inputMode !== 'catalog') return
    searching.value = true
    const controller = new AbortController()
    const timer = window.setTimeout(
      async () => {
        try {
          const jobs = await talentApi.jobOptions(props.talentId, term, controller.signal)
          if (!controller.signal.aborted) options.value = jobs
        } catch (cause) {
          if (!controller.signal.aborted)
            optionsError.value = talentErrorMessage(cause, '岗位读取失败，请重试。')
        } finally {
          if (!controller.signal.aborted) searching.value = false
        }
      },
      term ? 180 : 0,
    )
    onCleanup(() => {
      clearTimeout(timer)
      controller.abort()
    })
  },
  { immediate: true },
)
onBeforeUnmount(() => request?.abort())
async function editRequirements() {
  resetResult()
  await nextTick()
  firstField.value?.focus({ preventScroll: true })
}
async function compare() {
  if (!ready.value || loading.value) return
  const base = { expectedProfileVersion: props.profileVersion }
  const target: FitTarget =
    mode.value === 'catalog' && selectedJob.value
      ? {
          ...base,
          kind: 'catalog',
          jobId: selectedJob.value.id,
          expectedChangeToken: selectedJob.value.changeToken ?? undefined,
        }
      : {
          ...base,
          kind: 'manual',
          title: title.value.trim(),
          required: requiredLines.value,
          preferred: preferredLines.value,
          bonus: bonusLines.value,
        }
  await requestComparison(target)
}
async function requestComparison(target: FitTarget) {
  resetResult()
  const controller = new AbortController()
  request = controller
  loading.value = true
  try {
    const data = await talentApi.compareJob(props.talentId, target, controller.signal)
    if (controller.signal.aborted || data.profileVersion !== props.profileVersion) return
    result.value = data
    await nextTick()
    resultHeading.value?.focus({ preventScroll: true })
  } catch (cause) {
    if (controller.signal.aborted) return
    conflict.value = cause instanceof ApiError && cause.status === 409
    error.value = talentErrorMessage(cause, '岗位对照暂时不可用，请重试。')
  } finally {
    if (!controller.signal.aborted) loading.value = false
  }
}
</script>

<template>
  <div class="job-fit" data-job-fit :aria-busy="loading">
    <div class="fit-controls">
      <div v-if="!result" class="mode-switch" aria-label="岗位来源">
        <button type="button" :aria-pressed="mode === 'catalog'" @click="mode = 'catalog'">招聘中岗位</button>
        <button type="button" :aria-pressed="mode === 'manual'" @click="mode = 'manual'">手填岗位</button>
      </div>
      <button v-else class="text-button" type="button" @click="editRequirements">
        <EditPen aria-hidden="true" />修改岗位要求
      </button>
    </div>
    <p v-if="loading && initialJobId" role="status">正在对照岗位与人才的职业经历…</p>
    <form v-if="!result && !(loading && initialJobId)" class="fit-form" @submit.prevent="compare">
      <template v-if="mode === 'manual'">
        <label
          >岗位名称<input
            ref="firstField"
            v-model="title"
            maxlength="192"
            placeholder="例如 教学助理"
            required
        /></label>
        <div class="requirements">
          <label
            >硬性条件<textarea
              v-model="required"
              rows="3"
              placeholder="每行一项，例如&#10;本科及以上&#10;2年工作经验&#10;所在地：成都市"
            />
          </label>
          <label
            >优先条件<textarea
              v-model="preferred"
              rows="3"
              placeholder="每行一项，例如&#10;熟练使用 Excel&#10;普通话二级甲等"
            />
          </label>
          <label>加分项<textarea v-model="bonus" rows="3" placeholder="每行一项，可选" /></label>
        </div>
        <p>
          硬性条件仅限性别、学历、年龄、工作年限和城市。期望城市或所在地匹配即可，其他要求按优先条件对照。
        </p>
        <p v-if="invalid" class="inline-error" role="alert">每栏最多 30 项，每项最多 192 字。</p>
      </template>
      <template v-else>
        <label
          >查找招聘中岗位<input
            ref="firstField"
            v-model="search"
            maxlength="192"
            type="search"
            placeholder="按岗位名称或公司搜索"
        /></label>
        <p v-if="searching" role="status">正在查找岗位…</p>
        <p v-else-if="optionsError" class="inline-error" role="alert">
          {{ optionsError }}
          <button type="button" class="text-button" @click="optionsRevision++">重新加载岗位</button>
        </p>
        <label v-else-if="options.length"
          >选择岗位<select v-model="selected">
            <option value="">请选择</option>
            <option v-for="job in options" :key="job.id" :value="job.id">
              {{ job.title }}{{ job.company ? ' · ' + job.company : '' }}
            </option>
          </select></label
        >
        <p v-else class="catalog-empty">
          <Search aria-hidden="true" />{{
            search ? '没有符合搜索条件的招聘中岗位。' : '当前没有已确认的招聘中岗位。'
          }}
          <button type="button" class="text-button" @click="mode = 'manual'">手填岗位要求</button>
        </p>
      </template>
      <div v-if="mode === 'manual' || selectedJob" class="submit-row">
        <button type="submit" class="register-button primary" :disabled="!ready || loading || conflict">
          {{ loading ? '正在对照…' : '开始对照' }}
        </button>
      </div>
    </form>
    <p v-if="error" class="inline-error" role="alert">
      {{ error }}
      <button v-if="conflict" type="button" class="text-button" @click="emit('refresh')">
        刷新档案与岗位
      </button>
    </p>
    <section v-if="result" class="fit-result" data-fit-result aria-live="polite">
      <div class="result-title">
        <component
          :is="result.results.some(row => row.state === 'gap' && row.required) ? Warning : Suitcase"
          aria-hidden="true"
        />
        <h4 ref="resultHeading" tabindex="-1">{{ result.title }}</h4>
      </div>
      <template v-if="result.occupationalTarget">
        <JobOccupationalTarget :target="result.occupationalTarget" />
        <RecommendationOccupation
          v-if="result.occupationalMatches?.length"
          :talent-id="talentId"
          :matches="result.occupationalMatches"
        />
        <p v-else class="catalog-empty" role="status">当前履历未体现与岗位、行业或工作内容相关的经历。</p>
      </template>
      <strong class="conclusion">{{ conclusion }}</strong>
      <JobMatchResults :items="result.results" />
    </section>
  </div>
</template>

<style scoped>
.job-fit {
  color: var(--ink);
}
.fit-controls,
.submit-row,
.catalog-empty,
.result-title {
  display: flex;
  align-items: center;
  flex-wrap: wrap;
  gap: 6px 12px;
}
.fit-controls {
  justify-content: space-between;
}
.fit-form p {
  margin: 0;
  color: var(--quiet);
}
.job-fit button svg,
.catalog-empty svg {
  width: 15px;
  height: 15px;
  vertical-align: middle;
}
.fit-controls {
  margin-bottom: 10px;
}
.mode-switch {
  display: inline-flex;
  background: var(--desk);
  border: 1px solid var(--rule);
  border-radius: 6px;
  padding: 2px;
}
.mode-switch button {
  background: transparent;
  border: 0;
  border-radius: 4px;
  padding: 5px 10px;
  color: var(--quiet);
}
.mode-switch button[aria-pressed='true'] {
  background: var(--paper);
  color: var(--accent);
  box-shadow: 0 1px 3px #163d351f;
}
.fit-form,
.fit-form label {
  display: grid;
  gap: 6px;
}
.fit-form {
  gap: 10px;
}
.fit-form label {
  min-width: 0;
  font-size: var(--font-size-meta);
  font-weight: var(--font-weight-semibold);
}
.fit-form input,
.fit-form textarea,
.fit-form select {
  width: 100%;
  min-width: 0;
  padding: 7px 9px;
  color: var(--ink);
  border: 1px solid var(--control-border);
  border-radius: 5px;
  background: var(--paper);
  font: inherit;
  font-weight: var(--font-weight-regular);
}
.fit-form textarea {
  resize: vertical;
}
.requirements {
  display: grid;
  grid-template-columns: repeat(3, minmax(0, 1fr));
  gap: 10px;
}
.fit-result {
  border-top: 1px solid var(--rule);
  margin-top: 14px;
  padding-top: 12px;
}
.fit-result > .occupation-target,
.fit-result > .occupation-match {
  margin-block: 9px;
}
.result-title svg {
  width: 16px;
  color: var(--accent);
}
.result-title h4 {
  margin: 0;
  font-size: var(--font-size-subheading);
}
.conclusion {
  display: block;
  margin: 5px 0;
}
@container (max-width: 500px) {
  .requirements {
    grid-template-columns: 1fr;
  }
}
</style>
