<script setup lang="ts">
import RecordLink from '../../components/management/RecordLink.vue'
import { computed } from 'vue'
import type { components } from '../../api/schema'
import {
  basicValue,
  fixedFieldsForTier,
  fixedLabels,
  occupationDimensions,
  policyLabels,
  policyOrder,
  relatedTarget,
  sourceTier,
} from '../../domain/jobRequirementTiers'

const props = defineProps<{
  criteria: components['schemas']['RecommendationCriteria']
  jobId: string
  scorePolicy?: components['schemas']['ScorePolicy'] | null
}>()
function points(id?: string | null) {
  const entry = props.scorePolicy?.items.find(item => item.requirementId === id)
  return entry ? ' · ' + entry.points + ' 分' : ''
}
const directions = computed(() => {
  const { occupationalTarget, hard, preferred } = props.criteria
  const remaining = relatedTarget(occupationalTarget, [...hard, ...preferred])
  return occupationDimensions.flatMap(([key]) => remaining?.[key]?.map(item => item.label) ?? [])
})
const blocks = computed(() =>
  policyOrder.map(tier => {
    const criteria = props.criteria
    const fields = fixedFieldsForTier(criteria.basicRequirements ?? [], tier)
    const fixed = fields.flatMap(field => field.entries)
    const rules = criteria.rules?.length
      ? criteria.rules.filter(rule => sourceTier(rule.tier) === tier)
      : criteria[tier].map(text => ({ text, requirementId: null, projectRequirement: false, policy: null }))
    const extra = rules.filter(
      rule =>
        !fixed.some(entry =>
          rule.requirementId ? entry.requirementId === rule.requirementId : entry.label === rule.text,
        ),
    )
    return { tier, fields, rules: extra, targets: tier === 'preferred' ? directions.value : [] }
  }),
)
</script>

<template>
  <section class="job-criteria" aria-label="岗位匹配条件">
    <div v-if="scorePolicy" class="criteria-line scoring">
      <strong>综合评分</strong>
      <div class="criteria-values">
        <span>岗位匹配度 {{ scorePolicy.matchPoints }} 分</span>
        <span>优先条件 {{ scorePolicy.preferredPoints }} 分</span>
        <span>加分项 {{ scorePolicy.bonusPoints }} 分</span>
        <RecordLink :to="{ name: 'jobs', query: { id: jobId, tab: 'portrait' } }">查看评分规则</RecordLink>
      </div>
    </div>
    <div v-for="block in blocks" :key="block.tier" class="criteria-line" :data-tier="block.tier">
      <strong>{{ policyLabels[block.tier] }}</strong>
      <div class="criteria-values">
        <dl v-for="field in block.fields" :key="field.kind" :data-kind="field.kind" class="rule">
          <dt>{{ field.label }}</dt>
          <dd v-if="!field.entries.length && !field.sharedWith.length" class="unlimited">不限</dd>
          <dd v-else>
            <template v-for="(entry, index) in field.entries" :key="entry.requirementId ?? index">
              {{ index ? '、' : '' }}
              <RecordLink
                v-if="entry.requirementId && /^\d+$/.test(entry.requirementId)"
                :to="{
                  name: 'jobs',
                  query: { id: jobId, tab: 'portrait', requirement: entry.requirementId },
                }"
                >{{ basicValue(entry) }}{{ points(entry.requirementId) }}</RecordLink
              >
              <template v-else>{{ basicValue(entry) }}</template>
              <small v-if="entry.use === 'review'">（不参与自动筛选）</small>
            </template>
            <template v-for="(kind, index) in field.sharedWith" :key="kind">
              {{ index || field.entries.length ? '、' : '' }}见{{ fixedLabels[kind] }}组合条件
            </template>
          </dd>
        </dl>
        <span v-for="(rule, index) in block.rules" :key="rule.requirementId || index" class="rule">
          <RecordLink
            v-if="rule.requirementId && /^\d+$/.test(rule.requirementId)"
            :to="{ name: 'jobs', query: { id: jobId, tab: 'portrait', requirement: rule.requirementId } }"
            >{{ rule.text }}{{ points(rule.requirementId) }}</RecordLink
          >
          <template v-else>{{ rule.text }}</template>
          <small v-if="rule.projectRequirement">（项目公共要求）</small>
        </span>
        <span v-if="block.targets.length" class="rule" role="group" aria-label="相似职业经历"
          >相关经历 {{ block.targets.join('、') }}</span
        >
        <span v-if="!block.fields.length && !block.rules.length && !block.targets.length" class="unlimited">{{
          block.tier === 'hard' ? '不限' : '未设置'
        }}</span>
      </div>
    </div>
  </section>
</template>

<style scoped>
.job-criteria {
  display: grid;
  gap: 6px;
  margin-block-start: 12px;
}
.criteria-line {
  display: grid;
  grid-template-columns: 5em minmax(0, 1fr);
  gap: 8px;
  align-items: baseline;
}
.criteria-line > strong {
  color: var(--candidate-teal);
  font-size: var(--font-size-meta);
  font-weight: var(--font-weight-semibold);
}
[data-tier='preferred'] > strong {
  color: var(--candidate-blue);
}
[data-tier='bonus'] > strong {
  color: var(--candidate-purple);
}
.scoring .criteria-values {
  display: flex;
  flex-wrap: wrap;
  gap: 4px 16px;
}
.scoring span {
  white-space: nowrap;
}
.criteria-values {
  min-width: 0;
}
dt,
.unlimited,
small {
  color: var(--quiet);
  font-size: var(--font-size-meta);
}
dt {
  margin-inline-end: 5px;
}
dt,
dd {
  display: inline;
}
dl,
dd {
  margin: 0;
}
dl.rule {
  display: inline-block;
  max-inline-size: 100%;
}
.rule + .rule::before {
  content: ' / ';
  white-space: pre;
  color: var(--control-border);
  margin: 0 3px;
}
.rule a {
  color: inherit;
  text-decoration: none;
}
.rule a:hover,
.rule a:focus-visible {
  color: var(--accent);
  text-decoration: underline;
  text-underline-offset: 3px;
}
@container talent-panel (max-width: 40rem) {
  .criteria-line {
    grid-template-columns: 4.2em minmax(0, 1fr);
    gap: 6px;
  }
  .job-criteria {
    margin-block-start: 8px;
    gap: 5px;
  }
  .criteria-values {
    display: flex;
    flex-wrap: wrap;
    gap: 3px 10px;
    font-size: var(--font-size-meta);
  }
  .rule + .rule::before {
    content: none;
  }
}
</style>
