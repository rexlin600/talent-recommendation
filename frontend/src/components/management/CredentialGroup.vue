<script lang="ts">
export const credentialGroups = [
  { key: 'skills', title: '专业技能', nameKey: 'skillName' },
  { key: 'certificates', title: '证书 / 成果', nameKey: 'certificateName' },
  { key: 'tools', title: '工具', nameKey: 'skillName' },
  { key: 'languages', title: '语言', nameKey: 'languageName' },
  { key: 'awards', title: '奖项', nameKey: 'awardName' },
] as const

export type CredentialKind = (typeof credentialGroups)[number]['key']
</script>

<script setup lang="ts" generic="Item">
import { computed } from 'vue'
import CredentialPill from './CredentialPill.vue'

const props = defineProps<{ kind: CredentialKind; items: Item[] }>()
const title = computed(() => credentialGroups.find(group => group.key === props.kind)?.title)
const tone = computed(() => (props.kind === 'tools' || props.kind === 'languages' ? 'teal' : 'purple'))
const valueLabel = computed(() =>
  props.kind === 'certificates' || props.kind === 'awards' ? '有效期' : '熟练度',
)
</script>

<template>
  <div class="read-credential-group" :data-kind="kind" :data-profile-subsection="kind">
    <h4>{{ title }}</h4>
    <div v-if="items.length" class="credential-records" role="list">
      <CredentialPill
        v-for="(item, index) in items"
        :key="index"
        class="resume-credential-pill"
        role="listitem"
        :tone="tone"
        :value-label="valueLabel"
      >
        <template #name><slot name="name" :item="item" /></template>
        <slot :item="item" />
      </CredentialPill>
    </div>
    <p v-else class="resume-credential-pill credential-empty">当前档案无记录</p>
    <slot name="details" />
  </div>
</template>

<style scoped>
.read-credential-group + .read-credential-group {
  margin-block-start: 7px;
  padding-block-start: 7px;
  border-block-start: 1px solid var(--soft-rule);
}
.read-credential-group h4 {
  margin: 0 0 4px;
  font-size: var(--font-size-meta);
  color: var(--quiet);
}
.credential-records {
  display: flex;
  flex-wrap: wrap;
  align-items: start;
  gap: 7px 8px;
}
.credential-empty {
  display: inline-flex;
  align-items: baseline;
  gap: 6px;
  margin: 0;
  box-sizing: border-box;
  min-width: 0;
  max-width: 100%;
  padding: 4px 10px;
  border: 1px solid var(--soft-rule);
  border-radius: 14px;
  background: var(--desk);
  color: var(--quiet);
  font-size: var(--font-size-meta);
  overflow-wrap: anywhere;
}
</style>
