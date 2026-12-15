<script setup lang="ts">
import type { Source } from '../../api/governance'
import { origins } from '../../api/knowledge'

defineProps<{ row: Source; compact?: boolean; full?: boolean }>()
defineEmits<{ open: [reference: string] }>()
</script>

<template>
  <div class="source-term-details">
    <template v-if="row.status === 'mapped' && row.reference">
      <button v-if="!compact" type="button" class="kb-link" @click.stop="$emit('open', row.reference)">
        {{ row.label || row.reference }}
      </button>
      <strong v-else>{{ row.label || row.reference }}</strong>
      <small
        >编码 {{ row.reference
        }}<template v-if="row.termOrigin"> · {{ origins[row.termOrigin] }}</template></small
      >
      <small v-if="row.aliases?.length" class="kb-clamp" :title="row.aliases.join('、')"
        >别名：{{ row.aliases.join('、') }}</small
      >
      <small v-else>暂无别名</small>
    </template>
    <template v-else>
      <strong class="term-unbound">尚未归一</strong>
      <div
        v-for="candidate in (row.suggestion?.candidates ?? []).slice(0, full ? undefined : compact ? 1 : 3)"
        :key="candidate.reference"
        class="source-candidate"
      >
        <small><b>候选：</b>{{ candidate.label }} · {{ candidate.reference }}</small>
        <small v-if="candidate.aliases?.length" class="kb-clamp" :title="candidate.aliases.join('、')"
          >别名：{{ candidate.aliases.join('、') }}</small
        >
      </div>
      <small v-if="!row.suggestion?.candidates?.length">暂无候选标准词</small>
      <small v-else-if="!full && row.suggestion.candidates.length > (compact ? 1 : 3)"
        >另有 {{ row.suggestion.candidates.length - (compact ? 1 : 3) }} 个候选</small
      >
    </template>
  </div>
</template>
<style scoped>
.source-term-details small {
  display: block;
  color: var(--quiet);
  overflow-wrap: anywhere;
}
.source-term-details small.kb-clamp {
  display: -webkit-box;
}
.term-unbound {
  color: var(--quiet);
  font-weight: var(--font-weight-semibold);
}
.source-candidate + .source-candidate {
  margin-top: 4px;
}
</style>
