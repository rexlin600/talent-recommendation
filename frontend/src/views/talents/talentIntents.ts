import type { ResumeDetail } from '../../api/resumes'
import { talentJobSearchLabel, type TalentDetail, type TalentPortrait } from '../../api/talents'
import { intentPreferenceLabel, resumeNoticeLabel, type ResumeReadRow } from '../resumes/resumePresentation'
import { salaryLabel } from './talentPresentation'
import { primaryResumeIndex } from './talentResumeSources'

function intentSalary(values: Record<string, string>) {
  if (values.salary_text) return values.salary_text
  const [low, high] = [values.salary_min, values.salary_max].map(value => value?.replace(/\.0+$/, ''))
  if (!low && !high) return ''
  const range = !low ? `至多 ${high}` : !high ? `至少 ${low}` : low === high ? low : `${low}–${high}`
  return [range, values.salary_currency, values.salary_period].filter(Boolean).join(' ')
}

type Field = [key: string, value: string | null | undefined, unmatched?: boolean]

function readIntent(
  entries: Field[],
  index: number,
  primaryIntent?: boolean,
  recordIndex?: number,
): ResumeReadRow {
  return {
    period: '',
    intentIndex: index,
    primaryIntent,
    recordIndex,
    fields: entries.flatMap(([key, value, unmatched]) =>
      value
        ? [
            {
              key,
              value,
              unmatched,
              path: `portrait.intent.${index}.${key}`,
              label: '',
              long: false,
            },
          ]
        : [],
    ),
  }
}

export function talentIntentRows(
  detail: TalentDetail,
  portrait?: TalentPortrait,
  resume?: ResumeDetail,
): ResumeReadRow[] {
  const intents = portrait?.dimensions?.find(item => item.key === 'intent')?.items ?? []
  const status = detail.jobSearchStatus == null ? null : talentJobSearchLabel(detail.jobSearchStatus)
  const archived = resume?.profile?.intents
  const applicationHeaders = resume?.applicationHeaderIntentIndexes ?? []
  if ((!intents.length || applicationHeaders.length) && archived?.length) {
    const labels = resume?.dictionaryLabels
    const workTypes = ['', '全职', '兼职', '实习', '不限']
    const visible = archived
      .map((record, recordIndex) => ({ record, recordIndex }))
      .filter(({ recordIndex }) => !applicationHeaders.includes(recordIndex))
    return visible
      .sort((a, b) => Number(b.record.isPrimary) - Number(a.record.isPrimary))
      .map(({ record, recordIndex }, index) =>
        readIntent(
          [
            [
              'expectedTitle',
              (record.expectedPositionConceptCode &&
                labels?.position?.[record.expectedPositionConceptCode]) ||
                record.expectedTitle,
            ],
            [
              'expectedCity',
              (record.expectedCityCode && labels?.regionPath?.[record.expectedCityCode]) ||
                record.expectedCityRaw ||
                record.expectedCity,
            ],
            [
              'expectedIndustry',
              (record.expectedIndustryConceptCode &&
                labels?.industry?.[record.expectedIndustryConceptCode]) ||
                record.expectedIndustry,
            ],
            [
              'expectedFunction',
              (record.expectedFunctionConceptCode &&
                labels?.function?.[record.expectedFunctionConceptCode]) ||
                record.expectedFunction,
            ],
            ['expectedJobType', workTypes[record.expectedJobType ?? 0]],
            ['salaryText', salaryLabel(record)],
            ['noticePeriodDays', resumeNoticeLabel(record.noticePeriodDays)],
            ['availableOn', record.availableOn],
            ['preference', intentPreferenceLabel(record.preference)],
            ['jobSearchStatus', index === 0 ? status : null],
          ],
          index,
          record.isPrimary,
          recordIndex,
        ),
      )
      .filter(row => row.fields.length)
  }
  const rows = intents.length
    ? intents.map((intent, index) => {
        const values = Object.fromEntries((intent.fields ?? []).map(field => [field.key, field.value]))
        const title = ['主求职意向', '求职意向'].includes(intent.label) ? values.expected_title : intent.label
        return readIntent(
          [
            [
              'expectedTitle',
              title,
              Boolean(values.expected_title && !values.expected_position_concept_code),
            ],
            ['expectedCity', values.expected_city],
            ['expectedIndustry', values.expected_industry],
            ['expectedFunction', values.expected_function],
            ['expectedJobType', values.expected_job_type],
            ['salaryText', intentSalary(values)],
            ['noticePeriodDays', resumeNoticeLabel(values.notice_period_days)],
            ['availableOn', values.available_on],
            ['preference', intentPreferenceLabel(values.preference)],
            ['jobSearchStatus', index === 0 ? status : null],
          ],
          index,
          ['1', 'true', '是'].includes(values.is_primary?.toLowerCase() ?? '') ||
            intent.label === '主求职意向',
          primaryResumeIndex(resume, 'intents', intent.evidence),
        )
      })
    : [
        readIntent(
          [
            ['expectedTitle', detail.expectedTitle],
            ['expectedCity', detail.expectedCity],
            ['salaryText', salaryLabel(detail)],
            ['noticePeriodDays', resumeNoticeLabel(detail.noticePeriodDays)],
            ['jobSearchStatus', status],
          ],
          0,
        ),
      ]
  return rows.filter(row => row.fields.length)
}
