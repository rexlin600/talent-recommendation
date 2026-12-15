import assert from 'node:assert/strict'
import test from 'node:test'
import { fixedFieldsForTier, relatedTarget, targetPreview } from '../src/domain/jobRequirementTiers.ts'
import {
  jobPortraitDimension,
  portraitFieldLabel,
  sharedPortraitDimensions,
  sharedRiskDimension,
} from '../src/domain/sharedPortrait.ts'

test('display groups use canonical facets, not the legacy job API dimension names', () => {
  const expected = {
    education: 'BASIC.EDU_LEVEL',
    intent: 'INTENT.CITY',
    industry_company: 'INDUSTRY.CUSTOMER',
    position_function: 'ROLE.RESPONSIBILITY',
    experience: 'EXP.PROJECT',
    credential_language: 'CRED.LANGUAGE',
    skill_method: 'SKILL.TOOL',
  }
  assert.deepEqual(
    sharedPortraitDimensions.map(x => x.key),
    Object.keys(expected),
  )
  assert.deepEqual(
    [...sharedPortraitDimensions, sharedRiskDimension].map(x => x.title),
    [
      '教育经历',
      '求职意向',
      '行业与企业',
      '岗位与职能',
      '经历与项目',
      '证书与语言',
      '技能与方法',
      '风险提示',
    ],
  )
  for (const [dimension, facetCode] of Object.entries(expected))
    assert.equal(jobPortraitDimension({ kind: 'other', facetCode }), dimension)
  assert.equal(
    jobPortraitDimension({ kind: 'risk', facetCode: 'RISK.DATE_CONFLICT' }),
    sharedRiskDimension.key,
  )
  assert.equal(jobPortraitDimension({ kind: 'other', facetCode: 'MISC.NOTE' }), 'other')
  assert.equal(jobPortraitDimension({ kind: 'project' }), 'experience')
  assert.equal(jobPortraitDimension({ kind: 'work_years', facetCode: 'BASIC.WORK_MONTHS' }), 'experience')
  assert.equal(jobPortraitDimension({ kind: 'current_location', facetCode: 'BASIC.LOCATION' }), 'intent')
})

test('field labels are concise and presentation does not mutate the requirement value', () => {
  const row = { kind: 'education', facetCode: 'BASIC.EDU_LEVEL', facetName: '学历', label: '大专及以上' }
  assert.equal(portraitFieldLabel(row), '学历')
  assert.equal(row.label, '大专及以上')
  assert.equal(portraitFieldLabel({ kind: 'major', facetCode: 'BASIC.EDU_MAJOR' }), '专业')
})

test('a fixed field with only a preference stays unrestricted in the hard tier', () => {
  const fields = [
    {
      kind: 'education',
      entries: [{ requirementId: '7', tier: 'preferred', use: 'ranking', label: '本科优先' }],
    },
  ]
  const hard = fixedFieldsForTier(fields, 'hard')
  assert.deepEqual(
    hard.map(row => row.label),
    ['性别', '学历', '年龄', '工作年限', '期望城市 / 所在地'],
  )
  assert.ok(hard.every(row => !row.entries.length))
  assert.deepEqual(
    fixedFieldsForTier(fields, 'preferred').map(row => row.entries[0].label),
    ['本科优先'],
  )
  assert.deepEqual(fixedFieldsForTier([], 'hard'), [])
})

test('a city preference stays separate from the combined hard city condition', () => {
  const fields = [
    {
      kind: 'current_location',
      entries: [
        {
          requirementId: '8',
          tier: 'hard',
          use: 'qualification',
          label: 'Paris, France 或 Montréal, Canada',
        },
      ],
    },
    {
      kind: 'expected_city',
      entries: [{ requirementId: '9', tier: 'preferred', use: 'ranking', label: '上海市' }],
    },
  ]
  const hard = fixedFieldsForTier(fields, 'hard')
  assert.deepEqual(
    hard.map(row => row.label),
    ['性别', '学历', '年龄', '工作年限', '期望城市 / 所在地'],
  )
  assert.deepEqual(hard[4].entries, fields[0].entries)
  assert.deepEqual(
    fixedFieldsForTier(fields, 'preferred').map(row => row.entries),
    [fields[1].entries],
  )
  assert.deepEqual(fixedFieldsForTier(fields, 'bonus'), [])
})

test('shared city hard requirements are shown once and independent entries survive', () => {
  const shared = { requirementId: '8', tier: 'hard', use: 'qualification', label: '上海市' }
  const extra = { ...shared, requirementId: '9', label: '杭州市' }
  const fields = [
    { kind: 'expected_city', entries: [shared, extra] },
    { kind: 'current_location', entries: [shared] },
  ]
  const hard = fixedFieldsForTier(fields, 'hard')
  assert.deepEqual(
    hard.flatMap(row => row.entries),
    [shared, extra],
  )
  assert.equal(hard.at(-1).label, '期望城市 / 所在地')
})

test('older portraits show unrestricted cities and only explicit travel in its own tier', () => {
  const fields = [
    { kind: 'current_location', entries: [] },
    { kind: 'travel', entries: [] },
  ]
  const hard = fixedFieldsForTier(fields, 'hard')
  assert.equal(hard.at(-1).label, '期望城市 / 所在地')
  assert.deepEqual(
    hard.flatMap(row => row.entries),
    [],
  )
  const travel = { requirementId: '9', tier: 'preferred', use: 'ranking', label: '接受出差' }
  fields[1].entries.push(travel)
  assert.deepEqual(fixedFieldsForTier(fields, 'hard'), hard)
  assert.deepEqual(
    fixedFieldsForTier(fields, 'preferred').map(row => row.entries),
    [[travel]],
  )
  fields[1].entries = [{ ...travel, tier: 'hard', use: 'qualification' }]
  const required = fixedFieldsForTier(fields, 'hard')
  assert.deepEqual(required.slice(0, -1), hard)
  assert.equal(required.at(-1).label, '出差')
  assert.deepEqual(required.at(-1).entries, fields[1].entries)
})

test('a cross-field OR requirement has one owner and retains both alternatives', () => {
  const combined = {
    requirementId: '18',
    tier: 'hard',
    use: 'qualification',
    label: '本科 或 至少三年工作经验',
  }
  const fields = [
    { kind: 'work_years', entries: [combined] },
    { kind: 'education', entries: [combined] },
  ]
  const rows = fixedFieldsForTier(fields, 'hard')
  assert.deepEqual(
    rows.flatMap(row => row.entries),
    [combined],
  )
  assert.deepEqual(rows.find(row => row.kind === 'work_years').sharedWith, ['education'])
})

test('occupational preview preserves broader search directions alongside scoped requirements', () => {
  const target = {
    positions: [{ label: '销售' }, { label: '渠道销售' }],
    industries: [{ label: '快消品' }],
    workContent: [{ label: '拓展客户' }],
  }
  const remaining = relatedTarget(target, ['必须有快消品经验', '3 年渠道销售经验'])
  assert.deepEqual(remaining.positions, target.positions)
  assert.deepEqual(remaining.industries, [])
  assert.equal(targetPreview(remaining), '销售、拓展客户')
  const combined = relatedTarget(target, ['销售任职 或 快消品行业经历'])
  assert.equal(targetPreview(combined), '渠道销售、拓展客户')
  const scoped = relatedTarget(target, ['至少一年销售任职 或 快消品行业经历'])
  assert.deepEqual(scoped.industries, target.industries)
})
