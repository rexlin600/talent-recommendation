import assert from 'node:assert/strict'
import test from 'node:test'
import { skillSources } from '../src/views/resumes/resumeSkillEvidence.ts'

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
