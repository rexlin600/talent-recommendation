<script setup lang="ts">
import { statusTone } from '../../domain/recruitment'
defineProps<{ status: string }>()
</script>

<template>
  <span class="record-status" :data-tone="statusTone(status)">{{ status }}</span>
</template>
