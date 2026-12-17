<script setup lang="ts">
import { computed, ref, watch } from 'vue'
import { newJobIntakeKey } from '../../api/jobs'
import type { components } from '../../api/schema'
type S = components['schemas']
const props = defineProps<{
  policy: S['ScorePolicy']
  migration?: S['MigrationReview'] | null
  token: string
  editing: boolean
  available: boolean
  busy: boolean
  error: string
}>()
const emit = defineEmits<{
  edit: []
  cancel: []
  save: [data: S['UpdateScorePolicy']]
  migrate: [data: S['ConfirmMigration']]
}>()
type Value = number | ''
const match = ref<Value>(props.policy.matchPoints)
const items = ref<Record<string, Value>>({})
const valid = (n: Value | undefined): n is number =>
  typeof n === 'number' && Number.isInteger(n) && n >= 0 && n <= 100
watch(
  () => props.editing,
  () => {
    match.value = props.policy.matchPoints
    items.value = Object.fromEntries(props.policy.items.map(item => [item.requirementId, item.points]))
  },
  { immediate: true },
)
const groups = computed(() =>
  (['preferred', 'tag'] as const).map(tier => {
    const rows = props.policy.items.filter(item => item.tier === tier)
    return {
      tier,
      label: tier === 'preferred' ? '优先条件' : '加分项',
      rows,
      points: rows.reduce((n, row) => n + Number(items.value[row.requirementId] || 0), 0),
    }
  }),
)
const total = computed(() => groups.value.reduce((n, g) => n + g.points, Number(match.value)))
const correct = computed(
  () =>
    valid(match.value) &&
    total.value === 100 &&
    props.policy.items.every(item => valid(items.value[item.requirementId])),
)
let requestId = ''
let previous = ''
function save() {
  if (props.busy || !props.editing || !correct.value || props.migration) return
  const values = {
    expectedPortraitToken: props.token,
    expectedPolicyVersion: props.policy.version,
    matchPoints: Number(match.value),
    items: props.policy.items.map(row => ({
      requirementId: row.requirementId,
      points: Number(items.value[row.requirementId]),
    })),
  }
  if (previous !== JSON.stringify(values)) {
    previous = JSON.stringify(values)
    requestId = newJobIntakeKey()
  }
  emit('save', { ...values, requestId })
}
function migrate() {
  if (!props.migration || props.busy || !props.available) return
  emit('migrate', {
    migrationDigest: props.migration.digest,
    expectedChangeToken: props.token,
    expectedPolicyVersion: props.policy.version,
  })
}
</script>
<template>
  <section class="policy" aria-label="推荐评分规则">
    <template v-if="migration">
      <h4>确认历史硬条件用途</h4>
      <p>以下要求将退出硬条件过滤。确认后按新用途发布，原有分组和任选关系保留。</p>
      <div v-for="change in migration.changes" :key="change.requirementId" class="change">
        <b>{{ change.label }}</b>
        <span>硬性条件 → {{ change.proposedUse === 'preferred' ? '优先条件' : '仅核实' }}</span>
        <small>{{ change.reason }}</small>
      </div>
      <button
        v-if="policy.canEdit"
        type="button"
        class="register-button primary"
        :disabled="!available || busy"
        @click="migrate"
      >
        {{ busy ? '正在发布…' : '确认以上调整并发布' }}
      </button>
      <p v-else>等待有评分权限的负责人确认。</p>
    </template>
    <template v-else>
      <header>
        <h4>推荐评分 · {{ policy.mode === 'default' ? '默认分配' : '岗位自定义' }}</h4>
        <button
          v-if="policy.canEdit && !editing"
          class="text-button"
          type="button"
          :disabled="!available"
          @click="emit('edit')"
        >
          {{ policy.state === 'pending' ? '核对分值' : '调整分值' }}
        </button>
      </header>
      <p v-if="policy.state === 'pending'" class="warning" role="status">
        条件有变化，下列分值为待确认建议。确认保存后才能发布本版推荐。
      </p>
      <div class="split" aria-hidden="true">
        <i :style="{ width: Math.min(100, Math.max(0, Number(match))) + '%' }"></i>
        <i
          v-for="g in groups"
          :key="g.tier"
          :style="{ width: Math.min(100, Math.max(0, g.points)) + '%' }"
        ></i>
      </div>
      <form @submit.prevent="save">
        <div class="totals">
          <label
            >岗位匹配度
            <input
              v-if="editing"
              v-model.number="match"
              type="number"
              min="0"
              max="100"
              required
              aria-label="岗位匹配度满分"
              :disabled="busy"
            />
            <b v-else>{{ match }}</b> 分
          </label>
          <span v-for="g in groups" :key="g.tier"
            >{{ g.label }} <b>{{ g.points }}</b> 分</span
          >
          <strong :class="{ warning: !correct }" role="status">合计 {{ total }} / 100 分</strong>
        </div>
        <p>综合得分 = 岗位匹配度满分 × 匹配等级比例 ＋ 已满足的优先条件分 ＋ 已满足的加分项分</p>
        <p>
          完全匹配 100%、高度匹配 85%、部分匹配 60%、弱匹配 30%。无依据或不满足的条目得 0
          分，组合条件只计一次。
        </p>
        <template v-if="editing">
          <fieldset v-for="g in groups" :key="g.tier" :disabled="busy">
            <legend>{{ g.label }} · 小计 {{ g.points }} 分</legend>
            <p v-if="!g.rows.length">没有可计分条目</p>
            <label v-for="row in g.rows" :key="row.requirementId">
              <span>{{ row.label }}</span>
              <input
                v-model.number="items[row.requirementId]"
                type="number"
                min="0"
                max="100"
                required
                :aria-label="row.label + ' 满分'"
              />
              分
            </label>
          </fieldset>
          <p v-if="!correct" class="warning" role="alert">请填写 0 到 100 的整数，合计须为 100 分。</p>
          <footer>
            <span>只改分值时，复用仍有效的判断并重新排序。</span>
            <button type="button" class="register-button" :disabled="busy" @click="emit('cancel')">
              取消
            </button>
            <button type="submit" class="register-button primary" :disabled="!correct || busy">
              {{ busy ? '保存中…' : '保存分值' }}
            </button>
          </footer>
        </template>
      </form>
    </template>
    <p v-if="error" class="warning" role="alert">{{ error }}</p>
  </section>
</template>
<style scoped>
.policy {
  padding: 14px 0;
  border-bottom: 1px solid var(--rule);
  font-variant-numeric: tabular-nums;
}
h4 {
  margin: 0;
}
header,
.totals,
footer,
label,
.change {
  display: flex;
  align-items: center;
  gap: 8px;
}
header,
.totals,
footer,
.change {
  flex-wrap: wrap;
  justify-content: space-between;
}
.change {
  margin: 14px 0;
}
small,
p,
footer span {
  color: var(--quiet);
  font-size: var(--font-size-meta);
}
p {
  margin: 6px 0;
}
.split {
  display: flex;
  gap: 2px;
  margin: 12px 0 9px;
}
.split i {
  height: 5px;
  background: var(--candidate-blue);
}
.split i:nth-child(2) {
  background: var(--candidate-purple);
}
.split i:nth-child(3) {
  background: var(--candidate-orange);
}
.totals b {
  font-size: var(--font-size-emphasis);
}
strong {
  color: var(--accent);
}
fieldset {
  margin: 14px 0;
  padding: 6px 0 0;
  border: 0;
  border-top: 1px solid var(--rule);
  min-width: 0;
}
legend {
  color: var(--accent);
  padding: 0 10px 0 0;
  font-weight: var(--font-weight-semibold);
}
fieldset label {
  margin: 5px 0;
}
label span {
  flex: 1;
  overflow-wrap: anywhere;
}
input {
  width: 5rem;
  text-align: right;
  padding: 6px 4px;
  border: 1px solid var(--control-border);
  color: var(--ink);
  border-radius: 4px;
}
@container job-portrait (max-width: 31rem) {
  footer {
    justify-content: flex-end;
  }
  footer span {
    flex-basis: 100%;
  }
}
footer span {
  margin-right: auto;
}
.warning {
  color: var(--candidate-red);
}
</style>
