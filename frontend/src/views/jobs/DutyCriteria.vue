<script setup lang="ts">
import type { components } from '../../api/schema'
type Check = components['schemas']['DutyCheck']
defineProps<{ label: string; source?: string | null; editing: boolean }>()
const check = defineModel<Check | null>({ required: true })
const roleName = { owner: '本人负责', participant: '本人参与', independent: '独立完成' }
function createCheck() {
  check.value = {
    keyGroup: 0,
    responsibility: 'owner',
    operator: 'all',
    scope: 'event',
    sections: ['work', 'project'],
    actions: [{ action: '' }],
  }
}
function terms(event: Event) {
  return [
    ...new Set(
      (event.target as HTMLInputElement).value
        .split(/[、,，]/)
        .map(x => x.trim())
        .filter(Boolean),
    ),
  ]
}
function months(event: Event) {
  return (event.target as HTMLInputElement).valueAsNumber || null
}
</script>
<template>
  <details class="duty">
    <summary>
      <strong v-if="check?.keyGroup">关键组 {{ check.keyGroup }} · </strong>
      <span v-if="check"
        >{{ roleName[check.responsibility] }} ·
        {{ check.actions.map(a => a.action).join(check.operator === 'all' ? ' 和 ' : ' 或 ') }} ·
        核实依据</span
      >
      <span v-else>未设核实依据 · 仅提示</span>
    </summary>
    <p>岗位原句　{{ label }}</p>
    <small v-if="source">来源　{{ source }}</small>
    <template v-if="check && editing">
      <div class="fields">
        <label
          >责任
          <select v-model="check.responsibility">
            <option v-for="(name, role) in roleName" :key="role" :value="role">{{ name }}</option>
          </select>
        </label>
        <label
          >关键组号<input v-model.number="check.keyGroup" type="number" min="0" max="100" required
        /></label>
        <label
          >动作组合<select v-model="check.operator">
            <option value="all">全部满足</option>
            <option value="any">任选其一</option>
          </select></label
        >
        <label
          >举证范围<select v-model="check.scope">
            <option value="event">同一事件</option>
            <option value="record">同一段经历</option>
          </select></label
        >
      </div>
      <p>0 表示普通职责。同组任一项有依据就标记该组，未核实仍参与排名。每个对象或别称之间用顿号隔开。</p>
      <div v-for="(action, index) in check.actions" :key="index" class="fields action">
        <label>动作 {{ index + 1 }}<input v-model.trim="action.action" required maxlength="64" /></label>
        <label
          >业务对象<input
            :value="action.objects?.join('、')"
            placeholder="例如 经销商"
            @change="action.objects = terms($event)"
        /></label>
        <label
          >允许举证的别称<input :value="action.aliases?.join('、')" @change="action.aliases = terms($event)"
        /></label>
        <label
          >必要结果<input
            :value="action.result ?? ''"
            maxlength="64"
            @input="action.result = ($event.target as HTMLInputElement).value.trim() || null"
        /></label>
        <button
          v-if="check.actions.length > 1"
          type="button"
          class="text-button"
          @click="check.actions.splice(index, 1)"
        >
          移除动作 {{ index + 1 }}
        </button>
      </div>
      <button
        v-if="check.actions.length < 12"
        type="button"
        class="text-button"
        @click="check.actions.push({ action: '' })"
      >
        ＋ 添加动作
      </button>
      <div class="fields">
        <label
          >不采信的表述<input
            :value="check.exclusions?.join('、')"
            @change="check.exclusions = terms($event)"
        /></label>
        <div>
          来源
          <label><input v-model="check.sections" type="checkbox" value="work" />任职</label>
          <label><input v-model="check.sections" type="checkbox" value="project" />项目</label>
        </div>
        <label
          >只看最近（月）<input
            :value="check.recencyMonths"
            type="number"
            min="1"
            max="1200"
            placeholder="不限"
            @input="check.recencyMonths = months($event)"
        /></label>
        <label
          >最短时长（月）<input
            :value="check.minMonths"
            type="number"
            min="1"
            :max="check.recencyMonths || 1200"
            placeholder="不限"
            @input="check.minMonths = months($event)"
        /></label>
      </div>
      <button type="button" class="text-button" @click="check = null">清除判据，分值需改为 0</button>
    </template>
    <button v-else-if="editing" type="button" class="text-button" @click="createCheck">补充核实依据</button>
    <template v-else-if="check">
      <p>
        {{ check.sections.map(s => (s === 'work' ? '任职' : '项目')).join('或') }} ·
        {{ check.scope === 'event' ? '同一事件' : '同一段经历' }} ·
        {{ check.operator === 'all' ? '全部满足' : '任选其一' }}
        <span v-if="check.recencyMonths"> · 最近 {{ check.recencyMonths }} 个月</span>
        <span v-if="check.minMonths"> · 至少 {{ check.minMonths }} 个月</span>
      </p>
      <p v-for="(a, i) in check.actions" :key="i">
        {{ [a.action, ...(a.aliases ?? [])].join(' / ') }}　{{ a.objects?.join(' / ') }}
        <span v-if="a.result"> · 结果 {{ a.result }}</span>
      </p>
      <p v-if="check.exclusions?.length">不采信　{{ check.exclusions.join('、') }}</p>
    </template>
  </details>
</template>
<style scoped>
.duty {
  background: var(--surface-muted, #f6f8fa);
  padding: 8px 12px;
  color: var(--quiet);
  margin-bottom: 12px;
  border-radius: 6px;
  font-size: var(--font-size-meta);
  overflow-wrap: anywhere;
}
summary {
  cursor: pointer;
  color: var(--accent);
}
p {
  margin: 6px 0;
}
.fields {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(min(12rem, 100%), 1fr));
  gap: 8px;
  margin: 10px 0;
}
.action {
  border-top: 1px solid var(--rule);
  padding-top: 8px;
}
.fields > label {
  display: grid;
  gap: 4px;
}
.fields > div label {
  margin-left: 6px;
  white-space: nowrap;
}
select,
input:not([type='checkbox']) {
  min-width: 0;
  width: 100%;
  padding: 6px 8px;
  border-radius: 4px;
  border: 1px solid var(--control-border);
  color: var(--ink);
  background: var(--surface, #fff);
}
</style>
