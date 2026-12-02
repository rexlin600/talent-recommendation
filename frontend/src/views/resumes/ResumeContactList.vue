<script setup lang="ts">
import { computed, ref, watch } from 'vue'
import { maskEmail, maskPhone } from '../../domain/recruitment'
import ResumeContactVisibility from './ResumeContactVisibility.vue'

type Contact = { contactType: number; value: string; path?: string }
const props = defineProps<{ contacts: Contact[]; fixed?: boolean }>()
const contactTypes = [{ type: 1, label: '手机' }, { type: 3, label: '微信' }, { type: 2, label: '邮箱' }]
const groups = computed(() => {
  const entries = props.contacts.map((contact, index) => ({
    ...contact,
    path: contact.path || `contacts.${index}.value`,
  }))
  return contactTypes.map(group => ({
    ...group,
    entries: entries.filter(contact => contact.contactType === group.type && contact.value),
  })).filter(group => props.fixed || group.entries.length)
})
const revealed = ref(new Set<string>())
watch(() => props.contacts, () => { revealed.value.clear() })

function mask(contact: Contact) {
  if (contact.contactType === 1) return maskPhone(contact.value)
  if (contact.contactType === 2) return maskEmail(contact.value)
  return '****'
}

function toggle(path: string) {
  if (revealed.value.has(path)) revealed.value.delete(path)
  else revealed.value.add(path)
}
</script>

<template>
  <div class="resume-contact-list" role="group" aria-label="联系方式" :class="{ 'contact-fixed': fixed }">
    <dl>
      <div v-for="group in groups" :key="group.type" :data-contact-type="group.type">
        <dt :data-resume-field="group.entries[0]?.path.replace(/\.value$/, '.contactType')">{{ group.label }}</dt>
        <dd v-if="!group.entries.length" class="contact-empty">-</dd>
        <dd v-else>
          <div v-for="(contact, index) in group.entries" :key="contact.path" class="contact-entry"
            :data-resume-field="contact.path">
            <span v-if="index" class="sr-only" :data-resume-field="contact.path.replace(/\.value$/, '.contactType')">{{ group.label }}</span>
            <span class="contact-value">{{ revealed.has(contact.path) ? contact.value : mask(contact) }}</span>
            <ResumeContactVisibility :revealed="revealed.has(contact.path)" :label="group.label" @toggle="toggle(contact.path)" />
          </div>
        </dd>
      </div>
    </dl>
  </div>
</template>

<style scoped>
.resume-contact-list { min-width: 0; }
.resume-contact-list dl {
  display: grid; grid-template-columns: repeat(auto-fit, minmax(min(100%, 228px), 1fr)); gap: 4px 12px; margin: 0;
}
.contact-fixed, .contact-fixed dl {
  display: grid;
  grid-column: 1 / -1;
  grid-template-columns: subgrid;
}
.contact-fixed dl > div:last-child { grid-column: span 2; }
.resume-contact-list dl > div {
  display: grid; grid-template-columns: max-content minmax(0, 1fr); gap: 6px; align-items: start;
  min-width: 0; padding-block: 2px;
}
.resume-contact-list dt { padding-top: 4px; color: var(--quiet); font-size: var(--font-size-meta); }
.resume-contact-list dd { min-width: 0; margin: 0; color: var(--ink); overflow-wrap: anywhere; }
.resume-contact-list .contact-empty { padding-top: 4px; }
.contact-entry { display: flex; align-items: center; gap: 3px; min-height: 24px; }
.contact-value { min-width: 0; }
</style>
