<script setup lang="ts">
import ProfileAction from '../../components/management/ProfileAction.vue'
import DrawerActions from '../../components/management/DrawerActions.vue'

defineProps<{
  target: string
  title: string
  addTitle?: string
  editing?: boolean
  canEdit?: boolean
  canAdd?: boolean
  inlineAdd?: boolean
  locked?: boolean
  busy?: boolean
  conflict?: boolean
  formId: string
  removals?: { key: string; label: string; marked: boolean }[]
}>()
const emit = defineEmits<{ edit: []; add: []; cancel: []; remove: [key: string] }>()
</script>

<template>
  <div class="talent-source-actions">
    <template v-if="editing">
      <DrawerActions v-if="removals?.length" label="记录操作" :disabled="busy">
        <template #more>
          <button v-for="item in removals" :key="item.key" type="button" @click="emit('remove', item.key)">
            {{ item.marked ? '撤销移除' : '移除' }}{{ item.label }}
          </button>
        </template>
      </DrawerActions>
      <button
        type="button"
        class="register-button talent-source-cancel"
        :disabled="busy"
        @click="emit('cancel')"
      >
        取消
      </button>
      <button type="submit" :form="formId" class="register-button primary" :disabled="busy || conflict">
        {{ busy ? '正在保存…' : '保存修改' }}
      </button>
    </template>
    <template v-else>
      <ProfileAction
        v-if="canEdit"
        :label="'编辑' + title"
        :data-source-action="target + '-edit'"
        :disabled="locked"
        @click="emit('edit')"
      />
      <ProfileAction
        v-if="addTitle"
        add
        :label="addTitle"
        :aria-haspopup="inlineAdd ? undefined : 'dialog'"
        :data-source-action="target + '-add'"
        :disabled="locked || !canAdd"
        @click="emit('add')"
      />
    </template>
  </div>
</template>

<style scoped>
.talent-source-actions {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  justify-content: end;
  gap: 6px;
  margin-inline-start: auto;
}
.talent-source-actions :deep(.drawer-tab-actions) {
  padding-block: 0;
}
</style>
