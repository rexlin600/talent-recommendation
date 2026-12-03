import { talentJobSearchLabel, type TalentDetail, type TalentPortrait } from '../../api/talents'
import type { ResumeReadRow } from '../resumes/resumePresentation'
import { salaryLabel } from './talentPresentation'

function intentSalary(values: Record<string, string>) {
  if (values.salary_text) return values.salary_text
  const [low, high] = [values.salary_min, values.salary_max].map(value => value?.replace(/\.0+$/, ''))
  if (!low && !high) return ''
  const range = !low ? `至多 ${high}` : !high ? `至少 ${low}` : low === high ? low : `${low}–${high}`
  return [range, values.salary_currency, values.salary_period].filter(Boolean).join(' ')
}

function notice(days: string | number | null | undefined) {
  if (days == null) return ''
  return String(days) === '0' ? '随时' : `${days} 天`
}

type Field = [key: string, value: string | null | undefined, unmatched?: boolean]

function readIntent(entries: Field[], index: number): ResumeReadRow {
  return {
    period: '', fields: entries.flatMap(([key, value, unmatched]) => value ? [{
      key, value, unmatched, path: `portrait.intent.${index}.${key}`, label: '', long: false,
      wrap: key === 'expectedCity',
    }] : []),
  }
}

export function talentIntentRows(detail: TalentDetail, portrait?: TalentPortrait): ResumeReadRow[] {
  const intents = portrait?.dimensions?.find(item => item.key === 'intent')?.items ?? []
  const status = detail.jobSearchStatus ? talentJobSearchLabel(detail.jobSearchStatus) : null
  const rows = intents.length ? intents.map((intent, index) => {
    const values = Object.fromEntries((intent.fields ?? []).map(field => [field.key, field.value]))
    const title = ['主求职意向', '求职意向'].includes(intent.label) ? values.expected_title : intent.label
    return readIntent([
      ['expectedTitle', title, Boolean(values.expected_title && !values.expected_position_concept_code)],
      ['expectedCity', values.expected_city], ['expectedIndustry', values.expected_industry],
      ['expectedFunction', values.expected_function], ['expectedJobType', values.expected_job_type],
      ['salaryText', intentSalary(values)], ['noticePeriodDays', notice(values.notice_period_days)],
      ['jobSearchStatus', index === 0 ? status : null],
    ], index)
  }) : [readIntent([
    ['expectedTitle', detail.expectedTitle], ['expectedCity', detail.expectedCity], ['salaryText', salaryLabel(detail)],
    ['noticePeriodDays', notice(detail.noticePeriodDays)], ['jobSearchStatus', status],
  ], 0)]
  return rows.filter(row => row.fields.length)
}
