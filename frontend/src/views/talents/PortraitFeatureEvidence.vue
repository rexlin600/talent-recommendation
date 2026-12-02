<script setup lang="ts">
import type { ProfileFeature } from '../../api/talents'
import PortraitEvidence from './PortraitEvidence.vue'
import { catalogLabels } from './portraitFeatures'
defineProps<{ item: ProfileFeature; expanded?: boolean }>()
</script>

<template>
  <component :is="expanded ? 'div' : 'details'" class="feature-evidence">
    <summary v-if="!expanded">来源依据（{{ item.evidence.length + item.catalogRefs.length }}）</summary>
    <ul v-if="item.catalogRefs.length" class="catalogs" aria-label="知识库依据">
      <li v-for="ref in item.catalogRefs" :key="ref.catalog + ref.reference">{{ catalogLabels[ref.catalog] }}词条 · {{ ref.label }} <small>#{{ ref.reference }}</small></li>
    </ul>
    <PortraitEvidence :evidence="item.evidence" />
  </component>
</template>

<style scoped>
.feature-evidence summary { cursor: pointer; color: var(--accent); font-size: var(--font-size-meta); }
.catalogs { display: grid; gap: 2px; list-style: none; padding: 0; margin: 5px 0; color: var(--candidate-purple); }
.catalogs small { color: var(--quiet); }
</style>
