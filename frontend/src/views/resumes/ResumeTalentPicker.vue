<script setup lang="ts">
import { Search } from '@element-plus/icons-vue'
import { computed, onBeforeUnmount, onMounted, ref, useId } from 'vue'
import { talentOwnershipApi, type TalentOption } from '../../api/talentOwnership'
import { apiErrorMessage, type Page } from '../../api/client'

defineProps<{ currentId?: string | null; busy: boolean }>()
const selected = defineModel<TalentOption | undefined>({ required: true })
const talentLabelId = useId()
const query = ref('')
const result = ref<Page<TalentOption>>()
const loading = ref(false)
const error = ref('')
const pageCount = computed(() => (result.value ? Math.ceil(result.value.total / result.value.pageSize) : 0))
const options = computed(() => {
  const people = result.value?.list ?? []
  const target = selected.value
  return target && !people.some(person => person.id === target.id) ? [target, ...people] : people
})
const selectedId = computed({
  get: () => selected.value?.id ?? '',
  set: (id: string) => {
    selected.value = options.value.find(person => person.id === id)
  },
})

let submittedQuery = ''
let requestedPage = 1
let activeRequest: AbortController | undefined

async function load(page: number) {
  activeRequest?.abort()
  const request = new AbortController()
  activeRequest = request
  requestedPage = page
  loading.value = true
  error.value = ''
  try {
    const response = await talentOwnershipApi.options(submittedQuery, page, request.signal)
    if (!request.signal.aborted) result.value = response
  } catch (cause) {
    if (!request.signal.aborted) error.value = apiErrorMessage(cause, '无法加载可关联人才，请重试。')
  } finally {
    if (!request.signal.aborted) loading.value = false
  }
}

function search() {
  submittedQuery = query.value.trim()
  result.value = undefined
  void load(1)
}

onMounted(() => {
  void load(1)
})
onBeforeUnmount(() => activeRequest?.abort())
</script>

<template>
  <div class="talent-search">
    <label class="form-field"
      ><span>搜索活跃人才</span>
      <span class="talent-search-input">
        <Search aria-hidden="true" />
        <input
          v-model="query"
          :disabled="busy"
          maxlength="192"
          placeholder="姓名或人才编号"
          @keydown.enter.prevent="search"
        />
      </span>
    </label>
    <button type="button" class="register-button talent-search-button" :disabled="busy" @click="search">
      搜索
    </button>
  </div>
  <label class="form-field"
    ><span :id="talentLabelId">关联人才</span>
    <select v-model="selectedId" :aria-labelledby="talentLabelId" required :disabled="busy || loading">
      <option value="">请选择人才</option>
      <option
        v-for="person in options"
        :key="person.id"
        :value="person.id"
        :disabled="person.id === currentId"
      >
        {{ [person.name || '未命名人才', person.currentLocation, '#' + person.id].filter(Boolean).join(' / ')
        }}{{ person.id === currentId ? '（当前归属）' : '' }}
      </option>
    </select>
  </label>
  <p v-if="loading" class="secondary" role="status">正在查找人才…</p>
  <p v-else-if="error" class="inline-error" role="alert">
    {{ error }}
    <button type="button" class="text-button" :disabled="busy" @click="load(requestedPage)">重试</button>
  </p>
  <p v-else-if="!result?.list.length" class="secondary">暂无匹配的活跃人才。可按其他姓名或编号查找。</p>
  <div v-if="result && pageCount > 1" class="talent-pages">
    <button
      type="button"
      class="register-button"
      :disabled="busy || loading || result.pageNo <= 1"
      @click="load(result.pageNo - 1)"
    >
      上一页
    </button>
    <span>{{ result.pageNo }} / {{ pageCount }}</span>
    <button
      type="button"
      class="register-button"
      :disabled="busy || loading || result.pageNo >= pageCount"
      @click="load(result.pageNo + 1)"
    >
      下一页
    </button>
  </div>
</template>

<style scoped>
.talent-search {
  display: grid;
  grid-template-columns: minmax(0, 1fr) auto;
  align-items: end;
  gap: 8px;
}
.talent-search-input {
  display: block;
  position: relative;
  --field-inset-start: 36px;
}
.talent-search-input svg {
  position: absolute;
  inset-block-start: 50%;
  inset-inline-start: 12px;
  transform: translateY(-50%);
  inline-size: 16px;
  block-size: 16px;
  color: var(--quiet);
  pointer-events: none;
}
.talent-search .talent-search-button {
  padding-inline: 14px;
  border-radius: 8px;
  background: var(--overlay-muted);
  color: var(--accent);
  font-size: var(--font-size-body);
  font-weight: var(--font-weight-semibold);
}
.talent-search .talent-search-button:not(:disabled):hover {
  background: var(--overlay-highlight);
}
.talent-pages {
  display: flex;
  align-items: center;
  flex-wrap: wrap;
  gap: 6px;
  font-size: var(--font-size-meta);
}
</style>
