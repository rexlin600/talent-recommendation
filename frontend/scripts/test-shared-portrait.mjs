import assert from 'node:assert/strict'
import test from 'node:test'
import { jobPortraitDimension, portraitFieldLabel, sharedPortraitDimensions, sharedRiskDimension } from '../src/domain/sharedPortrait.ts'

test('display groups use canonical facets, not the legacy job API dimension names', () => {
  const expected = {
    'education': 'BASIC.EDU_LEVEL', 'intent': 'INTENT.CITY', 'industry_company': 'INDUSTRY.CUSTOMER',
    'position_function': 'ROLE.RESPONSIBILITY', 'experience': 'EXP.PROJECT',
    'credential_language': 'CRED.LANGUAGE', 'skill_method': 'SKILL.TOOL',
  }
  assert.deepEqual(sharedPortraitDimensions.map(x => x.key), Object.keys(expected))
  assert.deepEqual([...sharedPortraitDimensions, sharedRiskDimension].map(x => x.title), [
    '教育经历', '求职意向', '行业与企业', '岗位与职能', '经历与项目', '证书与语言', '技能与方法', '风险提示',
  ])
  for (const [dimension, facetCode] of Object.entries(expected))
    assert.equal(jobPortraitDimension({kind: 'other', facetCode}), dimension)
  assert.equal(jobPortraitDimension({kind: 'risk', facetCode: 'RISK.DATE_CONFLICT'}), sharedRiskDimension.key)
  assert.equal(jobPortraitDimension({kind: 'other', facetCode: 'MISC.NOTE'}), 'other')
  assert.equal(jobPortraitDimension({kind: 'project'}), 'experience')
  assert.equal(jobPortraitDimension({kind: 'work_years', facetCode: 'BASIC.WORK_MONTHS'}), 'experience')
  assert.equal(jobPortraitDimension({kind: 'current_location', facetCode: 'BASIC.LOCATION'}), 'intent')
})

test('field labels are concise and presentation does not mutate the requirement value', () => {
  const row = {kind: 'education', facetCode: 'BASIC.EDU_LEVEL', facetName: '学历', label: '大专及以上'}
  assert.equal(portraitFieldLabel(row), '学历')
  assert.equal(row.label, '大专及以上')
  assert.equal(portraitFieldLabel({kind: 'major', facetCode: 'BASIC.EDU_MAJOR'}), '专业')
})
