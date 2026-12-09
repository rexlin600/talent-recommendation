import assert from 'node:assert/strict'
import test from 'node:test'
import { recommendationTarget, matchesProject, projectOutsideList, recordWindowFeedback, windowFailure } from '../src/views/recommendations/projectSelection.ts'
import { hardChecks, matchedCount, rankingAdvantage, questionFor, recommendationListMode, reviewShortfall, verifiedRankingUnits } from '../src/views/recommendations/reviewPresentation.ts'

test('safe project and historical links keep full BIGINT precision', () => {
  const id = '9007199254740993123'
  assert.deepEqual(recommendationTarget(undefined, undefined, undefined), { type: 'none' })
  assert.deepEqual(recommendationTarget(id, undefined, undefined), { type: 'project', id })
  assert.deepEqual(recommendationTarget(id, '50', 'true'), { type: 'window', id: '50', expectedJob: id, historical: true })
})
test('bad links never silently fall back to the first project', () => {
  for (const args of [['0'], [['1', '2']], [''], [null], [undefined, '1.1'], ['2', undefined, 'true'], ['2', '4', 'yes']]) {
    assert.equal(recommendationTarget(...args).type, 'invalid')
  }
})
test('a window for another project cannot populate either current or archived links', () => {
  for (const flag of ['true', 'false', undefined]) {
    const target = recommendationTarget('1', '9', flag)
    assert.equal(target.type, 'window')
    assert.equal(matchesProject('2', target.expectedJob), false)
    assert.equal(matchesProject('1', target.expectedJob), true)
  }
  assert.equal(matchesProject('1', undefined), true)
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
  recordWindowFeedback(current, false, 'A', '5', feedback)
  recordWindowFeedback(current, true, 'B', '5', feedback)
  assert.deepEqual(current.items[0].feedback, [])
  recordWindowFeedback(current, false, 'B', '5', feedback)
  recordWindowFeedback(current, false, 'B', '5', feedback)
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

test('only unknown or partially supported hard conditions need a qualification follow-up', () => {
  for (const state of ['unknown', 'partial', 'gap', 'supported']) {
    assert.equal(reviewShortfall({ required: false, state }), false)
  }
  assert.equal(reviewShortfall({ required: true, state: 'unknown' }), true)
  assert.equal(reviewShortfall({ required: true, state: 'partial' }), true)
  assert.equal(reviewShortfall({ required: true, state: 'gap' }), false)
  assert.equal(questionFor({ requirement: '值班', reviewQuestion: '是否能值周末班？' }), '是否能值周末班？')
  assert.match(questionFor({ requirement: '工作年限' }), /工作年限/)
})

test('missing legacy ranking detail is distinct from zero verified ranking hits', () => {
  assert.equal(matchedCount(undefined), null)
  assert.equal(matchedCount([]), null)
  assert.equal(matchedCount([0, 0, 0]), 0)
  assert.equal(matchedCount([1, 2, 0]), 3)
})

test('only reliable scope metadata distinguishes browse-only and rank-only results', () => {
  assert.equal(recommendationListMode(false, false, false), 'browse')
  assert.equal(recommendationListMode(false, true, false), 'rank-only')
  assert.equal(recommendationListMode(false, true, true), 'recommendation')
  assert.equal(recommendationListMode(false, undefined, null), 'recommendation')
  assert.equal(recommendationListMode(true, false, false), 'historical')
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
