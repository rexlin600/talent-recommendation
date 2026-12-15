<script setup lang="ts">
import { computed, onBeforeUnmount, onMounted, ref } from 'vue'
import {
  credentialFields,
  historyFields,
  privateProfileFields,
  profileGroups,
  profileValue,
  type Profile,
} from '../../domain/recruitment'
import ExperienceEntries from './ExperienceEntries.vue'
import HistoryEntries from './HistoryEntries.vue'
import ProfileCredentials from './ProfileCredentials.vue'

const props = defineProps<{ profile: Profile; summaryOnly?: boolean }>()
const active = ref(profileGroups[0]!.title)
const root = ref<HTMLElement>()
let drawerBody: Element | null = null

const filled = (key: keyof Profile) => Boolean(props.profile[key]?.trim())
const hasWork = computed(() => (['work', 'company', 'role'] as const).some(filled))
const groups = computed(() =>
  profileGroups.flatMap(group => {
    const keys = group.fields.map(field => field.key)
    const populated =
      group.title === '基本信息' ||
      (group.title === '工作经历' ? hasWork.value || filled('industry') : keys.some(filled))
    if (!populated) return []
    const fields = group.fields.filter(
      field => !privateProfileFields.includes(field.key) && filled(field.key),
    )
    const facts = fields.filter(({ key }) => {
      if (historyFields.includes(key) || credentialFields.includes(key) || key === 'selfReview') return false
      if (group.title === '教育经历') return false
      if (group.title === '工作经历') return key === 'industry' && Boolean(props.profile.industry)
      return true
    })
    return [{ ...group, facts }]
  }),
)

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
  const section = [...(root.value?.querySelectorAll<HTMLElement>('[data-section]') ?? [])].find(
    item => item.dataset.section === name,
  )
  if (!section) return
  active.value = name
  section.scrollIntoView({ block: 'start' })
  section.focus({ preventScroll: true })
}
</script>

<template>
  <div v-if="summaryOnly" ref="root"><slot name="summary" /></div>
  <div v-else ref="root" class="profile-overview" :class="{ 'profile-overview-single': groups.length === 1 }">
    <nav v-if="groups.length > 1" class="section-directory" aria-label="档案目录">
      <span>目录</span>
      <button
        v-for="{ title } in groups"
        :key="title"
        type="button"
        :aria-current="active === title ? 'location' : undefined"
        @click="show(title)"
      >
        {{ title }}
      </button>
    </nav>
    <div class="profile-sections">
      <section
        v-for="group in groups"
        :key="group.title"
        :class="{ 'detail-section': group.title !== '基本信息' || !$slots.summary }"
        :data-section="group.title"
        tabindex="-1"
      >
        <slot v-if="group.title === '基本信息' && $slots.summary" name="summary" />
        <template v-else>
          <h3>{{ group.title }}</h3>
          <dl v-if="group.facts.length" class="detail-facts profile-facts">
            <div v-for="field in group.facts" :key="field.key">
              <dt>{{ field.label }}</dt>
              <dd :data-field="field.key" :class="{ 'talent-compensation': field.key === 'salary' }">
                {{ profileValue(field.key, profile[field.key]) }}
              </dd>
            </div>
          </dl>
          <ProfileCredentials v-if="group.title === '证书与技能'" :profile="profile" />
          <ExperienceEntries
            v-else-if="group.title === '工作经历' && hasWork"
            :value="profile.work"
            kind="work"
            :primary="profile.company"
            :secondary="profile.role"
          />
          <ExperienceEntries
            v-else-if="group.title === '项目经历'"
            :value="profile.projects"
            kind="projects"
          />
          <HistoryEntries
            v-else-if="group.title === '教育经历'"
            :value="profile.education"
            :primary="profile.school"
            :secondary="profile.degree"
            :extra="profile.major"
            empty="暂无教育经历"
            education
          />
          <p v-else-if="group.title === '自我评价'" class="profile-prose">{{ profile.selfReview }}</p>
        </template>
      </section>
    </div>
  </div>
</template>

<style scoped>
.profile-overview-single {
  grid-template-columns: minmax(0, 1fr);
}
.talent-compensation {
  color: var(--candidate-green);
  font-weight: var(--font-weight-strong);
}
</style>
