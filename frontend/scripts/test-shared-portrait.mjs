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
  for (const [dimension, facetCode] of Object.entries(expected))
    assert.equal(jobPortraitDimension({kind: 'other', facetCode}), dimension)
  assert.equal(jobPortraitDimension({kind: 'risk', facetCode: 'RISK.DATE_CONFLICT'}), sharedRiskDimension.key)
  assert.equal(jobPortraitDimension({kind: 'other', facetCode: 'MISC.NOTE'}), 'other')
  assert.equal(jobPortraitDimension({kind: 'project'}), 'experience')
})

test('field labels are concise and presentation does not mutate the requirement value', () => {
  const row = {kind: 'education', facetCode: 'BASIC.EDU_LEVEL', facetName: '已取得学历', label: '大专及以上'}
  assert.equal(portraitFieldLabel(row), '学历')
  assert.equal(row.label, '大专及以上')
  assert.equal(portraitFieldLabel({kind: 'major', facetCode: 'BASIC.EDU_MAJOR'}), '专业')
})
