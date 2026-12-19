<script setup lang="ts">
import { computed, ref } from 'vue'
import { evidenceFieldLabel } from './resumeProfileFields'
import type { SkillTag } from './resumeSkillEvidence'

const props = defineProps<{ tags: SkillTag[] }>()
defineEmits<{ locate: [path: string] }>()
const opened = ref('')
const groups = computed(() =>
  ['工具', '技能', '方法']
    .map(kind => {
      const items = props.tags.filter(item => item.kind === kind)
      return { kind, items, active: items.find(item => item.key === opened.value) }
    })
    .filter(group => group.items.length),
)

function title(path: string) {
  return path === 'evaluation.0.summary'
    ? '个人评价'
    : evidenceFieldLabel(path.replace(/^evaluation\.0\./, 'evaluation.'))
}
function visible(path: string) {
  return /^work\.|^projects\.\d+\.(?:projectContent|projectAchievements|techStack)$|^evaluation\.0\.summary$/.test(
    path,
  )
}
</script>

<template>
  <div class="experience-skills">
    <h4>经历中识别的技能 <small>只读</small></h4>
    <div v-for="group in groups" :key="group.kind" class="evidence-row" :data-kind="group.kind">
      <h5>{{ group.kind }}</h5>
      <ul role="list" :aria-label="group.kind">
        <li v-for="item in group.items" :key="item.key">
          <button
            class="evidence-pill"
            type="button"
            :data-label-kind="item.kind"
            :aria-expanded="opened === item.key"
            title="查看标签依据"
            @click="opened = opened === item.key ? '' : item.key"
          >
            <strong>{{ item.name }}</strong>
            <template v-if="item.proofs.length === 1">
              <small v-if="item.proofs[0]!.level !== '未披露'">{{ item.proofs[0]!.level }}</small>
              <small v-if="item.proofs[0]!.months != null">{{ item.proofs[0]!.months }} 个月</small>
              <small v-if="item.proofs[0]!.relation === '本人自述'">个人自述</small>
            </template>
          </button>
        </li>
      </ul>
      <div v-if="group.active" class="skill-proof" aria-live="polite">
        <p v-for="proof in group.active.proofs" :key="proof.path + proof.key">
          <button
            v-if="!proof.restored && visible(proof.path)"
            type="button"
            class="text-button"
            :aria-label="'定位到' + title(proof.path)"
            @click="$emit('locate', proof.path)"
          >
            {{ proof.context || title(proof.path) }}
          </button>
          <template v-else>{{ proof.context || title(proof.path) }}</template>
          <span v-if="proof.restored"> · 原件补证</span>
          <span v-if="proof.level !== '未披露'"> · {{ proof.level }}</span>
          <span v-if="proof.months != null"> · {{ proof.months }} 个月</span>
          <span> · {{ proof.quote }}</span>
          <span class="sr-only">{{ proof.relation }}，{{ proof.positions.join('、') }}</span>
        </p>
      </div>
    </div>
  </div>
</template>

<style scoped src="../../styles/evidence-pill.css"></style>
<style scoped>
.experience-skills {
  display: grid;
  gap: 9px;
  min-width: 0;
}
.read-credential-group ~ .experience-skills {
  border-block-start: 1px solid var(--soft-rule);
  padding-block-start: 7px;
  margin-block-start: 7px;
}
h4,
h5,
p,
ul {
  margin: 0;
}
h4,
h5 {
  font-size: var(--font-size-meta);
}
h4 small,
h5,
.skill-proof {
  color: var(--quiet);
}
h4 small {
  margin-inline-start: 4px;
  font-size: var(--font-size-caption);
  font-weight: var(--font-weight-medium);
}
.evidence-row {
  display: grid;
  grid-template-columns: 6.5em minmax(0, 1fr);
  align-items: baseline;
  gap: 6px 12px;
}
ul {
  display: flex;
  flex-wrap: wrap;
  align-items: baseline;
  gap: 6px 8px;
  padding: 0;
  list-style: none;
}
li {
  min-width: 0;
  max-width: 100%;
}
.skill-proof {
  grid-column: 2;
  border-inline-start: 2px solid var(--candidate-purple);
  padding: 6px 10px;
  overflow-wrap: anywhere;
}
p + p {
  margin-block-start: 5px;
}
@media (max-width: 640px) {
  .evidence-row {
    grid-template-columns: minmax(0, 1fr);
  }
  .skill-proof {
    grid-column: 1;
  }
}
</style>
