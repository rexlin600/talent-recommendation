<script setup lang="ts">
import { Document, Link, School, Search } from '@element-plus/icons-vue'
import { ElOption, ElSelect } from 'element-plus'
import { computed, reactive, ref, useId, useTemplateRef } from 'vue'
import RecordDrawer from '../../components/management/RecordDrawer.vue'
import { apiErrorMessage } from '../../api/client'
import {
  catalogs,
  changeEntry,
  newRequestKey,
  createEntry,
  directoryCode,
  type Entry,
  type EntryCreation,
  entryCodeRule,
  fields,
  languageTags,
  positionSourceNames,
  type Reference,
  showValue,
  skillKinds,
} from '../../api/knowledge'
import { catalogLabels, type CatalogName } from '../../api/mappings'
import { editChanges, initialAttributes, references, selectedTerms, type EntryLinks } from './entryDraft'
import { entryLayout, regionLevels } from './entryLayout'
import EntryTermSelect from './EntryTermSelect.vue'

const props = defineProps<{
  catalog: CatalogName
  entry?: Entry
  binding?: {
    original: string
    count: number
    qualifiers?: string[]
    submit: (creation: EntryCreation) => Promise<void>
  }
}>()
const emit = defineEmits<{ close: []; created: [value: Reference]; saved: [message: string]; reload: [] }>()
const { catalog: cat, entry } = props
const confirming = ref(false)
const action = entry ? '编辑' : '新增'
const formId = useId()
const form = useTemplateRef<HTMLFormElement>('form')
const requestKey = newRequestKey()
const busy = ref(false)
const error = ref('')
const label = ref(entry?.label ?? props.binding?.original ?? '')
const initialAliases = entry?.aliases.join('\n') ?? ''
const aliases = ref(initialAliases)
const attributes = reactive(initialAttributes(cat, entry))
const creditCode = ref(String(attributes.unified_code ?? ''))
const creditRule = entryCodeRule('company')
const qualifierFields: Partial<Record<CatalogName, string>> = {
  skill: 'skill_kind',
  major: 'catalog_kind',
  certificate: 'issuer_name',
}
const qualifierKey = qualifierFields[cat]
const allowed = props.binding?.qualifiers ?? []
const qualifierOptions = allowed.length ? allowed : cat === 'skill' ? Object.keys(skillKinds) : []
const qualifier = ref(
  String(qualifierKey ? (attributes[qualifierKey] ?? (allowed.length === 1 ? allowed[0] : '')) : ''),
)
const selectedLanguageTag = ref<(typeof languageTags)[number] | ''>(
  languageTags.find(tag => tag === attributes.language_tag) ?? '',
)
const certificate = ref(Number(attributes.certificate_type ?? 1))
const initialValidity = attributes.validity_days ?? attributes.validity_months
const validity = ref<number | ''>(initialValidity == null ? '' : Number(initialValidity))
const validityUnit = ref(attributes.validity_days != null ? 'validity_days' : 'validity_months')
const reason = ref('')
const defaultReason = props.binding ? '人工审核' : action + catalogs[cat] + '词条'
const subtitle = computed(() => {
  if (!entry) return cat === 'company' ? undefined : '保存时自动生成词条编码'
  const code = cat === 'company' ? entry.fields.company_code : directoryCode(entry)
  if (confirming.value) return code ? entry.label + ' · ' + code : entry.label
  return code ? '词条编码 ' + code : undefined
})
const links = reactive<EntryLinks>({})
const expanded = reactive<Record<string, boolean>>({})

const {
  hasSource,
  hasParent,
  sourceLabel,
  levelNames,
  descriptionLabel,
  descriptionField,
  multipleRelations,
  fieldLabels,
} = entryLayout(cat)

if (entry) {
  if (hasParent) links.parent_code = selectedTerms(entry, 'parent_code')
  for (const field of Object.keys(multipleRelations)) links[field] = selectedTerms(entry, field)
}

const draft = computed(() => {
  const values = { ...attributes }
  if (cat === 'certificate') {
    values.validity_months = undefined
    values.validity_days = undefined
    values[validityUnit.value] = validity.value
    if (entry) values.certificate_type = certificate.value
  }
  if (entry && qualifierKey && qualifier.value !== attributes[qualifierKey]) {
    values[qualifierKey] = qualifier.value.trim()
  }
  return {
    label: label.value === entry?.label ? entry.label : label.value.trim(),
    aliases:
      entry && aliases.value === initialAliases
        ? entry.aliases
        : aliases.value
            .split('\n')
            .map(value => value.trim())
            .filter(Boolean),
    languageTag: selectedLanguageTag.value || undefined,
    values,
  }
})
const edits = computed(() => entry && editChanges(entry, draft.value, links, hasSource ? levelNames : []))

// Keep dropdowns in the native modal, outside its scrollable body.
const dropdown = computed(() => ({
  appendTo: form.value?.closest('dialog') ?? undefined,
  popperOptions: { strategy: 'fixed' as const },
  popperClass: 'register-filter-popper entry-options',
  fitInputWidth: true,
  showArrow: false,
  offset: 4,
  defaultFirstOption: true,
  disabled: busy.value,
}))

function revise() {
  confirming.value = false
  error.value = ''
}

async function submit() {
  if (busy.value) return
  if (!draft.value.label) {
    error.value = '请填写标准名称'
    return
  }
  if (cat === 'position' && !links.industry_json?.length) {
    error.value = '请至少选择一个关联行业'
    return
  }
  if (
    props.binding &&
    (draft.value.aliases.length > 20 || draft.value.aliases.some(alias => [...alias].length > 192))
  ) {
    error.value = '别名最多 20 个，每个最多 192 字'
    return
  }
  error.value = ''
  if (entry && !confirming.value) {
    confirming.value = true
    return
  }
  busy.value = true
  try {
    const common = { catalog: cat, reason: reason.value.trim() || defaultReason, requestKey }
    if (entry && edits.value) {
      const result = await changeEntry({
        ...common,
        action: 'edit',
        reference: entry.reference,
        revision: entry.revision,
        version: entry.version,
        ...edits.value.patch,
      })
      emit('saved', '已更新「' + draft.value.label + '」，当前词库版本 ' + result.version)
      return
    }
    const creation: EntryCreation = {
      ...common,
      term: {
        label: draft.value.label,
        code: cat === 'company' ? creditCode.value.trim() : undefined,
        qualifier: qualifier.value.trim() || undefined,
        languageTag: draft.value.languageTag,
        certificateType: cat === 'certificate' ? certificate.value : undefined,
      },
      aliases: draft.value.aliases,
      attributes: Object.fromEntries(
        Object.entries(draft.value.values).filter(
          (pair): pair is [string, string | number] => pair[1] != null && pair[1] !== '',
        ),
      ),
      relations: Object.fromEntries(
        Object.entries(links)
          .filter(([, terms]) => terms.length)
          .map(([field, terms]) => [field, references(terms)]),
      ),
    }
    if (props.binding) {
      await props.binding.submit(creation)
      return
    }
    const result = await createEntry(creation)
    emit('created', { catalog: cat, reference: result.reference })
  } catch (e) {
    error.value = apiErrorMessage(e, action + '词条失败')
  } finally {
    busy.value = false
  }
}
</script>

<template>
  <RecordDrawer
    open
    class="record-detail kb-entry-drawer"
    :title="binding ? '新增并绑定' : confirming ? '核对变更' : action + catalogs[cat]"
    :subtitle="subtitle"
    @close="!busy && emit('close')"
  >
    <form
      ref="form"
      :id="formId"
      class="entry-form entry-sections"
      :aria-busy="busy"
      @submit.prevent="submit"
    >
      <section v-if="confirming && entry && edits" class="entry-review">
        <h3>
          <Document aria-hidden="true" />变更明细 <small>共 {{ edits.rows.length }} 项</small>
        </h3>
        <table aria-label="变更明细">
          <thead>
            <tr>
              <th>字段</th>
              <th>修改前</th>
              <th>修改后</th>
            </tr>
          </thead>
          <tbody>
            <tr v-for="item in edits.rows" :key="item.field">
              <th scope="row">{{ fieldLabels[item.field] }}</th>
              <td>{{ item.before || '未填写' }}</td>
              <td>{{ item.after || '清空' }}</td>
            </tr>
          </tbody>
        </table>
        <p>
          当前引用涉及 {{ entry.counts.resume || 0 }} 份简历、{{ entry.counts.talent || 0 }} 个人才和
          {{ entry.counts.job || 0 }} 个岗位。
        </p>
      </section>
      <template v-else>
        <section class="form-grid" :aria-label="binding ? '待新增词条' : undefined">
          <dl v-if="binding" class="entry-context full-field" aria-label="绑定来源">
            <div>
              <dt>知识库</dt>
              <dd>{{ catalogLabels[cat] }}</dd>
            </div>
            <div>
              <dt>原词</dt>
              <dd>{{ binding.original }}</dd>
            </div>
          </dl>
          <h3 class="full-field"><Document aria-hidden="true" />基本信息</h3>
          <label class="form-field" :class="{ 'full-field': cat === 'function' || cat === 'region' }">
            <span class="required">标准名称</span>
            <input
              v-model="label"
              required
              maxlength="192"
              :placeholder="'请输入' + catalogs[cat] + '名称'"
            />
          </label>
          <div v-if="hasSource" class="form-field">
            <label :for="formId + '-source'">{{ sourceLabel }}</label>
            <ElSelect
              v-model="attributes.source"
              v-bind="dropdown"
              :id="formId + '-source'"
              :aria-label="sourceLabel"
              filterable
              placeholder="搜索来源名称或编号"
              no-match-text="未找到匹配的来源"
            >
              <template #prefix><Search aria-hidden="true" /></template>
              <ElOption
                v-for="(name, id) in positionSourceNames"
                :key="id"
                :value="Number(id)"
                :label="id + ' · ' + name"
              >
                <span>{{ name }}</span>
                <small>{{ id }}</small>
              </ElOption>
              <template #label="{ value }">{{ positionSourceNames[Number(value)] }}</template>
            </ElSelect>
          </div>
          <label v-else-if="cat === 'company'" class="form-field">
            <span :class="{ required: !entry }">统一社会信用代码</span>
            <input
              v-model.trim="creditCode"
              :readonly="!!entry"
              :required="!entry"
              :maxlength="creditRule?.length"
              :pattern="creditRule?.pattern"
              :placeholder="entry ? '未填写' : creditRule?.hint"
            />
          </label>
          <label v-else-if="qualifierKey && qualifierOptions.length" class="form-field">
            <span class="required">{{ fieldLabels[qualifierKey] }}</span>
            <select v-model="qualifier" required>
              <option value="" disabled>请选择{{ fieldLabels[qualifierKey] }}</option>
              <option v-for="value in qualifierOptions" :key="value" :value="value">
                {{ showValue(qualifierKey, value) }}
              </option>
            </select>
          </label>
          <label v-else-if="cat === 'major' || cat === 'certificate'" class="form-field">
            <span :class="{ required: cat === 'certificate' }">{{
              cat === 'major' ? '专业目录' : '颁发机构'
            }}</span>
            <input
              v-model="qualifier"
              :required="cat === 'certificate'"
              :maxlength="cat === 'major' ? 32 : 192"
            />
          </label>
          <label v-else-if="cat === 'language'" class="form-field">
            <span class="required">语种</span>
            <select v-model="selectedLanguageTag" :disabled="!!attributes.lookup_only" required>
              <option value="" disabled>请选择语种</option>
              <option v-for="tag in languageTags" :key="tag" :value="tag">{{ tag }}</option>
            </select>
          </label>
          <template v-if="cat === 'certificate'">
            <label class="form-field">
              <span class="required">证书类型</span>
              <select v-model="certificate">
                <option v-for="v in [1, 2, 3]" :key="v" :value="v">
                  {{ showValue('certificate_type', v) }}
                </option>
              </select>
            </label>
            <label class="form-field">
              <span>适用范围</span>
              <select v-model="attributes.usage_scope">
                <option :value="undefined">未填写</option>
                <option v-for="v in [1, 2]" :key="v" :value="v">{{ showValue('usage_scope', v) }}</option>
              </select>
            </label>
            <div class="form-field full-field">
              <label :for="formId + '-validity'">有效期</label>
              <div class="entry-validity">
                <input
                  :id="formId + '-validity'"
                  v-model.number="validity"
                  type="number"
                  :min="validityUnit === 'validity_months' ? 0 : 1"
                  max="65535"
                  :placeholder="
                    validityUnit === 'validity_months' ? '填 0 表示长期有效，留空待核实' : '留空待核实'
                  "
                />
                <select v-model="validityUnit" aria-label="有效期单位">
                  <option value="validity_months">月</option>
                  <option value="validity_days">天</option>
                </select>
              </div>
            </div>
          </template>
          <label class="form-field" :class="{ 'full-field': !descriptionLabel && cat !== 'school' }">
            <span>别名<small>（每行一个）</small></span>
            <textarea v-model="aliases" rows="2" />
          </label>
          <label v-if="descriptionLabel" class="form-field">
            <span>{{ descriptionLabel }}</span>
            <textarea
              v-model.trim="attributes[descriptionField]"
              rows="2"
              :maxlength="cat === 'company' ? 16000 : 512"
            />
          </label>
        </section>

        <section v-if="cat === 'school'" class="form-grid">
          <h3 class="full-field"><School aria-hidden="true" />学校信息</h3>
          <div class="form-grid full-field entry-trio">
            <label
              v-for="field in ['country_code', 'province_code', 'city_code']"
              :key="field"
              class="form-field"
            >
              <span>{{ fields[field] }}</span>
              <input
                v-model.trim="attributes[field]"
                :maxlength="field === 'country_code' ? 2 : 12"
                :placeholder="field === 'country_code' ? '如 CN' : undefined"
              />
            </label>
          </div>
          <label v-for="field in ['school_category', 'school_level']" :key="field" class="form-field">
            <span>{{ fields[field] }}</span>
            <input v-model.trim="attributes[field]" maxlength="32" />
          </label>
          <div class="form-grid full-field entry-trio">
            <label v-for="field in ['is_985', 'is_211', 'is_double']" :key="field" class="form-field">
              <span>{{ fields[field] }}</span>
              <select v-model="attributes[field]">
                <option :value="undefined">未填写</option>
                <option v-for="v in [0, 1]" :key="v" :value="v">{{ showValue(field, v) }}</option>
              </select>
            </label>
          </div>
          <label class="form-field">
            <span>QS 年度</span>
            <input v-model.number="attributes.qs_year" type="number" min="0" max="65535" />
          </label>
          <label class="form-field">
            <span>QS 排名</span>
            <input v-model.trim="attributes.qs_rank" maxlength="16" />
          </label>
        </section>

        <section v-else class="form-grid">
          <h3 class="full-field"><Link aria-hidden="true" />词条关系</h3>
          <label v-if="hasSource" class="form-field">
            <span>{{ fieldLabels.level_no }}</span>
            <select v-model="attributes.level_no">
              <option v-for="(name, index) in levelNames" :key="index" :value="index + 1">{{ name }}</option>
            </select>
          </label>
          <label v-else-if="cat === 'region'" class="form-field">
            <span>区划层级</span>
            <input readonly :value="regionLevels[Number(attributes.level_no)]" />
          </label>
          <label v-else-if="hasParent && cat !== 'language'" class="form-field">
            <span>层级</span>
            <input
              v-model.number="attributes.level_no"
              type="number"
              :required="!!entry"
              min="1"
              max="255"
              placeholder="默认 1"
            />
          </label>
          <div v-if="hasParent" class="form-field" :class="{ 'full-field': cat === 'language' }">
            <label :for="formId + '-parent'">直接上级</label>
            <EntryTermSelect
              :id="formId + '-parent'"
              v-model="links.parent_code"
              v-bind="dropdown"
              :catalog="cat"
              :exclude="entry?.reference"
              label="直接上级"
            />
          </div>
          <div v-for="(target, field) in multipleRelations" :key="field" class="form-field full-field">
            <div class="entry-relation-label">
              <label :for="formId + field">
                <span :class="{ required: cat === 'position' }">{{ fields[field] }}</span>
                <small>可多选</small>
              </label>
              <button
                v-if="links[field]?.length > 4"
                class="kb-link"
                type="button"
                :aria-expanded="!!expanded[field]"
                @click="expanded[field] = !expanded[field]"
              >
                {{ expanded[field] ? '收起' : '展开全部 ' + links[field].length + ' 项' }}
              </button>
            </div>
            <EntryTermSelect
              :id="formId + field"
              v-model="links[field]"
              v-bind="dropdown"
              :catalog="target"
              :exclude="cat === target ? entry?.reference : undefined"
              :collapse-tags="links[field]?.length > 4 && !expanded[field]"
              :max-collapse-tags="3"
              :label="fields[field]"
              multiple
              :multiple-limit="binding && cat === 'position' ? 50 : 0"
              @change="error = ''"
            />
          </div>
        </section>
      </template>
      <label class="form-field">
        <span>操作说明</span>
        <input v-model="reason" maxlength="1000" :placeholder="defaultReason" />
      </label>
    </form>
    <template #footer>
      <p v-if="error" class="entry-error" role="alert">
        {{ error }}
        <button v-if="entry" type="button" class="kb-link" @click="emit('reload')">重新读取</button>
      </p>
      <button v-if="confirming" class="register-button" type="button" :disabled="busy" @click="revise">
        修改
      </button>
      <button class="register-button" type="button" :disabled="busy" @click="emit('close')">取消</button>
      <button
        class="register-button primary"
        :form="formId"
        type="submit"
        :disabled="
          busy ||
          edits?.rows.length === 0 ||
          (binding && (!binding.count || (cat === 'position' && !links.industry_json?.length)))
        "
      >
        {{
          busy
            ? '正在保存…'
            : binding
              ? '新增并绑定 · ' + binding.count + ' 处'
              : confirming
                ? '确认编辑'
                : entry
                  ? '核对变更'
                  : '新增并启用'
        }}
      </button>
    </template>
  </RecordDrawer>
</template>

<style>
.entry-form .entry-relation-label {
  display: flex;
  align-items: center;
  justify-content: space-between;
  font-weight: var(--font-weight-semibold);
}
.entry-form .entry-relation-label button {
  padding: 0;
}
.entry-form input:read-only:not(.el-select__input) {
  background: var(--desk);
  color: var(--quiet);
}
.entry-review table {
  margin: 14px 0;
  width: 100%;
  border-collapse: collapse;
  table-layout: fixed;
  text-align: left;
}
.entry-review :is(th, td) {
  padding: 10px;
  vertical-align: top;
  border-bottom: 1px solid var(--soft-rule);
  overflow-wrap: anywhere;
  white-space: pre-wrap;
}
.entry-review th:first-child {
  width: 24%;
}
.entry-review thead {
  background: var(--desk);
}
.entry-review td:last-child {
  color: var(--accent);
  background: var(--accent-soft);
}
.entry-review p {
  color: var(--quiet);
  margin: 0;
}
.entry-validity {
  display: grid;
  grid-template-columns: minmax(0, 1fr) 5rem;
  gap: 8px;
}
</style>
