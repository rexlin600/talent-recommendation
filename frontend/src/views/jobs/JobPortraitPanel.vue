<script setup lang="ts">
import { computed, ref, useId, watch } from 'vue'
import { jobApi, jobError, type JobPortrait } from '../../api/jobs'
import RecordStatus from '../../components/management/RecordStatus.vue'
import { dateLabel } from '../../domain/recruitment'

const props = defineProps<{ jobId: string; archiveConfirmed: boolean; editToken: number }>()
const id = useId()
const portrait = ref<JobPortrait | null>(null)
const loading = ref(false)
const submitting = ref(false)
const readError = ref('')
const requestError = ref('')
const refresh = ref(0)

const statusLabels = { 1: '待生成', 2: '生成中', 3: '已生成', 4: '生成失败', 5: '岗位已更新' } as const
type Condition = NonNullable<JobPortrait['conditions']>[number]
type Tier = Condition['tier']
type DisplayCondition = Condition & { years: string; proficiency: string }

const tiers: Record<Tier, string> = {
  hard: '硬性条件', required: '必要条件', requirement: '岗位要求', preferred: '优先条件', bonus: '加分项',
}
const proficiencyLevels = ['', '了解', '掌握', '熟练', '精通', '专家']

function yearThreshold(condition: Condition) {
  if (condition.kind === 'work_years' || condition.unit !== 'year') return ''
  const lower = condition.minValue == null ? null : Number(condition.minValue)
  const upper = condition.maxValue == null ? null : Number(condition.maxValue)
  if (lower != null && upper != null) return lower === upper ? `${lower} 年` : `${lower}–${upper} 年`
  if (lower != null) return `至少 ${lower} 年`
  if (upper != null) return `至多 ${upper} 年`
  return ''
}

const activeTier = ref<Tier | 'all'>('all')
const conditions = computed(() => portrait.value?.conditions ?? [])
const filters = computed(() => [
  { key: 'all' as const, label: '全部', count: conditions.value.length },
  ...(Object.keys(tiers) as Tier[]).map(key => ({
    key, label: tiers[key], count: conditions.value.filter(condition => condition.tier === key).length,
  })),
])
const groups = computed(() => {
  const conditionsByKind = new Map<Condition['kind'], DisplayCondition[]>()
  for (const condition of conditions.value) {
    if (activeTier.value !== 'all' && condition.tier !== activeTier.value) continue
    const items = conditionsByKind.get(condition.kind) ?? []
    items.push({
      ...condition,
      years: yearThreshold(condition),
      proficiency: proficiencyLevels[condition.minProficiencyCode ?? 0] ?? '',
    })
    conditionsByKind.set(condition.kind, items)
  }
  return (portrait.value?.dimensions ?? []).map(dimension => {
    const entries = dimension.types.map(type => ({
      ...type, conditions: conditionsByKind.get(type.kind) ?? [],
    }))
    return {
      ...dimension,
      entries: entries.filter(entry => entry.conditions.length),
      empty: entries.filter(entry => !entry.conditions.length),
    }
  }).filter(group => activeTier.value === 'all' || group.entries.length)
})
const experienceGroups = computed(() => Array.from(new Set(
  conditions.value.flatMap(condition => condition.experienceGroup ? [condition.experienceGroup] : []),
)))
const ready = computed(() => portrait.value?.state === 3)
const emptyTypeLabel = computed(() => portrait.value?.coverageComplete ? '不限' : '待重新提取')
const canRequest = computed(() => props.archiveConfirmed && !loading.value && !readError.value
  && !portrait.value?.refreshing
  && (!portrait.value || portrait.value.state === 4 || portrait.value.state === 5 || portrait.value.refreshAvailable))
const requestLabel = computed(() => {
  if (submitting.value) return '正在提交…'
  if (portrait.value?.state === 4) return '重试生成'
  return ready.value ? '重新提取' : '生成岗位画像'
})

watch(() => [props.jobId, props.archiveConfirmed, props.editToken, refresh.value] as const, ([jobId, confirmed, editToken], previous, onCleanup) => {
  const controller = new AbortController()
  let timer: ReturnType<typeof setTimeout> | undefined
  onCleanup(() => { controller.abort(); clearTimeout(timer) })
  readError.value = ''
  requestError.value = ''
  if (!previous || previous[0] !== jobId || previous[1] !== confirmed || previous[2] !== editToken) {
    portrait.value = null
    activeTier.value = 'all'
  }
  loading.value = confirmed && !portrait.value
  if (!confirmed) return

  async function load() {
    try {
      const current = await jobApi.portrait(jobId, controller.signal)
      if (controller.signal.aborted) return
      portrait.value = current
      if (current?.refreshing || current?.state === 1 || current?.state === 2) timer = setTimeout(() => void load(), 2500)
    } catch (cause) {
      if (!controller.signal.aborted) readError.value = jobError(cause, '无法读取岗位画像。')
    } finally {
      if (!controller.signal.aborted) loading.value = false
    }
  }
  void load()
}, { immediate: true })

async function requestPortrait() {
  const { jobId, editToken } = props
  submitting.value = true
  requestError.value = ''
  try {
    await jobApi.requestPortrait(jobId)
    if (jobId === props.jobId && editToken === props.editToken) refresh.value++
  } catch (cause) {
    if (jobId === props.jobId && editToken === props.editToken) requestError.value = jobError(cause, '无法提交岗位画像。')
  } finally {
    submitting.value = false
  }
}
</script>

<template>
  <section class="job-portrait" :aria-labelledby="id + '-title'" :aria-busy="loading">
    <header class="portrait-header">
      <div class="portrait-heading">
        <h3 :id="id + '-title'">岗位画像</h3>
        <RecordStatus v-if="portrait && !ready" :status="statusLabels[portrait.state]" />
      </div>
      <div class="portrait-actions">
        <span v-if="ready && portrait?.finishedAt" class="portrait-built">
          生成于 <time :datetime="portrait.finishedAt">{{ dateLabel(portrait.finishedAt) }}</time>
        </span>
        <span v-if="portrait?.refreshing" class="portrait-progress" role="status">正在补全条件…</span>
        <button v-if="readError" class="register-button" type="button" @click="refresh++">重新读取</button>
        <button v-else-if="canRequest" class="register-button" type="button" :disabled="submitting" @click="requestPortrait">
          {{ requestLabel }}
        </button>
      </div>
    </header>

    <template v-if="ready">
      <p v-if="readError || requestError" class="portrait-message portrait-error" role="alert">{{ readError || requestError }}</p>
      <div class="portrait-filters" role="group" aria-label="按条件级别筛选">
        <button v-for="filter in filters" :key="filter.key" type="button" :data-tier="filter.key"
          :aria-pressed="activeTier === filter.key" @click="activeTier = filter.key">
          <span>{{ filter.label }}</span><span class="filter-count">{{ filter.count }}</span>
        </button>
      </div>
      <p v-if="!portrait?.coverageComplete" class="portrait-coverage-note">
        当前画像待补全，尚未重新提取的类型会标记为「待重新提取」。
      </p>
      <div v-if="groups.length" class="portrait-groups">
        <section v-for="group in groups" :key="group.key" class="portrait-dimension" :data-dimension="group.key"
          :aria-labelledby="id + '-' + group.key">
          <h4 :id="id + '-' + group.key">{{ group.label }}</h4>
          <dl class="portrait-dimension-fields">
            <div v-for="entry in group.entries" :key="entry.kind" class="portrait-requirement" :data-kind="entry.kind">
              <dt>{{ entry.label }}</dt>
              <dd>
                <ul class="portrait-condition-list">
                  <li v-for="condition in entry.conditions" :key="condition.id" class="portrait-condition">
                    <span class="tier-mark" :data-tier="condition.tier">{{ tiers[condition.tier] }}</span>
                    <span class="condition-value">
                      {{ condition.label }}
                      <span v-if="condition.years" class="condition-detail">{{ condition.years }}</span>
                      <span v-if="condition.proficiency" class="condition-detail">
                        最低熟练度 {{ condition.proficiency }}
                      </span>
                      <span v-if="condition.experienceGroup" class="condition-detail">
                        同段经历 {{ experienceGroups.indexOf(condition.experienceGroup) + 1 }}
                      </span>
                    </span>
                  </li>
                </ul>
              </dd>
            </div>
            <div v-if="activeTier === 'all' && group.empty.length" class="portrait-unrestricted">
              <dt>{{ emptyTypeLabel }}</dt>
              <dd>
                <ul :aria-label="emptyTypeLabel + '的类型'">
                  <li v-for="type in group.empty" :key="type.kind" :data-kind="type.kind">{{ type.label }}</li>
                </ul>
              </dd>
            </div>
          </dl>
        </section>
      </div>
      <p v-else class="portrait-message" role="status">暂无{{ activeTier === 'all' ? '岗位条件' : tiers[activeTier] }}。</p>
    </template>
    <p v-else-if="loading" class="portrait-message" role="status">正在读取岗位画像…</p>
    <p v-else-if="readError || requestError || portrait?.failureReason" class="portrait-message portrait-error" role="alert">
      {{ readError || requestError || portrait?.failureReason }}
    </p>
    <p v-else-if="!archiveConfirmed" class="portrait-message">确认岗位后，系统会生成岗位画像。</p>
    <p v-else-if="!portrait || portrait.state === 5" class="portrait-message">当前岗位暂无画像。</p>
  </section>
</template>

<style scoped>
.job-portrait {
  --portrait-gutter: clamp(16px, 3.4%, 42px);
  container: job-portrait / inline-size;
  min-inline-size: 0;
  background: var(--paper);
  border: 1px solid var(--rule);
  border-radius: 12px;
}
.portrait-header, .portrait-heading, .portrait-actions {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
}
.portrait-header {
  justify-content: space-between;
  gap: 8px 16px;
  padding: 20px var(--portrait-gutter) 16px;
}
.portrait-heading { gap: 8px 12px; }
.portrait-heading h3 {
  margin: 0;
  color: var(--ink);
  font-size: var(--font-size-title);
  font-weight: var(--font-weight-bold);
  line-height: var(--line-height-title);
}
.portrait-actions { gap: 8px 12px; }
.portrait-built, .portrait-progress {
  color: var(--quiet);
  font-size: var(--font-size-meta);
  font-variant-numeric: tabular-nums;
}
.portrait-built time { margin-inline-start: 4px; }
.portrait-progress { color: var(--accent); }
.portrait-filters {
  display: flex;
  flex-wrap: wrap;
  gap: 4px 10px;
  padding: 0 var(--portrait-gutter) 14px;
}
.portrait-filters button {
  display: inline-flex;
  align-items: center;
  gap: 5px;
  min-height: 32px;
  padding: 0 7px;
  border: 0;
  border-block-end: 2px solid transparent;
  background: var(--paper);
  color: var(--quiet);
  font-size: var(--font-size-body);
  font-weight: var(--font-weight-semibold);
  white-space: nowrap;
  cursor: pointer;
}
.portrait-filters button:hover { color: var(--ink); }
.portrait-filters button[aria-pressed='true'] {
  color: var(--ink);
  border-block-end-color: var(--tier-color, var(--accent));
}
.filter-count {
  min-inline-size: 2ch;
  color: var(--quiet);
  text-align: center;
  font-size: var(--font-size-caption);
  font-variant-numeric: tabular-nums;
}
.portrait-coverage-note {
  margin: 0 var(--portrait-gutter) 11px;
  color: var(--candidate-orange);
  font-size: var(--font-size-meta);
  line-height: var(--line-height-body);
}
.portrait-groups { padding: 0 var(--portrait-gutter) 10px; }
.portrait-dimension {
  display: grid;
  align-items: start;
  gap: 8px;
  min-inline-size: 0;
  padding: 14px 0;
  border-block-start: 1px solid var(--rule);
}
.portrait-dimension h4 {
  margin: 0;
  padding-inline-start: 10px;
  border-inline-start: 3px solid var(--accent);
  color: var(--ink);
  font-size: var(--font-size-section);
  font-weight: var(--font-weight-bold);
  line-height: var(--line-height-title);
  text-wrap: balance;
}
.portrait-dimension-fields, .portrait-dimension-fields dd {
  min-inline-size: 0;
  margin: 0;
}
.portrait-requirement, .portrait-unrestricted {
  display: grid;
  grid-template-columns: minmax(4em, 24%) minmax(0, 1fr);
  align-items: start;
  gap: 4px 12px;
  min-inline-size: 0;
  padding: 5px 0;
  font-size: var(--font-size-body);
  line-height: var(--line-height-body);
}
.portrait-requirement + .portrait-requirement { border-block-start: 1px solid var(--soft-rule); }
.portrait-requirement:first-child, .portrait-unrestricted:first-child { padding-block-start: 0; }
.portrait-requirement dt { font-weight: var(--font-weight-semibold); }
.portrait-condition-list, .portrait-unrestricted ul {
  margin: 0;
  padding: 0;
  list-style: none;
}
.portrait-condition {
  display: flex;
  align-items: baseline;
  gap: 4px 8px;
  color: var(--ink);
}
.portrait-condition + .portrait-condition { margin-block-start: 4px; }
.condition-value {
  min-inline-size: 0;
  overflow-wrap: anywhere;
}
[data-tier='hard'] { --tier-color: var(--candidate-red); }
[data-tier='required'] { --tier-color: var(--candidate-blue); }
[data-tier='preferred'] { --tier-color: var(--candidate-green); }
[data-tier='bonus'] { --tier-color: var(--candidate-purple); }
.tier-mark {
  flex: none;
  padding: 0 4px;
  border: 1px solid color-mix(in srgb, var(--tier-color, var(--quiet)) 25%, transparent);
  border-radius: 3px;
  color: var(--tier-color, var(--quiet));
  font-size: var(--font-size-caption);
  white-space: nowrap;
}
.tier-mark[data-tier='hard'] + .condition-value { font-weight: var(--font-weight-semibold); }
.condition-detail {
  display: inline-block;
  margin-inline-start: 5px;
  color: var(--quiet);
  font-size: var(--font-size-caption);
  font-weight: var(--font-weight-regular);
  white-space: nowrap;
}
.portrait-unrestricted {
  color: var(--quiet);
  font-size: var(--font-size-meta);
}
.portrait-unrestricted:not(:first-child) { margin-block-start: 3px; }
.portrait-unrestricted dt { font-weight: var(--font-weight-semibold); }
.portrait-unrestricted ul {
  display: flex;
  flex-wrap: wrap;
  gap: 4px 6px;
}
.portrait-unrestricted li {
  padding: 1px 6px;
  border-radius: 3px;
  background: var(--desk);
}
.portrait-message {
  margin: 0 var(--portrait-gutter);
  padding: 18px 0 24px;
  border-block-start: 1px solid var(--soft-rule);
  color: var(--quiet);
  font-size: var(--font-size-body);
  line-height: var(--line-height-body);
  overflow-wrap: anywhere;
}
.portrait-error { color: var(--candidate-orange); }

@container job-portrait (min-width: 37rem) {
  .portrait-dimension {
    grid-template-columns: minmax(9rem, 19%) minmax(0, 1fr);
    column-gap: 20px;
  }
  .portrait-requirement, .portrait-unrestricted { grid-template-columns: minmax(7em, 20%) minmax(0, 1fr); }
}
@container job-portrait (width < 22rem) {
  .portrait-filters { column-gap: 4px; }
  .portrait-filters button { padding-inline: 5px; }
  .portrait-requirement, .portrait-unrestricted { column-gap: 8px; }
}
@container job-portrait (width < 17rem) {
  .portrait-requirement, .portrait-unrestricted { grid-template-columns: minmax(0, 1fr); }
  .portrait-condition { flex-wrap: wrap; }
}
</style>
