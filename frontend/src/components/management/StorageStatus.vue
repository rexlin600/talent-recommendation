<script setup lang="ts">
import { useRecruitment } from '../../stores/recruitment'
const store = useRecruitment()
</script>

<template>
  <div v-if="store.storageError" class="register-warning" role="alert">
    {{ store.storageError }} <button type="button" class="text-button" @click="store.load()">重试</button>
  </div>
</template>
