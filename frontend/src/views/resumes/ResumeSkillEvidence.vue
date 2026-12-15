<script setup lang="ts">
import { computed } from 'vue'
import { evidenceFieldLabel } from './resumeProfileFields'
import type { SkillSource } from './resumeSkillEvidence'

const props = defineProps<{ sources: SkillSource[] }>()
defineEmits<{ locate: [path: string] }>()
const groups = computed(() =>
  props.sources.map(source => ({
    ...source,
    title:
      source.path === 'evaluation.0.summary'
        ? '个人评价'
        : evidenceFieldLabel(source.path.replace(/^evaluation\.0\./, 'evaluation.')),
    // The profile only displays the evaluation summary and selected project fields.
    visible:
      /^work\.|^projects\.\d+\.(?:projectContent|projectAchievements|techStack)$|^evaluation\.0\.summary$/.test(
        source.path,
      ),
  })),
)
</script>

<template>
  <div class="experience-skills">
    <h4>经历中识别的技能 <small>只读</small></h4>
    <dl>
      <div v-for="group in groups" :key="group.path" class="evidence-row">
        <dt>
          <button
            v-if="group.visible"
            type="button"
            class="text-button"
            :aria-label="'定位到' + group.title"
            @click="$emit('locate', group.path)"
          >
            {{ group.title }}
          </button>
          <template v-else>{{ group.title }}</template>
        </dt>
        <dd>
          <ul role="list">
            <li
              v-for="entry in group.entries"
              :key="entry.key"
              :title="[group.title, entry.positions.join('、'), entry.relation].join(' · ')"
            >
              <strong>{{ entry.name }}</strong>
              <span><span class="sr-only">熟练度</span>{{ entry.level }}</span>
              <span v-if="entry.months != null">{{ entry.months }} 个月</span>
              <span class="sr-only">{{ entry.relation }}，{{ entry.positions.join('、') }}</span>
            </li>
          </ul>
        </dd>
      </div>
    </dl>
  </div>
</template>

<style scoped>
.experience-skills {
  border-block-start: 1px solid var(--soft-rule);
  padding-block-start: 7px;
  margin-block-start: 7px;
}
h4,
dl,
dd,
ul {
  margin: 0;
}
h4,
dt {
  font-size: var(--font-size-meta);
}
h4 small,
dt,
li {
  color: var(--quiet);
}
h4 small {
  margin-inline-start: 4px;
  font-size: var(--font-size-caption);
  font-weight: var(--font-weight-medium);
}
.evidence-row,
ul,
li {
  display: flex;
  flex-wrap: wrap;
  align-items: baseline;
}
.evidence-row {
  margin-block-start: 6px;
  gap: 4px 10px;
}
dt {
  flex: 0 1 10rem;
}
dt button {
  text-align: start;
}
dd {
  flex: 1 1 16rem;
  min-width: 0;
}
ul {
  gap: 5px 7px;
  padding: 0;
  list-style: none;
}
li {
  max-width: 100%;
  gap: 2px 6px;
  padding: 3px 8px;
  border: 1px solid color-mix(in srgb, var(--candidate-purple) 20%, var(--paper));
  border-radius: 14px;
  background: color-mix(in srgb, var(--candidate-purple) 6%, var(--paper));
  overflow-wrap: anywhere;
  font-size: var(--font-size-meta);
}
strong {
  color: var(--candidate-purple);
  font-size: var(--font-size-body);
  font-weight: var(--font-weight-semibold);
}
</style>
