<script setup lang="ts">
import { Close, User } from '@element-plus/icons-vue'
import { computed, nextTick, onBeforeUnmount, ref, useId } from 'vue'
import type { Profile } from '../../domain/recruitment'
import ProfileMetadata from './ProfileMetadata.vue'

const props = defineProps<{
  profile: Profile
  fallbackLabel?: string
  detail?: boolean
  birthYear?: number | null
  knownOnly?: boolean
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
  <button
    ref="trigger"
    type="button"
    class="profile-avatar-trigger"
    :class="detail ? 'dossier-portrait' : 'record-avatar'"
    :aria-label="'放大查看' + label + '的头像'"
    title="放大头像"
    aria-haspopup="dialog"
    @click="preview"
  >
    <span aria-hidden="true">{{ initial }}</span>
  </button>
  <Teleport to="body">
    <dialog
      v-if="open"
      ref="dialog"
      class="avatar-preview-dialog workbench-overlay workbench-dialog"
      :aria-labelledby="headingId"
      @close="dismissed"
      @click.self="dialog?.close()"
    >
      <header class="drawer-header dialog-header">
        <div class="overlay-heading">
          <span class="overlay-heading-icon" aria-hidden="true"><User /></span>
          <h2 :id="headingId" class="type-title">{{ label }}的头像</h2>
        </div>
        <button
          type="button"
          class="overlay-icon-button"
          aria-label="关闭头像预览"
          autofocus
          @click="dialog?.close()"
        >
          <Close aria-hidden="true" />
        </button>
      </header>
      <div class="avatar-preview-card dialog-body">
        <div class="avatar-preview-initial" aria-hidden="true">{{ initial }}</div>
        <p v-if="profile.role">{{ profile.role }}</p>
        <ProfileMetadata :profile="profile" :birth-year="birthYear" :known-only="knownOnly" inline />
      </div>
    </dialog>
  </Teleport>
</template>

<style scoped>
.avatar-preview-dialog {
  --dialog-width: 23.75rem;
}
.avatar-preview-card {
  display: grid;
  justify-items: center;
  gap: 10px;
  padding-block-end: 24px;
  text-align: center;
}
.avatar-preview-card p {
  margin: 0;
  color: var(--quiet);
}
.avatar-preview-card :deep(:is(.profile-metadata, .profile-metadata-group)) {
  justify-content: center;
}
.avatar-preview-initial {
  display: grid;
  place-items: center;
  inline-size: min(180px, 52vw);
  aspect-ratio: 1;
  border-radius: 18px;
  background: var(--overlay-muted);
  color: var(--accent);
  font-size: var(--font-size-avatar);
  font-weight: var(--font-weight-bold);
  line-height: var(--line-height-symbol);
}
</style>
