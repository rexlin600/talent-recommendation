<script setup lang="ts">
import { computed } from 'vue'
import { experienceEntries, type ExperienceKind } from '../../domain/profile-details'

const props = defineProps<{ value: string; kind: ExperienceKind; primary?: string; secondary?: string }>()
const entries = computed(() =>
  experienceEntries(props.value, { primary: props.primary, secondary: props.secondary }),
)
const labels = computed(() =>
  props.kind === 'work'
    ? { name: '公司', role: '岗位', content: '工作内容', outcome: '工作成果', empty: '暂无工作经历' }
    : { name: '项目名称', role: '角色', content: '项目内容', outcome: '项目成果', empty: '暂无项目经历' },
)
</script>

<template>
  <ul v-if="entries.length" class="experience-list">
    <li v-for="(entry, index) in entries" :key="index" class="experience-entry">
      <div class="experience-period" :class="{ 'experience-undated': !entry.period }">
        {{ entry.period || '时间待确认' }}
      </div>
      <div class="experience-information">
        <dl class="experience-identity">
          <div class="experience-field">
            <dt>{{ labels.name }}</dt>
            <dd>
              <strong v-if="entry.primary">{{ entry.primary }}</strong>
              <span v-else class="experience-missing">未记录</span>
              <small v-if="entry.context.length">{{ entry.context.join(' / ') }}</small>
            </dd>
          </div>
          <div class="experience-field">
            <dt>{{ labels.role }}</dt>
            <dd>
              <strong v-if="entry.secondary">{{ entry.secondary }}</strong>
              <span v-else class="experience-missing">未记录</span>
            </dd>
          </div>
        </dl>
        <dl class="experience-details">
          <div class="experience-field experience-detail">
            <dt>职责</dt>
            <dd>
              <template v-if="entry.responsibilities.length">
                <p v-for="(text, part) in entry.responsibilities" :key="part">{{ text }}</p>
              </template>
              <span v-else class="experience-missing">未记录</span>
            </dd>
          </div>
          <div class="experience-field experience-detail">
            <dt>{{ labels.content }}</dt>
            <dd>
              <ul v-if="entry.content.length" class="experience-points">
                <li v-for="(text, part) in entry.content" :key="part">{{ text }}</li>
              </ul>
              <span v-else class="experience-missing">未记录</span>
            </dd>
          </div>
          <div class="experience-field experience-detail">
            <dt>{{ labels.outcome }}</dt>
            <dd>
              <template v-if="entry.outcomes.length">
                <p v-for="(text, part) in entry.outcomes" :key="part">{{ text }}</p>
              </template>
              <span v-else class="experience-missing">未记录</span>
            </dd>
          </div>
        </dl>
      </div>
    </li>
  </ul>
  <span v-else class="secondary">{{ labels.empty }}</span>
</template>
