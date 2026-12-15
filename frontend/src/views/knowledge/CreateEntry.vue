<script setup lang="ts">
import { computed, reactive, ref, watch } from 'vue'
import RecordDrawer from '../../components/management/RecordDrawer.vue'
import {
  catalogs,
  createEntry,
  entryCodeRule, languageTags,
  fields,
  positionSourceNames,
  type Reference,
  showValue,
  skillKinds,
} from '../../api/knowledge'
import { mappingApi, type CatalogName, type StandardTerm } from '../../api/mappings'
import { apiErrorMessage } from '../../api/client'
const props = defineProps<{ catalog: CatalogName }>()
const emit = defineEmits<{ close: []; created: [value: Reference] }>()
const cat = props.catalog
const codeRule = entryCodeRule(cat)
const label = ref(''),
  code = ref(''),
  qualifier = ref(''),
  search = ref(''),
  reason = ref(''),
  aliases = ref('')
const options = ref<StandardTerm[]>([]),
  busy = ref(false),
  error = ref(''),
  certificate = ref(1)
const requestKey = crypto.randomUUID()
const levels = ['level_no']
const attributesByCatalog: Partial<Record<CatalogName, string[]>> = {
  position: [...levels, 'source', 'description'],
  industry: [...levels, 'source', 'description'],
  function: [...levels, 'description'],
  skill: [...levels, 'description'],
  language: ['description'],
  major: levels,
  certificate: ['validity_months', 'validity_days', 'usage_scope'],
  company: [
    'main_business',
  ],
  school: [
    'country_code',
    'province_code',
    'city_code',
    'school_category',
    'school_level',
    'is_985',
    'is_211',
    'is_double',
    'qs_year',
    'qs_rank',
  ],
}
const bounds: Record<string, [number, number]> = {
  source: [10, 44],
  level_no: [1, 255],
  validity_months: [0, 65535],
  validity_days: [1, 65535],
  qs_year: [0, 65535],
}
const limits: Record<string, number> = {
  description: 512,
  main_business: 16000,
  country_code: 2,
  province_code: 12,
  city_code: 12,
  school_category: 32,
  school_level: 32,
  qs_rank: 16,
}
const descriptors: Record<string, CatalogName> = {}
if (!['position', 'certificate', 'skill', 'industry', 'function', 'company', 'language', 'major'].includes(cat)) descriptors.standard_code = cat
if (!['position', 'certificate', 'company', 'language', 'major'].includes(cat)) descriptors.related_json = cat
if (cat === 'language' || attributesByCatalog[cat]?.includes('level_no')) descriptors.parent_code = cat
if (['position', 'company', 'certificate'].includes(cat)) descriptors.industry_json = 'industry'
if (cat === 'skill') descriptors.implies_json = 'skill'
if (cat === 'major') descriptors.school_json = 'school'
const selectedLanguageTag = ref<(typeof languageTags)[number] | ''>('')
const attributes = reactive<Record<string, string | number>>(["position", "industry"].includes(cat) ? { source: 100 } : {})
const links = reactive<Record<string, StandardTerm[]>>({})
const picker = ref('')
const pickerError = ref('')
const targetCatalog = computed(() => descriptors[picker.value])
function choose(field: string) {
  picker.value = picker.value === field ? '' : field
  search.value = ''
}
function add(field: string, term: StandardTerm) {
  const selected = links[field] || []
  if (selected.some(item => item.reference === term.reference)) return
  links[field] = field.endsWith('_json') ? [...selected, term] : [term]
}
watch([picker, search], (_, __, cleanup) => {
  options.value = []
  pickerError.value = ''
  const catalog = targetCatalog.value
  if (!catalog) return
  const ctrl = new AbortController()
  const timer = setTimeout(async () => {
    try {
      const result = await mappingApi.terms(
        { catalog, q: search.value.trim() || undefined, pageSize: 20 },
        ctrl.signal,
      )
      if (!ctrl.signal.aborted) options.value = result.list
    } catch (e) {
      if (!ctrl.signal.aborted) pickerError.value = apiErrorMessage(e, '词条查询失败')
    }
  }, 150)
  cleanup(() => {
    ctrl.abort()
    clearTimeout(timer)
  })
})
async function submit() {
  if (busy.value) return
  if (cat === 'position' && !links.industry_json?.length) {
    error.value = '请至少选择一个所属行业'
    return
  }
  if (cat === 'language' && !selectedLanguageTag.value) {
    error.value = '请选择一个语种标签'
    return
  }
  busy.value = true
  error.value = ''
  try {
    const body = {
      catalog: cat,
      term: {
        label: label.value.trim(),
        code: code.value.trim() || undefined,
        qualifier: qualifier.value.trim() || undefined,
        languageTag: cat === 'language' ? selectedLanguageTag.value || undefined : undefined,
        certificateType: cat === 'certificate' ? certificate.value : undefined,
      },
      reason: reason.value.trim() || '新增' + catalogs[cat] + '词条',
      requestKey,
      aliases: aliases.value
        .split('\n')
        .map(value => value.trim())
        .filter(Boolean),
      attributes: Object.fromEntries(
        Object.entries(attributes)
          .filter(([, value]) => String(value).trim() !== '')
          .map(([name, value]) => [
            name,
            name in bounds || name.startsWith('is_') || name === 'usage_scope'
              ? Number(value)
              : String(value).trim(),
          ]),
      ),
      relations: Object.fromEntries(
        Object.entries(links)
          .filter(([, items]) => items.length)
          .map(([field, items]) => [field, items.map(item => item.reference)]),
      ),
    }
    const result = await createEntry(body)
    emit('created', { catalog: cat, reference: result.reference })
  } catch (e) {
    error.value = apiErrorMessage(e, '新增词条失败')
  } finally {
    busy.value = false
  }
}
</script>
<template>
  <RecordDrawer
    open
    :title="'新增' + catalogs[cat]"
    subtitle="启用后可供业务归一使用"
    @close="!busy && emit('close')"
  >
    <form class="kb-form kb-detail" @submit.prevent="submit">
      <label>标准名称<input v-model="label" required maxlength="192" /></label>
      <label
        >{{ cat === 'company' ? '统一社会信用代码' : '编码（留空自动生成）'
        }}<input
          v-model="code"
          :required="cat === 'company'"
          :maxlength="codeRule?.length ?? 64"
          :pattern="codeRule?.pattern"
          :placeholder="codeRule?.hint"
      /></label>
      <label v-if="cat === 'skill'"
        >技能类别<select v-model="qualifier" required>
          <option value="" disabled>请选择类别</option>
          <option v-for="(name, k) in skillKinds" :key="k" :value="k">{{ name }}</option>
        </select></label
      >
      <label v-if="cat === 'major' || cat === 'certificate'"
        >{{ cat === 'major' ? '专业目录' : '颁发机构'
        }}<input v-model="qualifier" :required="cat === 'certificate'"
      /></label>
      <label v-if="cat === 'certificate'"
        >证书类型<select v-model="certificate">
          <option v-for="v in [1, 2, 3]" :key="v" :value="v">{{ showValue('certificate_type', v) }}</option>
        </select></label
      >
      <label>别名（每行一个）<textarea v-model="aliases" rows="3" /></label>
      <label v-if="cat === 'language'"><span>语种 *</span>
        <select v-model="selectedLanguageTag" required>
          <option value="" disabled>请选择语种</option>
          <option v-for="tag in languageTags" :key="tag" :value="tag">{{ tag }}</option>
        </select>
      </label>
      <h3 v-if="attributesByCatalog[cat]?.length">词库专属属性</h3>
      <label v-for="name in attributesByCatalog[cat]" :key="name">
        {{ cat === 'position' && name === 'source' ? '职位来源编号' : cat === 'position' && name === 'description' ? '岗位描述' : fields[name] || name }}
        <select v-if="name === 'source' && (cat === 'position' || cat === 'industry')" v-model.number="attributes[name]">
          <option v-for="(label, id) in positionSourceNames" :key="id" :value="Number(id)">
            {{ id }} · {{ label }}
          </option>
        </select>
        <select v-else-if="name.startsWith('is_') || name === 'usage_scope'" v-model="attributes[name]">
          <option value="">未填写</option>
          <option v-for="value in name === 'usage_scope' ? [1, 2] : [0, 1]" :key="value" :value="value">
            {{ showValue(name, value) }}
          </option>
        </select>
        <input
          v-else-if="bounds[name]"
          v-model.number="attributes[name]"
          type="number"
          :min="bounds[name]?.[0]"
          :max="bounds[name]?.[1]"
        />
        <textarea
          v-else-if="name === 'main_business' || name === 'description'"
          v-model="attributes[name]"
          :maxlength="limits[name]"
          rows="3"
        />
        <input v-else v-model.trim="attributes[name]" :maxlength="limits[name]" />
      </label>
      <h3>归一与知识关系</h3>
      <div v-for="(target, field) in descriptors" :key="field" class="kb-edit-link">
        <strong
          >{{ fields[field] || field
          }}{{ cat === 'position' && field === 'industry_json' ? '（必填）' : '' }}</strong
        >
        <button
          v-for="item in links[field]"
          :key="item.reference"
          type="button"
          class="kb-chip"
          :aria-label="'移除 ' + item.label"
          @click="links[field] = links[field]!.filter(value => value.reference !== item.reference)"
        >
          {{ item.label }} ×
        </button>
        <button class="kb-link" type="button" @click="choose(field)">
          {{ picker === field ? '收起' : '选择' + catalogs[target] }}
        </button>
        <div v-if="picker === field" class="kb-picker">
          <input
            v-model="search"
            type="search"
            :aria-label="'搜索' + catalogs[target]"
            placeholder="搜索名称、别名或编码"
            @keydown.enter.prevent
          />
          <button v-for="item in options" :key="item.reference" type="button" @click="add(field, item)">
            {{ item.label }} <small>{{ item.reference }}</small>
          </button>
          <small v-if="pickerError" role="alert">{{ pickerError }}</small>
          <small v-else-if="!options.length">暂无可选词条</small>
        </div>
      </div>
      <label>操作说明<input v-model="reason" maxlength="1000" /></label>
      <p v-if="error" role="alert" class="kb-error">{{ error }}</p>
      <button class="kb-primary" :disabled="busy">新增并启用</button>
    </form>
  </RecordDrawer>
</template>
