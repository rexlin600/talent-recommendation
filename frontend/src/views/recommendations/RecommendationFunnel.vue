<script setup lang="ts">
import { computed, reactive } from 'vue'
import { CircleCheck, DocumentChecked, Filter, Search, User } from '@element-plus/icons-vue'
import { fixedFieldsForTier } from '../../domain/jobRequirementTiers'
import { failedRequirements, prefilterReasons, recallReasons, qualificationReasons } from './funnelReasons'
import type { MatchWindow } from './useRecommendationDesk'

const props = defineProps<{
  stats: NonNullable<MatchWindow['funnel']>
  windowCount: number
  criteria: MatchWindow['criteria']
}>()
const number = new Intl.NumberFormat('zh-CN')
const percent = new Intl.NumberFormat('zh-CN', { style: 'percent', maximumSignificantDigits: 3 })
const byItem = reactive({ hard: false, recall: false, qualified: false })
const details = computed(() => ({
  hard: prefilterReasons(props.stats),
  recall: recallReasons(props.stats),
  qualified: qualificationReasons(props.stats),
}))
const hardReasons = computed(() => {
  const fields = fixedFieldsForTier(props.criteria?.basicRequirements ?? [], 'hard')
  const order = fields.flatMap(field => field.entries.map(entry => entry.label))
  return failedRequirements(props.stats, [...order, ...(props.criteria?.hard ?? [])])
})

const stages = computed(() => {
  const { baseCount, hardPassCount, candidateCount, qualifiedCount } = props.stats
  const rows = [
    { key: 'base', label: '初始人才池', people: baseCount, icon: User, loss: '' },
    { key: 'hard', label: '硬条件预筛后', people: hardPassCount, icon: Filter, loss: '未通过预筛' },
    { key: 'recall', label: '召回去重后', people: candidateCount, icon: Search, loss: '未召回' },
    {
      key: 'qualified',
      label: '通过资格核验',
      people: qualifiedCount,
      icon: DocumentChecked,
      loss: '未通过核验',
    },
    { key: 'final', label: '最终推荐', people: props.windowCount, icon: CircleCheck, loss: '超出展示上限' },
  ] as const
  // Log scaling separates small cohorts after a large drop. Equal counts keep equal widths.
  const halfWidth = (n: number) => 18 + (27 * Math.log1p(n)) / Math.log1p(baseCount || 1)
  return rows.map((row, i) => {
    const top = halfWidth(row.people)
    const bottom = halfWidth(rows[i + 1]?.people ?? row.people)
    const key = row.key
    const breakdown = key === 'base' || key === 'final' ? undefined : details.value[key]
    const individual = key !== 'base' && key !== 'final' && byItem[key] && breakdown?.individual
    return {
      ...row,
      switchable: !!breakdown?.individual,
      reasons: individual || breakdown?.grouped,
      note: individual ? breakdown?.individualNote : breakdown?.note,
      // Only adjacent unique-person counts are comparable. Channel hits overlap.
      removed: i ? rows[i - 1]!.people - row.people : 0,
      points: `${45 - top},0 ${45 + top},0 ${45 + bottom},50 ${45 - bottom},50`,
      edge: 45 + (top + bottom) / 2,
    }
  })
})
</script>

<template>
  <section class="funnel" aria-label="本次推荐漏斗">
    <div class="chart">
      <dl aria-label="各阶段人数">
        <div v-for="stage in stages" :key="stage.key" class="stage" :class="stage.key">
          <dt>
            <svg class="shape" viewBox="0 0 100 50" preserveAspectRatio="none" aria-hidden="true">
              <polygon :points="stage.points" vector-effect="non-scaling-stroke" />
              <line :x1="stage.edge + 2" x2="100" y1="25" y2="25" vector-effect="non-scaling-stroke" />
            </svg>
            {{ stage.label }}
          </dt>
          <dd class="people">{{ number.format(stage.people) }} <span>人</span></dd>
          <dd class="change">
            <div class="heading">
              <div class="summary">
                <component :is="stage.icon" class="symbol" aria-hidden="true" />
                <span v-if="stage.key === 'base'">不含本岗已匹配人才</span>
                <template v-else-if="stage.key === 'final' && !stage.removed">
                  <span v-if="stats.baseCount"
                    >占初始人才池 <strong>{{ percent.format(windowCount / stats.baseCount) }}</strong></span
                  >
                  <span v-else>暂无候选人</span>
                </template>
                <span v-else
                  >{{ stage.loss }}
                  <span class="amount"
                    ><strong :class="{ loss: stage.removed }">{{ number.format(stage.removed) }}</strong>
                    人</span
                  ></span
                >
              </div>
              <div
                v-if="stage.key !== 'base' && stage.key !== 'final' && stage.removed && stage.switchable"
                class="modes"
                role="group"
                :aria-label="stage.label + '统计方式'"
              >
                <button type="button" :aria-pressed="!byItem[stage.key]" @click="byItem[stage.key] = false">
                  {{ stage.key === 'hard' ? '按首项去重' : '按组合去重' }}
                </button>
                <button type="button" :aria-pressed="byItem[stage.key]" @click="byItem[stage.key] = true">
                  逐项统计
                </button>
              </div>
            </div>
            <template v-if="stage.removed && stage.key !== 'final'">
              <div :class="{ checks: stage.key === 'qualified' }">
                <template v-if="stage.key === 'qualified'">
                  <div
                    v-if="stats.hardRejected != null"
                    class="subtotal"
                    :class="{ zero: !stats.hardRejected }"
                  >
                    硬条件未通过
                    <span
                      ><b>{{ number.format(stats.hardRejected) }}</b> 人</span
                    >
                  </div>
                  <div v-if="hardReasons.length" class="failures">
                    <div v-for="reason in hardReasons" :key="reason.label">
                      {{ reason.label }}
                      <span class="amount"
                        ><b>{{ number.format(reason.people) }}</b> 人</span
                      >
                      <div v-if="reason.city" class="note">所在地或期望城市任一项符合即可通过。</div>
                      <ul v-if="reason.details.length">
                        <li v-for="item in reason.details" :key="item.label">
                          {{ item.label }}
                          <span class="amount"
                            ><b>{{ number.format(item.people) }}</b> 人</span
                          >
                        </li>
                      </ul>
                    </div>
                  </div>
                  <div
                    v-if="stats.occupationRejected != null"
                    class="subtotal"
                    :class="{ zero: !stats.occupationRejected }"
                  >
                    相关经历证据不足
                    <span
                      ><b>{{ number.format(stats.occupationRejected) }}</b> 人</span
                    >
                  </div>
                </template>
                <div v-if="stage.reasons?.length" class="reasons" aria-live="polite">
                  <span v-for="reason in stage.reasons" :key="reason.label" :class="{ zero: !reason.people }">
                    {{ reason.label }} <b>{{ number.format(reason.people) }}</b> 人
                  </span>
                </div>
              </div>
              <div v-if="stage.note" class="note">{{ stage.note }}</div>
            </template>
          </dd>
        </div>
      </dl>
    </div>
  </section>
</template>

<style scoped>
.funnel {
  margin: 0 20px 14px;
  border: 1px solid var(--soft-rule);
  border-radius: 10px;
  background: var(--paper);
  font-variant-numeric: tabular-nums;
  font-size: var(--font-size-body);
}
.chart {
  max-width: 66rem;
  margin: 12px auto;
  padding-inline: 22px;
}
dl,
dd {
  margin: 0;
}
.base {
  --tone: #3c6274;
  --layer: #e2eef3;
}
.hard {
  --tone: var(--candidate-blue);
  --layer: #c5e4f9;
}
.recall {
  --tone: var(--candidate-purple);
  --layer: #ddd9fa;
}
.qualified {
  --tone: var(--candidate-teal);
  --layer: #a5e3d4;
}
.final {
  --tone: var(--accent);
  --layer: var(--accent);
  color: var(--paper);
}

.stage {
  --link: color-mix(in srgb, var(--tone) 46%, var(--paper));
  --wash: color-mix(in srgb, var(--tone) 5%, var(--paper));
  --chart-size: 46%;
  display: grid;
  position: relative;
  isolation: isolate;
  grid-template-columns: calc(var(--chart-size) * 0.9) calc(var(--chart-size) * 0.1) minmax(0, 1fr);
  grid-template-rows: 1fr auto auto 1fr;
  align-items: center;
  min-height: 4.5rem;
  padding-block: 5px;
}
.shape {
  position: absolute;
  z-index: -1;
  left: 0;
  top: 7px;
  width: var(--chart-size);
  height: calc(100% - 14px);
  overflow: visible;
}
polygon {
  fill: var(--layer);
  stroke: var(--layer);
  stroke-linejoin: round;
  stroke-width: 6px;
}
line {
  stroke: var(--link);
}
dt,
.people {
  text-align: center;
}
dt {
  grid-area: 2 / 1;
  font-size: var(--font-size-section);
  font-weight: var(--font-weight-semibold);
}
.people {
  grid-area: 3 / 1;
  margin-top: 2px;
  font-size: var(--font-size-metric);
  font-weight: var(--font-weight-bold);
  line-height: var(--line-height-title);
}
.people span {
  font-size: var(--font-size-body);
  font-weight: var(--font-weight-medium);
}

.change {
  grid-area: 1 / 3 / -1 / 4;
  position: relative;
  color: var(--ink);
  padding: 10px 16px;
  border-radius: 8px;
}
.stage:not(.base, .final) .change {
  background: var(--wash);
}
.change::before {
  content: '';
  position: absolute;
  top: 50%;
  left: 0;
  translate: -50% -50%;
  width: 6px;
  height: 6px;
  border-radius: 50%;
  background: var(--tone);
  box-shadow: 0 0 0 3px color-mix(in srgb, var(--layer) 55%, transparent);
}
.heading,
.summary {
  display: flex;
  align-items: center;
}
.heading {
  flex-wrap: wrap;
  justify-content: space-between;
  gap: 6px 10px;
}
.summary {
  gap: 7px;
  font-size: var(--font-size-section);
  font-weight: var(--font-weight-semibold);
}
.symbol {
  flex: none;
  width: 16px;
  height: 16px;
  color: var(--tone);
}
.base .summary {
  color: var(--quiet);
  font-size: var(--font-size-body);
  font-weight: var(--font-weight-medium);
}
.final .summary {
  color: var(--accent);
}
.amount,
.people {
  white-space: nowrap;
}
strong {
  margin-inline: 2px;
  color: var(--tone);
  font-size: var(--font-size-title);
  font-weight: var(--font-weight-bold);
}
.loss {
  color: var(--candidate-orange);
}
.modes {
  display: inline-flex;
  border-radius: 5px;
  background: color-mix(in srgb, var(--tone) 8%, var(--paper));
  padding: 2px;
}
.modes button {
  border: none;
  border-radius: 4px;
  padding: 3px 9px;
  background: transparent;
  color: var(--quiet);
  font-size: var(--font-size-meta);
  cursor: pointer;
}
.modes button[aria-pressed='true'] {
  color: var(--tone);
  background: var(--paper);
  box-shadow: 0 1px 3px #1936441a;
  font-weight: var(--font-weight-semibold);
}
.modes button:hover {
  color: var(--tone);
}
.checks {
  display: grid;
  grid-template-columns: max-content minmax(0, 1fr);
  column-gap: 14px;
  align-items: baseline;
}
.subtotal {
  grid-column: 1;
  display: flex;
  gap: 8px;
  justify-content: space-between;
  margin-top: 6px;
  font-weight: var(--font-weight-semibold);
}
.checks .reasons,
.failures {
  grid-column: 2;
  padding-left: 12px;
  border-left: 1px solid var(--link);
}
.failures {
  display: grid;
  gap: 5px;
  margin-top: 6px;
}
.failures ul {
  display: grid;
  gap: 2px;
  margin: 4px 0 0;
  padding: 0;
  list-style: none;
}
.failures li {
  display: flex;
  justify-content: space-between;
  gap: 6px;
  max-width: 19em;
}
.failures b {
  color: var(--tone);
}
.failures .note {
  margin-top: 2px;
}
.reasons {
  display: flex;
  flex-wrap: wrap;
  gap: 4px 26px;
  overflow: hidden;
  margin-top: 5px;
}
.reasons span {
  position: relative;
  overflow-wrap: anywhere;
}
.reasons span::before {
  content: '';
  position: absolute;
  left: -13px;
  top: 20%;
  bottom: 20%;
  border-left: 1px solid var(--link);
}
.reasons b {
  margin-left: 2px;
  color: var(--tone);
  font-weight: var(--font-weight-bold);
  font-size: var(--font-size-emphasis);
}
.zero,
.zero b {
  color: var(--quiet);
  font-weight: var(--font-weight-regular);
}
.note {
  margin-top: 5px;
  color: var(--quiet);
  font-size: var(--font-size-meta);
}

@container talent-panel (max-width: 52rem) {
  .chart {
    padding-inline: 14px;
  }
  .stage {
    --chart-size: max(15.5rem, 39%);
  }
  dt,
  .summary {
    font-size: var(--font-size-body);
  }
  .people {
    font-size: var(--font-size-title);
  }
  .change {
    padding: 10px 12px;
  }
  .heading {
    column-gap: 6px;
  }
  .modes button {
    padding-inline: 6px;
  }
  .reasons {
    column-gap: 18px;
  }
  .reasons span::before {
    left: -9px;
  }
  .checks {
    display: block;
  }
  .subtotal {
    justify-content: flex-start;
  }
  .checks .reasons,
  .failures {
    padding-left: 8px;
  }
}
@container talent-panel (max-width: 37.5rem) {
  .funnel {
    margin-inline: 12px;
  }
  .chart {
    margin-block: 6px;
    padding-inline: 10px;
  }
  .stage {
    --chart-size: 22%;
    display: flex;
    flex-wrap: wrap;
    column-gap: 8px;
    align-content: center;
    padding: 10px 10px 10px calc(var(--chart-size) + 10px);
    min-height: 4.5rem;
  }
  .stage:not(.base, .final)::before {
    content: '';
    position: absolute;
    z-index: -1;
    inset: 5px 0 5px var(--chart-size);
    border-radius: 8px;
    background: var(--wash);
  }
  dt {
    color: var(--ink);
    font-size: var(--font-size-section);
  }
  .people {
    margin: 0;
    color: var(--tone);
  }
  .change {
    width: 100%;
    padding: 3px 0 6px;
    font-size: var(--font-size-meta);
  }
  .stage:not(.base, .final) .change {
    background: transparent;
  }
  .change::before,
  .symbol {
    display: none;
  }
  .summary strong {
    font-size: var(--font-size-emphasis);
  }
  .modes button {
    padding: 5px 8px;
  }
  .reasons b {
    font-size: var(--font-size-body);
  }
}
@container talent-panel (max-width: 19rem) {
  .stage {
    --chart-size: 17%;
  }
  .people {
    font-size: var(--font-size-emphasis);
  }
  .modes button {
    padding-inline: 6px;
  }
}
</style>
