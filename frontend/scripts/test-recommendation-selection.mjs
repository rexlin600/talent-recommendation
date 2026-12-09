import assert from 'node:assert/strict'
import test from 'node:test'
import { recommendationTarget, projectOutsideList, recordWindowFeedback, windowFailure } from '../src/views/recommendations/projectSelection.ts'
import { hardChecks, matchedCount, rankingAdvantage, showRecommendedCandidate, verifiedRankingUnits } from '../src/views/recommendations/reviewPresentation.ts'

test('project links keep full BIGINT precision', () => {
  const id = '9007199254740993123'
  assert.deepEqual(recommendationTarget(undefined, undefined, undefined), { type: 'none' })
  assert.deepEqual(recommendationTarget(id, undefined, undefined), { type: 'project', id })
})
test('bad links never silently fall back to the first project', () => {
  for (const args of [['0'], [['1', '2']], [''], [null], [undefined, '1.1'], ['2', undefined, 'true'], ['2', '4', 'yes']]) {
    assert.equal(recommendationTarget(...args).type, 'invalid')
  }
})
test('retired snapshot and mixed links never load recommendation results', () => {
  for (const params of [[undefined, '9', 'true'], ['1', '9'], ['1', undefined, 'true'], ['1', '9', 'false']]) {
    assert.equal(recommendationTarget(...params).type, 'invalid')
  }
})
test('selection outside the searched or paginated project list is explicit', () => {
  assert.equal(projectOutsideList('9', [{id: '8'}], false, ''), true)
  assert.equal(projectOutsideList('9', [], false, ''), true)
  assert.equal(projectOutsideList('9', [{id: '9'}], false, ''), false)
  assert.equal(projectOutsideList('9', [], true, ''), false)
  assert.equal(projectOutsideList(undefined, [], false, ''), false)
  assert.equal(projectOutsideList('9', [], false, 'offline'), false)
})

test('late feedback for the same person in another project/window is not painted into this one', () => {
  const current = { id: 'B', items: [{ talentId: '5', feedback: [] }] }
  const feedback = { id: '101' }
  recordWindowFeedback(current, 'A', '5', feedback)
  recordWindowFeedback(current, 'B', '6', feedback)
  assert.deepEqual(current.items[0].feedback, [])
  recordWindowFeedback(current, 'B', '5', feedback)
  recordWindowFeedback(current, 'B', '5', feedback)
  assert.deepEqual(current.items[0].feedback, [feedback])
})

test('confirmed missing/stale windows invalidate, but transient poll errors keep current results', () => {
  for (const status of [404, 409]) {
    assert.equal(windowFailure(status, true), 'invalidate')
    assert.equal(windowFailure(status, false), 'invalidate')
  }
  for (const status of [undefined, 0, 429, 500, 503]) {
    assert.equal(windowFailure(status, true), 'retain')
    assert.equal(windowFailure(status, false), 'report')
  }
})

test('missing legacy ranking detail is distinct from zero verified ranking hits', () => {
  assert.equal(matchedCount(undefined), null)
  assert.equal(matchedCount([]), null)
  assert.equal(matchedCount([0, 0, 0]), 0)
  assert.equal(matchedCount([1, 2, 0]), 3)
})

test('relative ranking explains the deciding rule and never credits a tie or missing data', () => {
  const candidate = (preferredHits, tagHits, intentStatus = 'unknown') => ({ preferredHits, tagHits, intentStatus })
  const leader = candidate([1, 0, 0], [0, 1, 0])
  assert.deepEqual(rankingAdvantage(leader, candidate([1, 0, 0], [0, 0, 0], 'aligned')),
    { tier: 'tag', priority: 2, text: '多命中 1 项常规级加分项' })
  assert.equal(rankingAdvantage(leader, candidate([0, 0, 1], [9, 9, 9]))?.tier, 'preferred')
  assert.equal(rankingAdvantage(leader, { ...leader, intentStatus: 'different' })?.tier, 'intent')
  assert.equal(rankingAdvantage(leader, leader), null)
  assert.equal(rankingAdvantage(leader, candidate([], [0, 0, 0])), null)
})

test('recommendation cards require explicit proof for every hard qualification', () => {
  const passed = { required: true, state: 'supported', evidence: [{}] }
  assert.equal(hardChecks([]).qualified, false)
  assert.equal(hardChecks([passed]).qualified, true)
  for (const state of ['gap', 'unknown', 'partial']) {
    assert.equal(hardChecks([passed, { ...passed, state }]).qualified, false)
  }
  assert.equal(hardChecks([passed, { ...passed, evidence: [] }]).qualified, false)
  assert.equal(hardChecks([passed, { required: false, state: 'unknown', evidence: [] }]).qualified, true)
})

test('a verified same-experience group is one ranking unit; unrelated same-text conditions stay distinct', () => {
  const rule = { tier: 'preferred', required: false, state: 'supported', evidence: [{}], priority: 2 }
  const group = { ...rule, experienceGroup: 'inventory', requirementId: '1', requirement: '库存盘点' }
  const companion = { ...group, priority: 3, requirementId: '2', requirement: '货架数据维护' }
  const independent = { ...rule, requirementId: '3', requirement: '库存盘点' }
  const manual = { ...rule, requirementId: '4', use: 'review' }
  const units = verifiedRankingUnits([group, companion, independent, manual], 'preferred')
  assert.deepEqual(units, [
    { key: 'group:inventory', label: '库存盘点 + 货架数据维护（同段经历，计 1 项）', priority: 3 },
    { key: 'rule:3', label: '库存盘点', priority: 2 },
  ])
  assert.deepEqual(verifiedRankingUnits([group, { ...companion, state: 'partial' }], 'preferred'), [])
})

test('occupation filters require proof from the configured hard or preferred condition, not incidental tags', async () => {
  const { hasOccupationalCondition } = await import('../src/views/recommendations/reviewPresentation.ts')
  const proof = [{ snippet: '本人负责门店排班' }]
  const preferred = { tier: 'preferred', useRank: true, state: 'supported', facetCode: 'ROLE.FUNCTION', evidence: proof }
  const review = { tier: 'preferred', use: 'review', state: 'supported', facetCode: 'INDUSTRY.EMPLOYER', evidence: proof }
  const tag = { tier: 'tag', state: 'supported', facetCode: 'INDUSTRY.EMPLOYER', evidence: proof }
  assert.equal(hasOccupationalCondition([preferred], 'role', true), true)
  assert.equal(hasOccupationalCondition([review, tag], 'industry', true), false)
  assert.equal(hasOccupationalCondition([{ ...preferred, state: 'unknown' }], 'role'), true)
  assert.equal(hasOccupationalCondition([{ ...preferred, state: 'unknown' }], 'role', true), false)
  const group = { required: true, state: 'supported', evidence: proof, terms: [
    { state: 'unknown', facetCode: 'INDUSTRY.EMPLOYER', evidence: [] },
    { state: 'supported', facetCode: 'ROLE.POSITION', evidence: proof },
  ] }
  assert.equal(hasOccupationalCondition([group], 'role', true), true)
  assert.equal(hasOccupationalCondition([group], 'industry', true), false)
})

test('published ranking-only recommendations never require soft hits, but unknown hard evidence remains hidden', () => {
  const rankOnly = { hasEffectiveCriteria: true, hasQualificationRules: false }
  const withGate = { ...rankOnly, hasQualificationRules: true }
  const noRules = { ...rankOnly, hasEffectiveCriteria: false }
  const miss = { required: false, tier: 'preferred', state: 'gap', evidence: [] }
  const hard = { required: true, state: 'supported', evidence: [{}] }
  assert.equal(showRecommendedCandidate([miss], rankOnly), true)
  assert.equal(showRecommendedCandidate([], noRules), false)
  assert.equal(showRecommendedCandidate([hard], noRules), false)
  assert.equal(showRecommendedCandidate([miss], withGate), false)
  assert.equal(showRecommendedCandidate([hard, miss], withGate), true)
  assert.equal(showRecommendedCandidate([{ ...hard, state: 'unknown' }], rankOnly), false)
  assert.equal(showRecommendedCandidate([miss], {}), false)
})
