<script setup lang="ts">
import { computed } from 'vue'
import { talentJobSearchLabel, type TalentDetail } from '../../api/talents'
import { dateLabel } from '../../domain/recruitment'
import { resumeEducationLabel, resumeGenderLabel, resumeLocationLabel } from '../resumes/resumePresentation'
import { salaryLabel, talentJobPeriod } from './talentPresentation'

const props = defineProps<{ detail: TalentDetail; section: 'education' | 'intent' | 'position_function' }>()
const fields = computed(() => {
  const row = props.detail
  if (props.section === 'intent') return ([
    ['意向职位', row.expectedTitle], ['期望城市', row.expectedCity],
    ['期望薪资', salaryLabel(row)], ['到岗所需时间', row.noticePeriodDays != null ? row.noticePeriodDays + ' 天' : null],
    ['求职状态', row.jobSearchStatus != null ? talentJobSearchLabel(row.jobSearchStatus) : null],
  ] as const).filter(([, value]) => value)
  if (props.section === 'position_function') return ([
    ['最近职位', row.position], ['最近单位', row.company], ['任职期间', talentJobPeriod(row)],
  ] as const).filter(([, value]) => value)
  return ([
    ['姓名', row.name], ['人才编号', row.id], ['所在地', resumeLocationLabel(row.currentLocation)],
    ['性别', row.genderCode != null ? resumeGenderLabel(row.genderCode) : null],
    ['出生年月', row.birthYear ? row.birthYear + ' 年' + (row.birthMonth ? row.birthMonth + ' 月' : '') : null],
    ['学历', row.degree || resumeEducationLabel(row.educationLevel)], ['院校', row.school],
    ['参加工作年份', row.workStartYear], ['累计工作年限', row.profileState === 2 && row.totalWorkYears != null ? row.totalWorkYears + ' 年' : null], ['档案版本', row.version],
    ['建档时间', row.createdAt && dateLabel(row.createdAt)],
    ['更新时间', row.updatedAt && dateLabel(row.updatedAt)],
    ['最近活跃', row.lastActiveAt && dateLabel(row.lastActiveAt)],
  ] as const).filter(([, value]) => value != null && value !== '')
})
</script>

<template>
  <dl v-if="fields.length" class="archive-facts">
    <div v-for="[label, value] in fields" :key="label"><dt>{{ label }}</dt><dd>{{ value }}</dd></div>
  </dl>
</template>

<style scoped>
.archive-facts { display: grid; grid-template-columns: repeat(auto-fit, minmax(min(100%, 158px), 1fr)); gap: 7px 14px; padding: 0; margin: 0 0 10px; }
.archive-facts > div { display: grid; align-content: start; gap: 2px; overflow-wrap: anywhere; }
.archive-facts dt { color: var(--quiet); font-size: var(--font-size-meta); }
.archive-facts dd { margin: 0; font-variant-numeric: tabular-nums; }
</style>
