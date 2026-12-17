<script setup lang="ts">
import { Document, Link, School } from '@element-plus/icons-vue'
import { computed, reactive } from 'vue'
import {
  catalogs,
  origins,
  positionSourceNames,
  relationLabels,
  relationTypes,
  showValue,
  states,
  type Entry,
  type Reference,
} from '../../api/knowledge'
import { certificateValidity, entryLayout, regionLevels } from './entryLayout'

const props = defineProps<{ row: Entry }>()
const emit = defineEmits<{ open: [term: Reference] }>()
const layout = computed(() => entryLayout(props.row.catalog))
const expanded = reactive<Record<string, boolean>>({})
const previewCount = 6
const schoolRows = [
  ['country_code', 'province_code', 'city_code'],
  ['school_category', 'school_level'],
  ['is_985', 'is_211', 'is_double'],
  ['qs_year', 'qs_rank'],
]
const basic = computed(() => {
  const { fields, catalog } = props.row
  const grouped = new Set([
    'level_no',
    'concept_code',
    'school_code',
    'company_code',
    'school_json',
    'description',
    'main_business',
    'validity_days',
    'validity_months',
  ])
  if (catalog === 'school') schoolRows.flat().forEach(key => grouped.add(key))
  const keys = Object.keys(fields).filter(key => !grouped.has(key))
  if (catalog === 'certificate') keys.push('validity')
  return keys
})

function display(key: string) {
  const { row } = props
  const value = row.fields[key]
  if (key === 'validity') return certificateValidity(row)
  if (value == null || value === '') return '未填写'
  if (key === 'source' && positionSourceNames[Number(value)]) {
    return value + ' · ' + positionSourceNames[Number(value)]
  }
  if (key === 'lookup_only') return Number(value) ? '是' : '否'
  if (key === 'level_no') {
    if (row.catalog === 'region') return regionLevels[Number(value)] ?? String(value)
    if (layout.value.hasSource) return layout.value.levelNames[Number(value) - 1] ?? String(value)
  }
  return showValue(key, value)
}

const relationKeys = computed(() => {
  const { relations } = props.row
  return [
    ...new Set(['parent_code', ...Object.keys(layout.value.multipleRelations), ...Object.keys(relations)]),
  ].filter(key => relations[key] || key === 'school_json')
})
function ruleTarget(rule: Entry['rules'][number]) {
  if (rule.label) return rule.label
  const key = Object.keys(relationTypes).find(k => relationTypes[k] === rule.relation)
  const link = key && props.row.relations[key]
  if (!link || link.catalog !== rule.catalog) return rule.ref
  const index = link.refs.findIndex(id => String(id) === String(rule.ref))
  return link.labels?.[index] ?? rule.ref
}
</script>

<template>
  <div class="entry-sections entry-overview">
    <section aria-label="基本信息">
      <div class="overview-heading">
        <h3><Document aria-hidden="true" />基本信息</h3>
        <span class="kb-state" :class="'state-' + row.state">{{ states[row.state] }}</span>
      </div>
      <dl class="form-grid">
        <div :class="{ 'full-field': !basic.length || row.aliases.join('、').length > 22 }">
          <dt>别名</dt>
          <dd :class="{ muted: !row.aliases.length }">{{ row.aliases.join('、') || '暂无别名' }}</dd>
        </div>
        <div v-for="key in basic" :key="key" :class="{ 'full-field': key === 'search_aliases' }">
          <dt>{{ key === 'validity' ? '有效期' : layout.fieldLabels[key] || key }}</dt>
          <dd>{{ display(key) }}</dd>
        </div>
        <div v-if="layout.descriptionLabel && row.fields[layout.descriptionField]" class="full-field">
          <dt>{{ layout.descriptionLabel }}</dt>
          <dd class="description">{{ display(layout.descriptionField) }}</dd>
        </div>
      </dl>
    </section>

    <section v-if="row.catalog === 'school'" aria-label="学校信息">
      <h3><School aria-hidden="true" />学校信息</h3>
      <dl
        v-for="keys in schoolRows"
        :key="keys[0]"
        class="form-grid"
        :class="{ 'entry-trio': keys.length === 3 }"
      >
        <div v-for="key in keys" :key="key">
          <dt>{{ layout.fieldLabels[key] }}</dt>
          <dd :class="{ muted: row.fields[key] == null }">{{ display(key) }}</dd>
        </div>
      </dl>
    </section>
    <section v-if="row.fields.level_no || relationKeys.length || row.rules.length" aria-label="词条关系">
      <h3><Link aria-hidden="true" />词条关系</h3>
      <dl class="form-grid">
        <div v-if="row.fields.level_no">
          <dt>{{ layout.fieldLabels.level_no }}</dt>
          <dd>{{ display('level_no') }}</dd>
        </div>
        <div
          v-for="key in relationKeys"
          :key="key"
          :class="{ 'full-field': key !== 'parent_code' || !row.fields.level_no }"
        >
          <dt>{{ layout.fieldLabels[key] || key }}</dt>
          <dd v-if="row.relations[key]?.refs.length" class="relation-items">
            <button
              v-for="(id, index) in row.relations[key].refs.slice(
                0,
                expanded[key] ? undefined : previewCount,
              )"
              :key="id"
              type="button"
              class="relation-term"
              :title="catalogs[row.relations[key].catalog] + ' · ' + id"
              @click="emit('open', { catalog: row.relations[key].catalog, reference: String(id) })"
            >
              {{ row.relations[key].labels?.[index] || id }}
            </button>
            <button
              v-if="row.relations[key].refs.length > previewCount"
              type="button"
              class="kb-link"
              :aria-expanded="!!expanded[key]"
              @click="expanded[key] = !expanded[key]"
            >
              {{ expanded[key] ? '收起' : '展开全部 ' + row.relations[key].refs.length + ' 项' }}
            </button>
          </dd>
          <dd
            v-else-if="
              key === 'school_json' && Array.isArray(row.fields.school_json) && row.fields.school_json.length
            "
          >
            {{ display(key) }}
          </dd>
          <dd v-else class="muted">未设置</dd>
        </div>
        <div v-if="row.rules.length" class="full-field">
          <dt>关系规则</dt>
          <dd v-for="rule in row.rules" :key="rule.catalog + rule.relation + rule.ref">
            {{ relationLabels[rule.relation] || rule.relation }} · {{ ruleTarget(rule) }} ·
            {{ rule.enabled === false ? '停用' : rule.gate ? '允许资格核验' : '不用于资格核验' }}
          </dd>
        </div>
      </dl>
    </section>
    <dl class="entry-meta">
      <div>
        <dt>知识来源</dt>
        <dd>{{ origins[row.origin] }}</dd>
      </div>
      <div>
        <dt>更新时间</dt>
        <dd>{{ row.updatedAt }}</dd>
      </div>
    </dl>
  </div>
</template>

<style scoped>
.overview-heading,
.entry-meta,
.entry-meta > div,
.relation-items {
  display: flex;
  align-items: center;
  gap: 6px;
}
.overview-heading {
  justify-content: space-between;
}
dl {
  margin: 0;
}
.form-grid {
  margin-top: 12px;
}
dt,
.muted,
.entry-meta {
  color: var(--quiet);
}
dt,
.entry-meta {
  font-size: var(--font-size-meta);
}
dt {
  font-weight: var(--font-weight-semibold);
}
dd {
  margin: 4px 0 0;
}
.description {
  white-space: pre-wrap;
}
.entry-meta {
  flex-wrap: wrap;
  gap: 8px 28px;
}
.entry-meta dd {
  margin: 0;
}
.relation-items {
  flex-wrap: wrap;
}
.relation-term {
  max-width: 100%;
  border: 0;
  padding: 4px 8px;
  border-radius: 4px;
  text-align: left;
  overflow-wrap: anywhere;
  color: var(--accent);
  background: var(--accent-soft);
  font: inherit;
  font-weight: var(--font-weight-medium);
  cursor: pointer;
}
.relation-term:hover,
.relation-term:focus-visible {
  text-decoration: underline;
  background: var(--overlay-highlight);
}
</style>
