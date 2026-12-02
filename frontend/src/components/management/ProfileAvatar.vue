<script setup lang="ts">
import { Close } from '@element-plus/icons-vue'
import { computed, nextTick, onBeforeUnmount, ref, useId } from 'vue'
import type { Profile } from '../../domain/recruitment'
import ProfileMetadata from './ProfileMetadata.vue'

const props = defineProps<{
  profile: Profile; fallbackLabel?: string; detail?: boolean; birthYear?: number | null; knownOnly?: boolean
}>()
const label = computed(() => props.profile.name.trim() || props.fallbackLabel || '候选人')
const initial = computed(() => Array.from(props.profile.name.trim())[0] ?? '简')
const open = ref(false)
const dialog = ref<HTMLDialogElement>()
const trigger = ref<HTMLButtonElement>()
const headingId = useId()

async function preview() {
  if (open.value) return
  open.value = true
  await nextTick()
  if (!open.value || !dialog.value?.isConnected) return
  dialog.value.showModal()
}

function dismissed() {
  open.value = false
  trigger.value?.focus({ preventScroll: true })
}

onBeforeUnmount(() => {
  if (dialog.value?.open) dialog.value.close()
})
</script>

<template>
  <button ref="trigger" type="button" class="profile-avatar-trigger" :class="detail ? 'dossier-portrait' : 'record-avatar'"
    :aria-label="'放大查看' + label + '的头像'" title="放大头像" aria-haspopup="dialog" @click="preview">
    <span aria-hidden="true">{{ initial }}</span>
  </button>
  <Teleport to="body">
    <dialog v-if="open" ref="dialog" class="avatar-preview-dialog" :aria-labelledby="headingId"
      @close="dismissed" @click.self="dialog?.close()">
      <div class="avatar-preview-card">
        <button type="button" class="avatar-preview-close" aria-label="关闭头像预览" autofocus @click="dialog?.close()">
          <Close aria-hidden="true" />
        </button>
        <div class="avatar-preview-initial" aria-hidden="true">{{ initial }}</div>
        <h2 :id="headingId" class="type-title">{{ label }}的头像</h2>
        <p v-if="profile.role">{{ profile.role }}</p>
        <ProfileMetadata :profile="profile" :birth-year="birthYear" :known-only="knownOnly" inline />
      </div>
    </dialog>
  </Teleport>
</template>
