import assert from 'node:assert/strict'
import test from 'node:test'
import { skillSources, skillTags } from '../src/views/resumes/resumeSkillEvidence.ts'

const base = {
  label: 'SQL',
  conceptCode: 'sql',
  sourceTable: 'resume_work_experience',
  sourceRecordId: '7',
  sourceField: 'work_content',
  relation: 'practiced_skill',
  proficiencyCode: null,
  months: null,
  start: 0,
  end: 3,
}

test('keep duration and level attached to the original episode and declaration', () => {
  const row = {
    profileRecordIds: { work: ['9', '7'], projects: ['7'] },
    profile: { work: [{}, { workContent: 'SQL，SQL' }], projects: [{ techStack: 'SQL' }] },
    skillEvidence: [
      { ...base, months: 24 },
      { ...base, months: 24 },
      { ...base, months: 24, start: 4, end: 7 },
      { ...base, start: 4, end: 7, proficiencyCode: 3, relation: 'self_reported_skill' },
      { ...base, sourceTable: 'resume_project_experience', sourceField: 'tech_stack', proficiencyCode: 4 },
    ],
  }
  const groups = skillSources(row)
  assert.deepEqual(
    groups.map(source => source.path),
    ['work.1.workContent', 'projects.0.techStack'],
  )
  assert.deepEqual(
    groups.flatMap(group => group.entries.map(e => [e.level, e.months, e.relation])),
    [
      ['未披露', 24, '本人实践'],
      ['熟练', null, '本人自述'],
      ['精通', null, '本人实践'],
    ],
  )
  assert.deepEqual(groups[0].entries[0].positions, ['第 1–3 字', '第 5–7 字'])
})

test('character positions count code points and require a current, exact source', () => {
  const row = {
    profileRecordIds: { work: ['8'] },
    profile: { work: [{ workContent: 'SQL' }], evaluation: { summary: '📊精通SQL' } },
    skillEvidence: [
      base,
      {
        ...base,
        sourceTable: 'resume_self_evaluation',
        sourceField: 'summary',
        start: 3,
        end: 6,
        proficiencyCode: 4,
      },
    ],
  }
  const groups = skillSources(row)
  assert.deepEqual(
    groups.map(source => source.path),
    ['evaluation.0.summary'],
  )
  assert.equal(groups[0].entries[0].level, '精通')
  row.profile.evaluation.summary = '已修改'
  assert.deepEqual(skillSources(row), [])
  assert.deepEqual(skillSources({}), [])
})

test('show original tool proof only for the same snapshot and an empty, matched work entry', () => {
  const proof = {
    ...base,
    kind: 'tool',
    label: 'FB',
    conceptCode: null,
    sourceField: 'responsibilities',
    sourceSnapshotId: '31',
    sourceExcerpt: '运用FB、TikTok社媒引流',
    start: 2,
    end: 4,
  }
  const resume = {
    profileParseTaskId: '31',
    profileRecordIds: { work: ['7'] },
    profile: { work: [{ companyName: '甲公司' }], skills: [] },
    skillEvidence: [proof, { ...proof, label: 'TikTok', start: 5, end: 11 }],
  }
  const tags = skillTags(resume)
  assert.deepEqual(
    tags.map(t => t.name),
    ['FB', 'TikTok'],
  )
  assert.ok(tags.every(t => t.kind === '工具' && t.proofs[0].restored))
  assert.equal(tags[0].proofs[0].quote, proof.sourceExcerpt)
  assert.equal(tags[0].proofs[0].context, '甲公司')
  assert.equal(tags[0].proofs[0].level, '未披露')
  assert.deepEqual(skillTags({ ...resume, profileParseTaskId: '32' }), [])
  assert.deepEqual(skillTags({ ...resume, profileRecordIds: { work: ['8'] } }), [])
  assert.deepEqual(skillTags({ ...resume, skillEvidence: [{ ...proof, start: 1 }] }), [])
  assert.deepEqual(skillTags({ ...resume, skillEvidence: [{ ...proof, sourceSnapshotId: null }] }), [])
  for (const key of ['responsibilities', 'workAchievements', 'workContent']) {
    assert.deepEqual(skillTags({ ...resume, profile: { work: [{ [key]: '已更新' }] } }), [])
  }
})

test('same tool across two roles has one pill with two independent disclosures', () => {
  const tags = skillTags({
    profileRecordIds: { work: ['7', '8'] },
    profile: { work: [{ workContent: 'SQL' }, { workContent: 'SQL' }] },
    skillEvidence: [
      { ...base, kind: 'tool', months: 12 },
      { ...base, kind: 'tool', sourceRecordId: '8', proficiencyCode: 3 },
    ],
  })
  assert.equal(tags.length, 1)
  assert.deepEqual(
    tags[0].proofs.map(p => [p.path, p.level, p.months]),
    [
      ['work.0.workContent', '未披露', 12],
      ['work.1.workContent', '熟练', null],
    ],
  )
})
