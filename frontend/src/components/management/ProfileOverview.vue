<script setup lang="ts">
import { computed, onBeforeUnmount, onMounted, ref } from 'vue'
import { credentialFields, historyFields, privateProfileFields, profileGroups, profileValue, type Profile } from '../../domain/recruitment'
import ExperienceEntries from './ExperienceEntries.vue'
import HistoryEntries from './HistoryEntries.vue'
import ProfileCredentials from './ProfileCredentials.vue'

const props = defineProps<{ profile: Profile; summaryOnly?: boolean }>()
const active = ref(profileGroups[0]!.title)
const root = ref<HTMLElement>()
let drawerBody: Element | null = null

const groups = computed(() => profileGroups.map(group => {
  const fields = group.fields.filter(field => !privateProfileFields.includes(field.key))
  const facts = fields.filter(({ key }) => {
    if (historyFields.includes(key) || credentialFields.includes(key) || key === 'selfReview') return false
    if (group.title === '教育经历') return false
    if (group.title === '工作经历') return key === 'industry' && Boolean(props.profile.industry)
    return true
  })
  return { ...group, fields, facts }
}))

function updateCurrent() {
  if (!drawerBody || !root.value) return
  const top = drawerBody.getBoundingClientRect().top + 28
  for (const section of root.value.querySelectorAll<HTMLElement>('[data-section]')) {
    if (section.getBoundingClientRect().top > top) break
    active.value = section.dataset.section || active.value
  }
}
onMounted(() => {
  drawerBody = root.value?.closest('.drawer-body') ?? null
  drawerBody?.addEventListener('scroll', updateCurrent, { passive: true })
})
onBeforeUnmount(() => drawerBody?.removeEventListener('scroll', updateCurrent))

function show(name: string) {
  const section = [...(root.value?.querySelectorAll<HTMLElement>('[data-section]') ?? [])].find(item => item.dataset.section === name)
  if (!section) return
  active.value = name
  section.scrollIntoView({ block: 'start' })
  section.focus({ preventScroll: true })
}

</script>

<template>
  <div v-if="summaryOnly" ref="root"><slot name="summary" /></div>
  <div v-else ref="root" class="profile-overview">
    <nav class="section-directory" aria-label="档案目录">
      <span>目录</span>
      <button v-for="{ title } in groups" :key="title" type="button" :aria-current="active === title ? 'location' : undefined"
        @click="show(title)">{{ title }}</button>
    </nav>
    <div class="profile-sections">
      <section v-for="group in groups" :key="group.title"
        :class="{ 'detail-section': group.title !== '基本信息' || !$slots.summary }" :data-section="group.title" tabindex="-1">
        <slot v-if="group.title === '基本信息' && $slots.summary" name="summary" />
        <template v-else>
          <h3>{{ group.title }}</h3>
          <dl v-if="group.facts.length" class="detail-facts profile-facts">
            <div v-for="field in group.facts" :key="field.key">
              <dt>{{ field.label }}</dt>
              <dd :data-field="profile[field.key] ? field.key : undefined">{{ profileValue(field.key, profile[field.key]) || '—' }}</dd>
            </div>
          </dl>
          <ProfileCredentials v-if="group.title === '证书与技能'" :profile="profile" />
          <template v-else>
            <template v-for="field in group.fields" :key="field.key">
              <ExperienceEntries v-if="field.key === 'work'" :value="profile.work" kind="work" :primary="profile.company" :secondary="profile.role" />
              <ExperienceEntries v-else-if="field.key === 'projects'" :value="profile.projects" kind="projects" />
              <HistoryEntries v-else-if="field.key === 'education'" :value="profile.education"
                :primary="profile.school" :secondary="profile.degree" :extra="profile.major" empty="暂无教育经历" education />
              <p v-else-if="field.key === 'selfReview'" class="profile-prose">{{ profile.selfReview || '暂无自我评价' }}</p>
            </template>
          </template>
        </template>
      </section>
    </div>
  </div>
</template>
