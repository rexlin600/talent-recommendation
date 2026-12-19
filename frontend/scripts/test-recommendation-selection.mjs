import assert from 'node:assert/strict'
import test from 'node:test'
import {
  funnelNotices,
  funnelStages,
  grouped,
  usable,
} from '../src/views/recommendations/parallelPresentation.ts'
import {
  failedRequirements,
  orderedCounts,
  prefilterReasons,
  qualificationReasons,
  recallReasons,
} from '../src/views/recommendations/funnelReasons.ts'
import {
  recommendationTarget,
  projectOutsideList,
  recordWindowFeedback,
  candidatePageNumber,
  candidatePageSize,
  validSelection,
} from '../src/views/recommendations/projectSelection.ts'
import {
  candidateReasons,
  conditionSummary,
  reasonExcerpts,
  hardChecks,
  matchedCount,
  semanticRecall,
  semanticSources,
  showRecommendedCandidate,
  verifiedRankingUnits,
} from '../src/views/recommendations/reviewPresentation.ts'

test('published funnel counts unique people once and shows incomplete results explicitly', () => {
  const rows = funnelStages({
    hits: 602,
    distinct: 307,
    qualified: 243,
    conflict: 62,
    insufficient: 2,
    allowedUnknown: 4,
    missingCore: 25,
    incomplete: 1,
    failed: 2,
    verified: 241,
    supportedCore: 215,
    unprovenCore: 26,
    reserve: 41,
    recommended: 200,
  })
  assert.deepEqual(
    rows.map(r => r.value),
    [307, 243, 241, 200],
  )
  assert.match(rows[0].note, /去除重复 295 次/)
  assert.match(rows[1].note, /条件冲突 62 人 · 资料不足 2 人 · 待核放行 4 人/)
  assert.match(rows[2].note, /职责有据 215 人 · 职责未得分 26 人 · 核实失败 2 人/)
  assert.match(rows[3].note, /41 人候补/)
  const empty = funnelStages({ hits: 0, distinct: 0, qualified: 0, decisionPass: 0, recommended: 0 })
  assert.equal(empty[3].note, '本次无人入选')
  assert.equal(
    empty.some(row => /NaN|undefined|全部通过/.test(row.note)),
    false,
  )
})

test('route details retain group counts and do not duplicate partial warnings', () => {
  const stats = {
    groups: [
      { id: 'B', distinct: 10 },
      { id: 'D', distinct: 1 },
    ],
    routes: [
      { id: 'B2', distinct: 8, status: 'completed' },
      { id: 'C2', distinct: 8, status: 'completed' },
      { id: 'D1', status: 'skipped' },
      { id: 'D2', status: 'partial', reason: '向量超时、材料缺失' },
    ],
    partialReasons: ['D2 · 向量超时', 'D2 · 材料缺失'],
  }
  const groups = grouped(stats)
  assert.equal(groups[0].group.distinct, 10)
  assert.deepEqual(
    groups.map(g => g.routes.map(r => r.id)),
    [
      ['B2', 'C2'],
      ['D1', 'D2'],
    ],
  )
  assert.deepEqual(stats.routes.map(usable), [true, true, false, true])
  assert.deepEqual(funnelNotices(stats), stats.partialReasons)
  assert.deepEqual(funnelNotices({ ...stats, partialReasons: [] }), ['D2 · 向量超时、材料缺失'])
})

test('funnel keeps the first-failure attribution order when switching to individual counts', () => {
  const hard = prefilterReasons({
    prefilterReasons: [
      { label: '学历', firstCount: 3, count: 3 },
      { label: '工作年限', firstCount: 0, count: 1 },
      { label: '工作城市', firstCount: 9, count: 12 },
    ],
  })
  assert.deepEqual(
    hard.grouped.map(r => r.label),
    ['学历', '工作年限', '工作城市'],
  )
  assert.deepEqual(
    hard.individual.map(r => r.label),
    hard.grouped.map(r => r.label),
  )
  assert.deepEqual(
    hard.grouped.map(r => r.people),
    [3, 0, 9],
  )
  assert.deepEqual(
    hard.individual.map(r => r.people),
    [3, 1, 12],
  )
})

test('missing signals sort by how many are missing, then position, industry and work content', () => {
  const missedSignals = {
    'position+industry': 1,
    'position+work_content': 31,
    position: 14,
    none: 1,
    'position+industry+work_content': 10,
    industry: 4,
    'industry+work_content': 5,
    work_content: 1,
  }
  const recall = recallReasons({ missedSignals })
  assert.deepEqual(
    recall.grouped.map(r => r.label),
    [
      '三类索引线索均无',
      '岗位、行业均无索引线索',
      '岗位、工作内容均无索引线索',
      '行业、工作内容均无索引线索',
      '仅岗位无索引线索',
      '仅行业无索引线索',
      '仅工作内容无索引线索',
      '三类索引线索均有',
    ],
  )
  assert.deepEqual(
    recall.individual.map(r => r.label),
    ['岗位无索引线索', '行业无索引线索', '工作内容无索引线索', '三类索引线索均有'],
  )
  assert.match(recall.note, /通过硬条件预筛.*尚未进入资格核验/)
  assert.match(recall.note, /不代表简历没写.*不代表是否符合本岗/)
  assert.match(recall.individualNote, /人数不能相加/)
  const reversed = Object.fromEntries(Object.entries(missedSignals).reverse())
  assert.deepEqual(recallReasons({ missedSignals: reversed }), recall)
})

test('qualification lists required criteria in job order and occupational sources before supplements', () => {
  assert.deepEqual(orderedCounts({ 成都: 39, 本科: 1, 其他: 3 }, ['本科', '成都']), [
    ['本科', 1],
    ['成都', 39],
    ['其他', 3],
  ])
  const checks = qualificationReasons({
    occupationRejected: 16,
    occupationSources: {
      vector: 10,
      'lexical+skill': 1,
      industry: 1,
      position: 1,
      fallback: 1,
      'position+industry': 2,
    },
    occupationChannels: { vector: 10, skill: 1, lexical: 1, industry: 3, position: 3 },
  })
  assert.deepEqual(
    checks.grouped.map(r => r.label),
    ['岗位', '行业与业务', '岗位和行业与业务', '仅语义', '关键词和标准技能', '兜底核验'],
  )
  assert.deepEqual(
    checks.individual.map(r => r.label),
    ['岗位', '行业与业务', '关键词', '标准技能', '语义', '兜底核验'],
  )
})

test('city verdicts distinguish missing evidence, known conflicts and older undifferentiated counts', () => {
  const failure = details =>
    failedRequirements(
      {
        hardReasons: { 成都: 3 },
        hardReasonDetails: { 成都: details },
      },
      [],
    )[0]
  assert.equal(failure({ city_both_mismatch: 3 }).label, '不符合城市要求「成都」')
  assert.equal(failure({ city_intent_unknown: 3 }).label, '无法确认符合城市要求「成都」')
  const mixed = failure({ city_both_unknown: 2, city_both_mismatch: 1 })
  assert.equal(mixed.label, '未通过城市要求「成都」')
  assert.deepEqual(mixed.details, [
    { label: '所在地和期望城市均不符', people: 1 },
    { label: '所在地和期望城市均未知', people: 2 },
  ])
  assert.equal(failure(undefined).label, '未通过条件「成都」')
  assert.deepEqual(failure({ city_both_mismatch: 2 }).details, [])
})

test('semantic recall differentiates partial service from successful empty results', () => {
  const stats = { vectorBackend: 'milvus', vectorQueries: 4, vectorSucceeded: 2, vectorStatus: 'partial' }
  assert.match(
    semanticRecall({ ...stats, vectorStatus: 'ok', vectorQueries: 1, vectorSucceeded: 1 }).detail,
    /整岗查询成功/,
  )
  assert.match(semanticRecall(stats).detail, /Milvus.*4 个片段中 2 个查询成功/)
  assert.match(semanticRecall(stats).warning, /可能不全/)
  assert.match(semanticRecall({ ...stats, vectorStaleCount: 2 }).detail, /2 位人才的旧版语义匹配/)
  assert.match(semanticRecall({ ...stats, vectorStop: 'deadline' }).detail, /查询超时/)
  const delayed = semanticRecall({
    ...stats,
    vectorSucceeded: 4,
    vectorExpansions: 2,
    vectorStop: 'deadline',
  })
  assert.match(delayed.detail, /首轮查询已完成.*扩展查询超时/)
  assert.match(delayed.warning, /保留首轮/)
  assert.match(
    semanticRecall({ ...stats, vectorStatus: 'unavailable', vectorSucceeded: 0 }).warning,
    /仅展示其他渠道/,
  )
  for (const vectorStatus of ['ok', 'empty', 'no_query', 'disabled', 'skipped']) {
    assert.equal(semanticRecall({ ...stats, vectorStatus }).warning, undefined)
  }
  assert.match(semanticRecall({ ...stats, vectorStatus: 'skipped' }).detail, /已跳过本次召回/)
  assert.match(semanticRecall({ ...stats, vectorStatus: 'empty' }).detail, /未召回/)
})

test('semantic recall uses the response provider without exposing unknown identifiers', () => {
  assert.match(semanticRecall({ vectorBackend: 'milvus', vectorStatus: 'ok' }).detail, /Milvus/)
  assert.doesNotMatch(
    semanticRecall({ vectorBackend: 'private-endpoint', vectorStatus: 'ok' }).detail,
    /private-endpoint|Milvus/,
  )
  assert.equal(semanticRecall({ vectorCount: 0 }), undefined)
  assert.equal(semanticRecall(null), undefined)
})

test('semantic retrieval shows strongest real pair per type without trace identifiers', () => {
  const pair = { jobSegmentId: 'j-trace', talentSegmentId: 't-trace', vectorType: 'work', score: 0.81 }
  const shown = semanticSources([pair, { ...pair, score: 0.79 }, { ...pair, vectorType: 'project' }])
  assert.equal(shown.labels, '工作经历、项目经历')
  assert.match(shown.detail, /工作经历 0.810/)
  assert.doesNotMatch(shown.detail, /0.790|j-trace|t-trace/)
  assert.equal(semanticSources([{ ...pair, jobSegmentId: '' }]), undefined)
  assert.equal(semanticSources(undefined), undefined)
})

test('project links keep full BIGINT precision', () => {
  const id = '9007199254740993123'
  assert.deepEqual(recommendationTarget(undefined, undefined, undefined), { type: 'none' })
  assert.deepEqual(recommendationTarget(id, undefined, undefined), { type: 'project', id })
})
test('one selection has the requested project and its live page or no page while pending', () => {
  const project = { id: '9007199254740993123', ready: true }
  const page = { jobId: project.id, archived: false }
  assert(validSelection(project.id, project, page))
  assert(!validSelection(project.id, project, null))
  assert(!validSelection(project.id, project, { ...page, archived: true }))
  assert(!validSelection(project.id, project, { ...page, jobId: '9007199254740993124' }))
  assert(!validSelection('8', project, page))
  assert(validSelection(project.id, { ...project, ready: false }, null))
  assert(!validSelection(project.id, { ...project, ready: false }, page))
})
test('bad links never silently fall back to the first project', () => {
  for (const args of [
    ['0'],
    [['1', '2']],
    [''],
    [null],
    [undefined, '1.1'],
    ['2', undefined, 'true'],
    ['2', '4', 'yes'],
  ]) {
    assert.equal(recommendationTarget(...args).type, 'invalid')
  }
})
test('retired snapshot and mixed links never load recommendation results', () => {
  for (const params of [
    [undefined, '9', 'true'],
    ['1', '9'],
    ['1', undefined, 'true'],
    ['1', '9', 'false'],
  ]) {
    assert.equal(recommendationTarget(...params).type, 'invalid')
  }
})
test('selection outside the searched or paginated project list is explicit', () => {
  assert.equal(projectOutsideList('9', [{ id: '8' }], false, ''), true)
  assert.equal(projectOutsideList('9', [], false, ''), true)
  assert.equal(projectOutsideList('9', [{ id: '9' }], false, ''), false)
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

test('the live 200-person window has 20 pages of 10 and handles invalid links', () => {
  assert.equal(candidatePageSize, 10)
  for (const input of [undefined, '', '0', '-1', '1.5', ['2']]) assert.equal(candidatePageNumber(input), 1)
  assert.equal(candidatePageNumber('2'), 2)
  assert.equal(candidatePageNumber('20'), 20)
  assert.equal(candidatePageNumber('99999999'), 20)
})

test('missing legacy ranking detail is distinct from zero verified ranking hits', () => {
  assert.equal(matchedCount(undefined), null)
  assert.equal(matchedCount([]), null)
  assert.equal(matchedCount([0, 0, 0]), 0)
  assert.equal(matchedCount([1, 2, 0]), 3)
})

test('visible tier totals count ranking groups once and keep unknown and declaration-only items out of hits', () => {
  const hard = { required: true, tier: 'hard', state: 'supported', evidence: [{ snippet: '本科' }] }
  const ranked = { ...hard, required: false, tier: 'preferred', useRank: true, experienceGroup: 'g' }
  const missing = { ...ranked, state: 'partial', evidence: [] }
  const bonus = { ...ranked, tier: 'tag' }
  const requirements = [
    hard,
    ranked,
    missing,
    { ...ranked, experienceGroup: null },
    bonus,
    { ...ranked, use: 'review', experienceGroup: 'review' },
    { ...bonus, use: 'opportunity', experienceGroup: 'opportunity' },
    { ...bonus, useRank: false, experienceGroup: 'manual' },
  ]
  assert.deepEqual(conditionSummary({ requirements }), {
    hard: { count: 1, total: 1, unknown: [] },
    preferred: { count: 1, total: 2 },
    bonus: { count: 1, total: 1 },
  })
  assert.deepEqual(conditionSummary({ requirements: [], tagHits: [0, 0, 1] }, { bonus: ['A', 'B'] }).bonus, {
    count: 1,
    total: 2,
  })
})

test('career excerpts keep each position with its original record, without repeating the same quote', () => {
  const proof = {
    resumeId: '3',
    revision: 1,
    sourceType: 'resume_work_experience',
    recordId: '15',
    snippet: '3.定期拜访客户',
  }
  const position = { target: '销售', matched: '销售顾问', evidence: { ...proof, snippet: '销售顾问' } }
  const reasons = [
    { kind: 'position', label: '销售顾问', entries: [position] },
    {
      kind: 'work_content',
      label: '客户拜访',
      entries: [
        { evidence: proof },
        { evidence: proof },
        { evidence: { ...proof, recordId: '16' }, experienceLabel: '客户经理' },
        { evidence: { ...proof, snippet: '续签合同' } },
      ],
    },
  ]
  assert.deepEqual(
    reasonExcerpts(reasons).map(({ experience, lines }) => [experience, lines]),
    [
      ['销售顾问', ['定期拜访客户', '续签合同']],
      ['客户经理', ['定期拜访客户']],
    ],
  )
})

test('duplicate age and tenure clauses count once per field while retaining every bound', () => {
  const passed = { required: true, state: 'supported', evidence: [{ snippet: '简历原文' }] }
  const age = { ...passed, facetCode: 'BASIC.AGE' }
  const years = { ...passed, facetCode: 'BASIC.WORK_MONTHS' }
  const requirements = [age, { ...age }, years, { ...years }]
  assert.deepEqual(conditionSummary({ requirements }).hard, { count: 2, total: 2, unknown: [] })
  requirements[1] = { ...age, allowUnknown: true, state: 'unknown', evidence: [] }
  assert.deepEqual(conditionSummary({ requirements }).hard, { count: 1, total: 2, unknown: ['年龄'] })
  requirements[3] = { ...years, state: 'gap', evidence: [] }
  assert.equal(hardChecks(requirements).qualified, false)
  assert.equal(conditionSummary({ requirements }).hard.count, 0)
})

test('legacy results with unknown excluded stages stay eligible without contributing to hits', () => {
  const rules = ['不接受实习生', '不接受应届生'].map(requirement => ({
    required: true,
    facetName: '求职阶段',
    requirement,
    state: 'unknown',
    allowUnknown: true,
    evidence: [],
  }))
  assert.equal(hardChecks(rules).qualified, true)
  assert.deepEqual(conditionSummary({ requirements: rules }).hard, {
    count: 0,
    total: 2,
    unknown: ['求职阶段'],
  })
  assert.equal(hardChecks([rules[0], { ...rules[1], state: 'gap' }]).qualified, false)
})

test('hard qualifications require proof unless the result allows an unknown value', () => {
  const passed = { required: true, state: 'supported', evidence: [{ snippet: '本科毕业' }] }
  assert.equal(hardChecks([]).qualified, false)
  assert.equal(hardChecks([passed]).qualified, true)
  for (const state of ['gap', 'unknown', 'partial']) {
    assert.equal(hardChecks([passed, { ...passed, state }]).qualified, false)
  }
  assert.equal(hardChecks([passed, { ...passed, evidence: [] }]).qualified, false)
  assert.equal(hardChecks([passed, { required: false, state: 'unknown', evidence: [] }]).qualified, true)
  const unknown = { required: true, allowUnknown: true, state: 'unknown', evidence: [] }
  const demographics = [
    { ...unknown, facetCode: 'BASIC.GENDER' },
    { ...unknown, facetCode: 'BASIC.AGE' },
  ]
  const requirements = [passed, ...demographics]
  assert.equal(hardChecks(requirements).qualified, true)
  assert.deepEqual(hardChecks(requirements).passed, [passed])
  assert.deepEqual(conditionSummary({ requirements }).hard, { count: 1, total: 3, unknown: ['性别', '年龄'] })
  for (const state of ['gap', 'partial', 'supported']) {
    assert.equal(hardChecks([passed, { ...demographics[0], state }]).qualified, false)
  }
})

test('legacy separate required rules cannot silently lose a result', () => {
  const item = { required: true, tier: 'hard', state: 'supported', evidence: [{ snippet: 'Paris, France' }] }
  const residence = { ...item, requirementId: '1', facetCode: 'BASIC.LOCATION' }
  const city = {
    ...item,
    requirementId: '2',
    facetCode: 'INTENT.CITY',
    evidence: [{ snippet: '期望城市为上海市' }],
  }
  const checks = {
    hasEffectiveCriteria: true,
    hasQualificationRules: true,
    criteria: { rules: [residence, city] },
  }
  const show = requirements =>
    showRecommendedCandidate(
      { requirements, occupationalMatches: [{ evidence: { snippet: 'Technical Sales' } }] },
      checks,
    )
  assert.equal(show([residence, city]), true)
  assert.equal(show([city]), false)
  assert.equal(show([residence, { ...city, state: 'unknown', evidence: [] }]), false)
  assert.equal(show([{ ...residence, state: 'gap' }, city]), false)
})

test('a verified same-experience group is one ranking unit; unrelated same-text conditions stay distinct', () => {
  const rule = {
    tier: 'preferred',
    required: false,
    state: 'supported',
    evidence: [{ snippet: '本科毕业' }],
    priority: 2,
  }
  const group = { ...rule, experienceGroup: 'inventory', requirementId: '1', requirement: '库存盘点' }
  const companion = { ...group, priority: 3, requirementId: '2', requirement: '货架数据维护' }
  const independent = { ...rule, requirementId: '3', requirement: '库存盘点' }
  const manual = { ...rule, requirementId: '4', use: 'review' }
  const units = verifiedRankingUnits([group, companion, independent, manual], 'preferred')
  assert.deepEqual(units, [
    {
      key: 'group:inventory',
      label: '库存盘点、货架数据维护',
      requirements: [group, companion],
      priority: 3,
    },
    { key: 'rule:3', label: '库存盘点', requirements: [independent], priority: 2 },
  ])
  assert.deepEqual(verifiedRankingUnits([group, { ...companion, state: 'partial' }], 'preferred'), [])
})

test('shared experience counts distinct occupational dimensions on the same resume revision and record', async () => {
  const { sharedExperienceDimensions } = await import('../src/views/recommendations/reviewPresentation.ts')
  const source = {
    resumeId: '1',
    revision: 2,
    sourceType: 'resume_work_experience',
    recordId: '31',
    snippet: '销售部',
  }
  const position = { dimension: 'position', evidence: source }
  const work = {
    dimension: 'work_content',
    evidence: { ...source, recordId: '32' },
    additionalMatches: [{ evidence: source }, { evidence: source }],
  }
  assert.equal(sharedExperienceDimensions([position, work]), 2)
  assert.equal(sharedExperienceDimensions([work]), 1)
  assert.equal(sharedExperienceDimensions([{ ...position, evidence: { ...source, snippet: '' } }]), 0)
  for (const different of [
    { recordId: '33' },
    { revision: 1 },
    { resumeId: '2' },
    { sourceType: 'resume_project_experience' },
    { sourceType: 'resume_intent' },
  ]) {
    assert.equal(
      sharedExperienceDimensions([
        position,
        { dimension: 'industry', evidence: { ...source, ...different } },
      ]),
      1,
    )
  }
})

test('related candidates need a result for every hard condition, with a specific exception for allowed unknowns', () => {
  const rankOnly = { hasEffectiveCriteria: true, hasQualificationRules: false }
  const withGate = { ...rankOnly, hasQualificationRules: true }
  const noRules = { ...rankOnly, hasEffectiveCriteria: false }
  const miss = { required: false, tier: 'preferred', state: 'gap', evidence: [] }
  const hard = {
    required: true,
    requirementId: '12',
    state: 'supported',
    evidence: [{ snippet: '本科毕业' }],
  }
  const match = { dimension: 'position', evidence: { snippet: '销售主管' } }
  const related = requirements => ({ requirements, occupationalMatches: [match] })
  assert.equal(showRecommendedCandidate(related([miss]), rankOnly), true)
  assert.equal(showRecommendedCandidate(related([]), noRules), false)
  assert.equal(showRecommendedCandidate(related([hard]), noRules), false)
  assert.equal(showRecommendedCandidate(related([miss]), withGate), false)
  assert.equal(showRecommendedCandidate(related([hard, miss]), withGate), true)
  assert.equal(showRecommendedCandidate(related([{ ...hard, state: 'unknown' }]), rankOnly), false)
  assert.equal(
    showRecommendedCandidate(related([{ ...hard, evidence: [{ snippet: ' ' }] }]), withGate),
    false,
  )
  assert.equal(showRecommendedCandidate(related([miss]), {}), false)
  assert.equal(showRecommendedCandidate({ requirements: [hard], occupationalMatches: [] }, withGate), false)
  const criteria = { rules: ['12', '13'].map(requirementId => ({ requirementId, tier: 'hard' })) }
  assert.equal(showRecommendedCandidate(related([hard]), { ...withGate, criteria }), false)
  assert.equal(
    showRecommendedCandidate(related([hard, { ...hard, requirementId: '13' }]), { ...withGate, criteria }),
    true,
  )
  const unknown = {
    ...hard,
    requirementId: '13',
    facetCode: 'BASIC.AGE',
    state: 'unknown',
    evidence: [],
    allowUnknown: true,
  }
  assert.equal(showRecommendedCandidate(related([hard, unknown]), { ...withGate, criteria }), true)
  assert.equal(
    showRecommendedCandidate(related([hard, { ...unknown, allowUnknown: false }]), { ...withGate, criteria }),
    false,
  )
  assert.equal(
    showRecommendedCandidate(related([hard, { ...unknown, state: 'gap' }]), { ...withGate, criteria }),
    false,
  )
  assert.equal(
    showRecommendedCandidate(related([hard, { ...unknown, state: 'supported' }]), { ...withGate, criteria }),
    false,
  )
})

test('capsules require candidate quotes, distinguish transferable experience, and retain distinct evidence', () => {
  const evidence = {
    resumeId: '1',
    revision: 1,
    sourceType: 'resume_work_experience',
    recordId: '5',
    snippet: '长期维护渠道客户',
  }
  const duty = {
    target: '渠道管理',
    evidence,
    matched: '渠道经营',
    relation: 'experience',
    workBasis: 'job_duty',
    dimension: 'work_content',
  }
  const rule = { tier: 'preferred', state: 'supported', requirement: duty.target, evidence: [evidence] }
  const group = { ...rule, experienceGroup: 'sales', requirement: '带教' }
  const rules = [
    rule,
    { ...rule, state: 'partial', requirement: '管理团队' },
    { ...rule, requirement: '驾照', evidence: [{ ...evidence, snippet: ' ' }] },
    group,
    { ...group, requirement: '培训' },
    { ...rule, tier: 'tag', use: 'review', requirement: '招聘标签' },
  ]
  const reasons = candidateReasons({
    occupationalMatches: [{ ...duty, additionalMatches: [duty] }],
    requirements: rules,
  })
  assert.deepEqual(
    reasons.map(({ caption, label }) => [caption, label]),
    [
      ['职责相符', '渠道管理'],
      ['优先 · 同段经历', '带教、培训'],
    ],
  )
  assert.deepEqual(
    reasons.map(reason => reason.entries.length),
    [1, 2],
  )
  assert.equal(reasons[1].entries[1].evidence.snippet, evidence.snippet)
  const practice = { ...duty, workBasis: 'role_practice' }
  assert.equal(candidateReasons({ occupationalMatches: [practice], requirements: [] })[0].label, '渠道经营')
  assert.deepEqual(
    candidateReasons({
      requirements: [
        { ...group, evidence: [] },
        { ...group, requirement: '联名推广' },
      ],
    }),
    [],
  )
})

test('a preferred alternative credits only the supported job and reuses the position quote', () => {
  const proof = {
    resumeId: '2',
    revision: 1,
    sourceType: 'resume_work_experience',
    recordId: '12',
    snippet: '销售顾问',
  }
  const rule = {
    requirementId: '1',
    tier: 'preferred',
    state: 'supported',
    requirement: '销售岗任职 或 检测行业经历',
    evidence: [proof],
    operator: 'any',
    terms: [
      { requirement: '销售岗', state: 'supported', evidence: [proof] },
      { requirement: '检测', state: 'unknown', evidence: [] },
    ],
  }
  const candidate = { requirements: [rule], occupationalMatches: [] }
  assert.deepEqual(
    candidateReasons(candidate).map(reason => reason.label),
    ['销售岗'],
  )
  candidate.occupationalMatches.push({
    dimension: 'position',
    relation: 'role_family',
    target: '销售岗',
    matched: '销售顾问',
    evidence: proof,
  })
  const reasons = candidateReasons(candidate)
  assert.deepEqual(
    reasons.map(({ caption, label }) => [caption, label]),
    [['相近岗位 · 优先', '销售顾问']],
  )
  assert.deepEqual(reasonExcerpts(reasons), [])
})

test('unconfirmed ongoing work is visible for review but does not count as a verified hit', () => {
  const requirements = [
    {
      facetCode: 'BASIC.WORK_MONTHS',
      required: true,
      state: 'unknown',
      allowUnknown: true,
      observation: '累计工作 48 个月，后续工龄待核实',
    },
  ]
  assert.deepEqual(conditionSummary({ requirements }).hard, {
    count: 0,
    total: 1,
    unknown: [],
    workReview: requirements[0].observation,
  })
})
