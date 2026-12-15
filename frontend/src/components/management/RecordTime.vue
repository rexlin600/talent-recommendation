<script setup lang="ts">
import { computed } from 'vue'
import { timestamp } from '../../domain/recruitment'
const props = defineProps<{ value: string; empty?: string }>()
const parts = computed(() => timestamp(props.value))
</script>

<template>
  <time v-if="value" :datetime="value" class="record-time"
    >{{ parts[0] }}<small>{{ parts[1] }}</small></time
  >
  <div v-else class="cell-block secondary">
    —<small v-if="empty">{{ empty }}</small>
  </div>
</template>
