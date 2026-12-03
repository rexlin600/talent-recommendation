<script setup lang="ts">
import { ref } from 'vue'
import type { ProfileFeature, TalentDetail } from '../../api/talents'
import { basisLabels, catalogLabels, featureLabel } from './portraitFeatures'
import { externalListing } from './sourceRegister'
import PortraitEvidence from './PortraitEvidence.vue'

defineProps<{ features: ProfileFeature[]; detail: TalentDetail }>()
const open = ref(false)
</script>

<template>
  <details v-if="features.length" class="derived-features" @toggle="open = ($event.currentTarget as HTMLDetailsElement).open">
    <summary>派生特征与依据 · {{ features.length }} 项</summary>
    <ul v-if="open">
      <li v-for="(feature, index) in features" :key="index">
        <details>
          <summary><strong>{{ featureLabel(feature) }}</strong> · {{ basisLabels[feature.basis] }}
            <small v-if="feature.historical">历史补充</small></summary>
          <p v-if="feature.value">{{ feature.value }}</p>
          <dl>
            <div v-for="(field, i) in feature.fields.map(externalListing)" :key="i">
              <dt>{{ field.label }}</dt><dd><a v-if="field.href" :href="field.href" target="_blank" rel="noopener noreferrer">{{ field.value }} ↗</a><template v-else>{{ field.value }}</template></dd>
            </div>
            <div v-for="(ref, i) in feature.catalogRefs" :key="ref.catalog + i">
              <dt>{{ catalogLabels[ref.catalog] }}词条</dt><dd>{{ ref.label }} · #{{ ref.reference }}</dd>
            </div>
          </dl>
          <PortraitEvidence :evidence="feature.evidence" :detail="detail" />
        </details>
      </li>
    </ul>
  </details>
</template>

<style scoped>
.derived-features { padding: 5px 0 0; margin-top: 6px; border-top: 1px solid var(--rule); overflow-wrap: anywhere; }
.derived-features summary { cursor: pointer; color: var(--accent); padding-block: 4px; }
.derived-features ul { list-style: none; margin: 3px 0 0; padding-inline-start: 12px; border-inline-start: 2px solid var(--rule); }
.derived-features li + li { border-top: 1px solid var(--soft-rule); }
.derived-features li > details { padding-block: 3px; }
.derived-features small, dt { color: var(--quiet); font-size: var(--font-size-meta); }
.derived-features small { margin-inline-start: 8px; }
.derived-features p, dl { margin: 4px 0; white-space: pre-line; }
.derived-features dl > div { display: grid; grid-template-columns: minmax(72px, 23%) minmax(0, 1fr); gap: 8px; }
.derived-features dd { margin: 0; }
.derived-features a { color: var(--accent); text-underline-offset: 2px; }
</style>
