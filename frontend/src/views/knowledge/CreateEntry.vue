<script setup lang="ts">
import { ref, watch } from 'vue'
import RecordDrawer from '../../components/management/RecordDrawer.vue'
import { catalogs, createEntry, type Reference, showValue } from '../../api/knowledge'
import { mappingApi, type CatalogName, type StandardTerm } from '../../api/mappings'
import { apiErrorMessage } from '../../api/client'
const props = defineProps<{ catalog: CatalogName }>()
const emit = defineEmits<{ close: []; created: [value: Reference] }>()
const cat = props.catalog
const label = ref(''),
  code = ref(''),
  qualifier = ref(''),
  industry = ref(''),
  search = ref(''),
  reason = ref('')
const options = ref<StandardTerm[]>([]),
  busy = ref(false),
  error = ref(''),
  certificate = ref(1)
const requestKey = crypto.randomUUID()
watch(
  search,
  (_, __, cleanup) => {
    if (cat !== 'position') return
    const ctrl = new AbortController()
    const timer = setTimeout(async () => {
      try {
        options.value = (
          await mappingApi.terms(
            { catalog: 'industry', q: search.value.trim() || undefined, pageSize: 30 },
            ctrl.signal,
          )
        ).list
      } catch (e) {
        if (!ctrl.signal.aborted) error.value = apiErrorMessage(e, '行业查询失败')
      }
    }, 150)
    cleanup(() => {
      ctrl.abort()
      clearTimeout(timer)
    })
  },
  { immediate: true },
)
async function submit() {
  if (busy.value) return
  busy.value = true
  error.value = ''
  try {
    const result = await createEntry({
      catalog: cat,
      term: {
        label: label.value.trim(),
        code: code.value.trim() || undefined,
        qualifier: qualifier.value.trim() || undefined,
        industryCode: industry.value || undefined,
        certificateType: cat === 'certificate' ? certificate.value : undefined,
      },
      reason: reason.value.trim() || '新增' + catalogs[cat] + '词条',
      requestKey,
    })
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
      <label v-if="cat !== 'certificate'"
        >{{ cat === 'company' ? '统一社会信用代码' : '编码（留空自动生成）'
        }}<input v-model="code" :required="cat === 'company'" maxlength="64"
      /></label>
      <template v-if="cat === 'position'">
        <label>搜索行业<input v-model="search" placeholder="输入行业名称" @input="industry = ''" /></label>
        <label
          >所属行业<select v-model="industry" required>
            <option value="" disabled>请选择所属行业</option>
            <option v-for="v in options" :key="v.reference" :value="v.reference">
              {{ v.label }} · {{ v.reference }}
            </option>
          </select></label
        >
      </template>
      <label v-if="cat === 'skill'"
        >技能类别<select v-model="qualifier" required>
          <option value="" disabled>请选择类别</option>
          <option v-for="k in ['SKILL', 'TOOL', 'METHOD', 'EXPERIENCE', 'CONDITION']" :key="k" :value="k">
            {{ showValue('skill_kind', k) }}
          </option>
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
      <label>操作说明<input v-model="reason" maxlength="1000" /></label>
      <p v-if="error" role="alert" class="kb-error">{{ error }}</p>
      <button class="kb-primary" :disabled="busy">新增并启用</button>
    </form>
  </RecordDrawer>
</template>
