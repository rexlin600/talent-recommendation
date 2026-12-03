<script setup lang="ts">
import { computed, ref, watch } from 'vue'
import { ArrowRight, Document, Search } from '@element-plus/icons-vue'
import { resumeStatusLabels } from '../../api/resumes'
import { talentProfileStatus, type TalentDetail, type TalentPortrait } from '../../api/talents'
import RecordStatus from '../../components/management/RecordStatus.vue'
import { buildSourceRegister, categories, factDescription, matchesRecord, sourceTypeLabels, type Category, type SourceRecord } from './sourceRegister'

const props = defineProps<{ detail: TalentDetail; portrait?: TalentPortrait; profileError?: string }>()
defineEmits<{ retry: [] }>()
const current = computed(() => !props.profileError && props.portrait?.state === 2
  && props.portrait.talentId === props.detail.id ? props.portrait : undefined)
const records = computed(() => buildSourceRegister(current.value))
const sources = computed(() => new Map(props.detail.sources.map(source => [source.resumeId, source])))
const category = ref<Category | ''>('')
const query = ref('')
const limit = ref(12)
const filtered = computed(() => records.value.filter(row => (!category.value || row.topics.includes(category.value))
  && matchesRecord(row, query.value, row.ref ? sources.value.get(row.ref.resumeId)?.fileName ?? '' : '')))
const visible = computed(() => filtered.value.slice(0, limit.value))
const usedCategories = computed(() => Object.entries(categories).filter(([key]) =>
  records.value.some(row => row.topics.includes(key as Category))))
watch([query, category], () => { limit.value = 12 })
watch([() => props.detail.id, () => current.value?.profileVersion], () => {
  query.value = ''; category.value = ''; limit.value = 12
})
function hasQuote(row: SourceRecord, value: string) {
  return row.snippets.some(quote => quote.text === value.trim())
}
function toResume(id: string) { return { name: 'resumes', query: { id, fromTalent: props.detail.id } } }
</script>

<template>
  <div class="source-page">
    <section class="source-section" aria-label="关联简历">
      <header class="section-heading"><h3>关联简历</h3><span>{{ detail.sources.length }} 份</span></header>
      <p v-if="!detail.sources.length" class="empty">暂无有效关联简历。</p>
      <ul v-else class="resume-files">
        <li v-for="source in detail.sources" :key="source.resumeId">
          <Document class="file-icon" aria-hidden="true" />
          <div class="file-main">
            <RouterLink :to="toResume(source.resumeId)" class="file-name">{{ source.fileName || '简历 #' + source.resumeId }}</RouterLink>
            <small>{{ source.isPrimary ? '主简历' : '补充简历' }} · 简历 #{{ source.resumeId }} · 修订 {{ source.revision }}</small>
          </div>
          <RecordStatus :status="resumeStatusLabels[source.status]" />
          <RouterLink :to="toResume(source.resumeId)" class="file-open" :aria-label="'查看简历 #' + source.resumeId">
            查看简历<ArrowRight aria-hidden="true" />
          </RouterLink>
        </li>
      </ul>
    </section>

    <p v-if="profileError" class="empty error" role="alert">
      {{ profileError }} <button class="text-button" type="button" @click="$emit('retry')">重新加载</button>
    </p>
    <p v-else-if="!portrait" class="empty" role="status">正在读取画像证据…</p>
    <p v-else-if="!current" class="empty" role="status">
      画像{{ talentProfileStatus(portrait.state).status }}。{{ portrait.message || '当前没有可查阅的发布证据。' }}
    </p>
    <template v-else>
      <section class="source-section ledger" aria-label="证据明细">
        <header class="section-heading"><h3>证据明细</h3><span>画像第 {{ current.profileVersion }} 版</span></header>
        <div v-if="records.length" class="tools">
          <label class="search-field"><Search aria-hidden="true" />
            <input v-model="query" type="search" aria-label="查找来源与证据" placeholder="查找事实、原文或文件名" />
          </label>
          <select v-model="category" aria-label="筛选证据类别">
            <option value="">全部类别</option>
            <option v-for="[key, label] in usedCategories" :key="key" :value="key">{{ label }}</option>
          </select>
        </div>
        <div v-if="records.length" role="status" class="result-count">共 {{ filtered.length }} 条明细<span v-if="filtered.length > limit"> · 已显示 {{ visible.length }} 条</span></div>
        <p v-if="!records.length" class="empty">该版画像尚无可定位的证据明细。</p>
        <div v-else-if="!visible.length" class="empty">没有匹配的证据。<button type="button" class="text-button" @click="query = ''; category = ''">清空筛选</button></div>
        <details v-for="row in visible" :key="row.key" class="source-record">
          <summary>
            <span class="record-head">
              <span class="record-title">{{ row.title }}</span>
              <small v-if="row.ref">{{ sourceTypeLabels[row.ref.sourceType] }} #{{ row.ref.recordId }} · 简历 #{{ row.ref.resumeId }} · 修订 {{ row.ref.revision }}</small>
              <small v-else>本版画像说明</small>
            </span>
            <span class="record-topics">{{ row.topics.slice(0, 2).map(key => categories[key]).join(' · ') }}<template v-if="row.topics.length > 2"> +{{ row.topics.length - 2 }}</template></span>
            <ArrowRight class="chevron" aria-hidden="true" />
          </summary>
          <div class="record-body">
            <ul class="row-topics" aria-label="相关类别">
              <li v-for="topic in row.topics" :key="topic" :data-topic="topic">{{ categories[topic] }}</li>
            </ul>
            <p v-if="row.ref" class="locator">
              <RouterLink v-if="sources.has(row.ref.resumeId)" :to="toResume(row.ref.resumeId)">
                {{ sources.get(row.ref.resumeId)?.fileName || '简历 #' + row.ref.resumeId }}
              </RouterLink>
              <span v-else>简历 #{{ row.ref.resumeId }}</span>
              <span>修订 {{ row.ref.revision }} · {{ row.ref.sourceType }} #{{ row.ref.recordId }}</span>
            </p>
            <div v-if="row.snippets.length" class="originals">
              <h4>原文片段</h4>
              <figure v-for="quote in row.snippets" :key="quote.text">
                <blockquote>{{ quote.text }}</blockquote>
                <figcaption v-if="row.snippets.length > 1">关联事实 · {{ quote.related.join('、') }}</figcaption>
              </figure>
            </div>
            <h4>相关事实</h4>
            <ul class="fact-list">
              <li v-for="fact in row.facts" :key="fact.key">
                <strong>{{ fact.title === row.title ? fact.origin : fact.title }}</strong>
                <span v-if="fact.title !== row.title" class="fact-origin">{{ fact.origin }}</span>
                <span v-if="fact.topics.includes('historical')" class="fact-origin">历史补充</span>
                <p v-if="factDescription(row, fact)">{{ factDescription(row, fact) }}</p>
                <dl v-if="fact.fields.length" class="field-list">
                  <div v-for="field in fact.fields" :key="field.label + field.value">
                    <dt>{{ field.label }}</dt>
                    <dd><a v-if="field.href" :href="field.href" target="_blank" rel="noopener noreferrer">{{ field.value }} ↗</a><template v-else>{{ hasQuote(row, field.value) ? '见本条原文' : field.value }}</template></dd>
                  </div>
                </dl>
              </li>
            </ul>
            <template v-if="row.catalogs.length">
              <h4>知识库依据</h4>
              <ul class="catalog-list" aria-label="知识库依据">
                <li v-for="entry in row.catalogs" :key="entry.key">{{ entry.label }} <small>· {{ entry.related.join('、') }}</small></li>
              </ul>
            </template>
          </div>
        </details>
        <button v-if="filtered.length > limit" type="button" class="register-button load-more" @click="limit += 12">显示更多证据</button>
      </section>
      <details v-if="$slots.coverage && current.dimensions?.length" class="source-section coverage">
        <summary><span>七维证据覆盖</span><ArrowRight class="chevron" aria-hidden="true" /></summary>
        <slot name="coverage" />
      </details>
    </template>
  </div>
</template>

<style scoped>
.source-page { display: grid; gap: 16px; min-width: 0; color: var(--ink); }
.source-section { min-width: 0; padding: 16px 18px; border: 1px solid var(--rule); border-radius: 9px; background: var(--paper); }
.section-heading, .coverage > summary { display: flex; align-items: baseline; justify-content: space-between; gap: 8px; }
.section-heading h3, .record-body h4, .fact-list p, .locator { margin: 0; }
.section-heading > span, .file-main small, .record-head small, .record-topics, .result-count, .locator, figcaption { color: var(--quiet); font-size: var(--font-size-caption); }
.resume-files, .fact-list, .catalog-list { padding: 0; margin: 0; list-style: none; }
.resume-files > li { display: flex; align-items: center; gap: 10px; padding: 12px 0; border-top: 1px solid var(--soft-rule); }
.resume-files { margin-top: 12px; }
.resume-files > li:last-child { padding-bottom: 0; }
.file-icon { width: 22px; height: 22px; flex: none; color: var(--candidate-teal); }
.file-main { flex: 1; display: grid; gap: 3px; min-width: 0; }
.file-name, .file-open, .locator a, .field-list a { color: var(--accent); text-decoration-thickness: 1px; text-underline-offset: 3px; overflow-wrap: anywhere; }
.file-name { font-weight: var(--font-weight-semibold); }
.file-open { display: inline-flex; align-items: center; gap: 2px; white-space: nowrap; font-size: var(--font-size-meta); }
.file-open svg { width: 12px; }
.tools { display: flex; flex-wrap: wrap; gap: 8px; margin: 15px 0 6px; }
.tools select, .search-field { min-height: 36px; padding: 5px 9px; border: 1px solid var(--control-border); color: var(--ink); border-radius: 5px; background: var(--paper); font-size: var(--font-size-meta); }
.search-field { display: flex; align-items: center; flex: 1 1 176px; gap: 7px; min-width: 0; }
.search-field svg { width: 16px; color: var(--quiet); }
.search-field input { min-width: 0; width: 100%; background: transparent; color: var(--ink); border: 0; outline: 0; }
.search-field:focus-within, .tools select:focus-visible, .source-page summary:focus-visible { outline: 2px solid var(--focus); outline-offset: 2px; }
.result-count { margin: 8px 0; }
.source-record { border-top: 1px solid var(--soft-rule); }
.source-record > summary, .coverage > summary { display: flex; align-items: center; min-height: 44px; gap: 10px; cursor: pointer; list-style: none; }
.source-page summary::-webkit-details-marker { display: none; }
.record-head { display: grid; flex: 1; min-width: 0; gap: 2px; padding: 8px 0; }
.record-title { font-size: var(--font-size-subheading); font-weight: var(--font-weight-semibold); overflow-wrap: anywhere; }
.record-topics { text-align: end; max-width: 35%; color: var(--candidate-teal); }
.chevron { flex: none; width: 14px; color: var(--quiet); }
details[open] > summary > .chevron { transform: rotate(90deg); }
.record-body { display: grid; gap: 8px; min-width: 0; padding: 4px 0 17px; overflow-wrap: anywhere; }
.locator { display: flex; gap: 3px 8px; flex-wrap: wrap; }
.row-topics { display: flex; flex-wrap: wrap; gap: 4px; list-style: none; padding: 0; margin: 0; }
.row-topics li { padding: 2px 6px; border-radius: 4px; background: var(--desk); color: var(--candidate-teal); font-size: var(--font-size-caption); }
.row-topics :is([data-topic="risk"], [data-topic="historical"]) { color: var(--candidate-orange); background: #fff5e9; }
.row-topics [data-topic="catalog"] { color: var(--candidate-purple); background: #f3eff9; }
.originals { display: grid; gap: 7px; margin: 4px 0 7px; }
.originals figure { margin: 0; padding: 8px 11px; border-inline-start: 2px solid var(--candidate-teal); background: var(--desk); }
blockquote { margin: 0; white-space: pre-line; }
figcaption { margin-block-start: 4px; }
.fact-list { display: grid; gap: 8px; }
.fact-list > li { padding-inline-start: 10px; border-inline-start: 2px solid var(--rule); }
.fact-origin { display: inline; margin-inline-start: 6px; color: var(--candidate-teal); font-size: var(--font-size-caption); }
.fact-list strong { font-size: var(--font-size-meta); }
.fact-list p, .field-list, .catalog-list { margin-top: 3px; font-size: var(--font-size-meta); }
.field-list { margin-bottom: 0; }
.field-list > div { display: flex; flex-wrap: wrap; align-items: baseline; column-gap: 8px; }
.field-list dt { color: var(--quiet); } .field-list dd { margin: 0; white-space: pre-line; }
.catalog-list { color: var(--candidate-purple); }
.catalog-list small { color: var(--quiet); font-size: var(--font-size-caption); }
.empty { margin: 12px 0; color: var(--quiet); } .error { color: var(--candidate-red); }
.load-more { margin: 10px auto 0; display: block; }
.coverage > summary { justify-content: space-between; min-height: 24px; font-size: var(--font-size-subheading); font-weight: var(--font-weight-semibold); }
.coverage[open] > summary { margin-bottom: 12px; }
@media (max-width: 600px) {
  .source-section { padding: 12px; }
  .resume-files > li { flex-wrap: wrap; gap: 6px; }
  .file-main { flex-basis: calc(100% - 36px); }
  .resume-files .file-open { margin-left: auto; min-height: 32px; }
  .record-topics { display: none; }
}
</style>
