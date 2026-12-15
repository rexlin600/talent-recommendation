<script setup lang="ts">
import { Hide, View } from '@element-plus/icons-vue'
import { computed, ref, watch } from 'vue'
import { privateProfileFields, profileValue, type Profile } from '../../domain/recruitment'

const props = defineProps<{ profile: Profile }>()
const revealed = ref<(keyof Profile)[]>([])
const labels = { phone: '手机号', email: '邮箱', wechat: '微信号' } as const
const contacts = computed(() =>
  privateProfileFields.flatMap(key => {
    if (!(key in labels) || !props.profile[key]) return []
    return [{ key, label: labels[key as keyof typeof labels], value: props.profile[key] }]
  }),
)

watch(
  () => props.profile,
  () => {
    revealed.value = []
  },
)

function toggle(key: keyof Profile) {
  revealed.value = revealed.value.includes(key)
    ? revealed.value.filter(item => item !== key)
    : [...revealed.value, key]
}
</script>

<template>
  <div v-if="contacts.length" class="profile-contacts">
    <div v-for="contact in contacts" :key="contact.key">
      <span>{{ contact.label }}</span>
      <b>{{ revealed.includes(contact.key) ? contact.value : profileValue(contact.key, contact.value) }}</b>
      <button
        type="button"
        class="contact-toggle"
        :aria-label="(revealed.includes(contact.key) ? '隐藏' : '查看') + contact.label"
        @click="toggle(contact.key)"
      >
        <component :is="revealed.includes(contact.key) ? Hide : View" aria-hidden="true" />
      </button>
    </div>
  </div>
</template>
