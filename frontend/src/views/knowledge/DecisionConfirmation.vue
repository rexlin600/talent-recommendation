<script setup lang="ts">
import { Document } from '@element-plus/icons-vue'
import { useId } from 'vue'
import RecordDrawer from '../../components/management/RecordDrawer.vue'

defineProps<{ title: string; subtitle: string; confirmLabel: string; busy: boolean; confirmDisabled?: boolean }>()
const emit = defineEmits<{ close: []; confirm: [] }>()
const formId = useId()
</script>

<template>
  <RecordDrawer
    open
    class="record-detail kb-entry-drawer"
    :title="title"
    :subtitle="subtitle"
    @close="!busy && emit('close')"
  >
    <form
      :id="formId"
      class="entry-form entry-sections"
      :aria-busy="busy"
      @submit.prevent="!busy && !confirmDisabled && emit('confirm')"
    >
      <section class="scope">
        <h3><Document aria-hidden="true" />处理范围</h3>
        <slot />
      </section>
      <slot name="settings" />
    </form>
    <template #footer>
      <button class="register-button" type="button" :disabled="busy" @click="emit('close')">取消</button>
      <button class="register-button primary" :form="formId" type="submit" :disabled="busy || confirmDisabled">
        {{ busy ? '正在提交…' : confirmLabel }}
      </button>
    </template>
  </RecordDrawer>
</template>

<style scoped>
.scope {
  display: grid;
  gap: 12px;
  overflow-wrap: anywhere;
}
.scope :slotted(p) {
  margin: 0;
}
</style>
