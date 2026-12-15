<script setup lang="ts">
import { computed } from 'vue'
import { credentialEntries, type CredentialKind } from '../../domain/profile-details'
import type { Profile } from '../../domain/recruitment'

const props = defineProps<{ profile: Pick<Profile, CredentialKind> }>()
const groups: { key: CredentialKind; label: string }[] = [
  { key: 'skills', label: '专业技能' },
  { key: 'certificates', label: '证书 / 成果' },
  { key: 'tools', label: '工具' },
  { key: 'languages', label: '语言' },
]
const rows = computed(() =>
  groups
    .map(group => ({
      ...group,
      entries: credentialEntries(props.profile[group.key], group.key).map(entry => ({
        ...entry,
        badge: entry.badge || (group.key === 'certificates' ? '' : '待判断'),
      })),
    }))
    .filter(group => group.entries.length),
)
</script>

<template>
  <dl v-if="rows.length" class="credential-groups">
    <div v-for="row in rows" :key="row.key" class="credential-group" :data-kind="row.key">
      <dt>{{ row.label }}</dt>
      <dd>
        <ul class="credential-list">
          <li v-for="(entry, index) in row.entries" :key="index" class="credential-chip">
            <span class="credential-name">{{ entry.name }}</span>
            <span v-if="entry.badge" class="credential-badge" :data-status="entry.badge">{{
              entry.badge
            }}</span>
            <span v-if="entry.expiry" class="credential-meta">至 {{ entry.expiry }}</span>
            <span v-for="(note, noteIndex) in entry.notes" :key="noteIndex" class="credential-meta">{{
              note
            }}</span>
          </li>
        </ul>
      </dd>
    </div>
  </dl>
</template>
