<script setup lang="ts">
import { selectRowControl } from './selectRow'
import { ref, watch } from 'vue'
import DecisionConfirmation from './DecisionConfirmation.vue'
import { catalogs, newRequestKey, type Reference } from '../../api/knowledge'
import type { CatalogName } from '../../api/mappings'
import { decidePair, queryPairs, type Pair, type PairAction, type Pairs } from '../../api/governance'
import { apiErrorMessage } from '../../api/client'
defineEmits<{ open: [term: Reference] }>()
const { catalog: cat } = defineProps<{ catalog: CatalogName }>()
const page = ref(1),
  tick = ref(0),
  selection = ref<Pair[]>([]),
  rows = ref<Pairs>()
const error = ref(''),
  note = ref(''),
  busy = ref(false)
const actions = { keep: '保留独立', related: '标为相关', merge: '归一合并' }
watch(
  [() => cat, page, tick],
  async (_, __, cleanup) => {
    const ctrl = new AbortController()
    cleanup(() => ctrl.abort())
    selection.value = []
    rows.value = undefined
    try {
      const result = await queryPairs({ catalog: cat, pageNo: page.value, pageSize: 20 }, ctrl.signal)
      if (!ctrl.signal.aborted) {
        rows.value = { ...result, list: result.list.filter(item => item.catalog === cat) }
        page.value = Math.min(page.value, Math.max(1, Math.ceil(result.total / 20)))
      }
    } catch (e) {
      if (!ctrl.signal.aborted) error.value = apiErrorMessage(e, '加载同库问题失败')
    }
  },
  { immediate: true },
)
const review = ref<{ items: Pair[]; action: PairAction['action']; reverse: boolean }>()
const reason = ref('')
function begin(items: Pair[], action: PairAction['action'], reverse = false) {
  if (!items.length || busy.value || items.some(item => item.catalog !== cat)) return
  reason.value = ''
  review.value = { items: [...items], action, reverse }
}
async function apply() {
  if (!review.value || busy.value) return
  const { items, action, reverse } = review.value
  busy.value = true
  error.value = ''
  let done = 0
  try {
    for (const item of items) {
      await decidePair({
        id: item.id,
        action,
        reverse,
        reason: reason.value.trim() || actions[action] + '，经同库词条核对',
        requestKey: newRequestKey(),
      })
      done++
    }
  } catch (e) {
    error.value = apiErrorMessage(e, '操作失败，请检查剩余问题')
  } finally {
    note.value = '已处理 ' + done + ' 组'
    review.value = undefined
    busy.value = false
    tick.value++
  }
}
</script>
<template>
  <div class="kb-toolbar">
    <span>知识库：{{ catalogs[cat] }}</span>
    <button
      v-for="action in ['position', 'certificate'].includes(cat || '')
        ? (['keep'] as const)
        : (['keep', 'related'] as const)"
      :key="action"
      class="kb-link"
      :disabled="
        busy ||
        !selection.length ||
        (action === 'related' && selection.some(item => ['position', 'certificate'].includes(item.catalog)))
      "
      @click="begin(selection, action)"
    >
      {{ actions[action] }}（{{ selection.length }}）
    </button>
    <span role="status">{{ note }}</span>
  </div>
  <p v-if="error" role="alert" class="kb-error">{{ error }}</p>
  <div class="kb-scroll">
    <table class="kb-table">
      <thead>
        <tr>
          <th class="pair-selection" scope="col">选择</th>
          <th>词库</th>
          <th>词条 A</th>
          <th>词条 B</th>
          <th>复核依据</th>
          <th>等价合并</th>
        </tr>
      </thead>
      <tbody>
        <tr v-for="item in rows?.list" :key="item.id" @click="selectRowControl">
          <td class="pair-selection">
            <input v-model="selection" type="checkbox" data-row-select :disabled="busy" :value="item" :aria-label="'选择' + item.left.label" />
          </td>
          <td>{{ catalogs[item.catalog] }}</td>
          <td v-for="side in [item.left, item.right]" :key="side.reference">
            <button
              class="kb-link"
              @click="$emit('open', { catalog: item.catalog, reference: side.reference })"
            >
              {{ side.label }}</button
            ><small>{{ side.reference }} {{ side.qualifier }}</small>
          </td>
          <td>{{ item.reason }}</td>
          <td>
            <template v-if="!['position', 'certificate', 'skill'].includes(item.catalog)">
              <button class="kb-link" :disabled="busy" @click="begin([item], 'merge')">归一到 B</button>
              <button class="kb-link" :disabled="busy" @click="begin([item], 'merge', true)">归一到 A</button>
            </template>
            <small v-else>通过{{ catalogs[item.catalog] }}详情维护别名</small>
          </td>
        </tr>
      </tbody>
    </table>
    <p v-if="!rows?.list.length && !error" class="kb-empty">
      {{ rows ? '暂无需人工确认的同库关系。' : '正在读取同库问题…' }}
    </p>
  </div>
  <footer v-if="rows" class="kb-pager">
    共 {{ rows.total }} 组<button :disabled="page === 1" @click="page--">上一页</button>{{ page
    }}<button :disabled="page * 20 >= rows.total" @click="page++">下一页</button>
  </footer>
  <DecisionConfirmation
    v-if="review"
    :title="actions[review.action]"
    :subtitle="'同库词对 · ' + review.items.length + ' 组'"
    :confirm-label="'确认' + actions[review.action]"
    :busy="busy"
    @close="review = undefined"
    @confirm="apply"
  >
    <p v-if="review.action === 'merge'">归一后，等价关系可满足推荐硬条件。请核对归一方向和适用范围。</p>
    <article v-for="item in review.items" :key="item.id">
      <dl class="entry-context pair">
        <div
          v-for="(side, index) in review.reverse ? [item.right, item.left] : [item.left, item.right]"
          :key="side.reference"
        >
          <dt>
            {{ review.action === 'merge' ? (index ? '归一目标' : '原词条') : index ? '词条 B' : '词条 A' }}
          </dt>
          <dd>{{ side.label }}</dd>
          <small>{{ side.reference }} {{ side.qualifier }}</small>
        </div>
      </dl>
      <small>{{ catalogs[item.catalog] }} · {{ item.reason }}</small>
    </article>
    <template #settings>
      <label class="form-field">
        <span>操作说明</span>
        <input
          v-model="reason"
          :disabled="busy"
          maxlength="1000"
          :placeholder="actions[review.action] + '，经同库词条核对'"
        />
      </label>
    </template>
  </DecisionConfirmation>
</template>
<style scoped>
.kb-table .pair-selection {
  inline-size: 32px;
  min-inline-size: 32px;
  max-inline-size: 32px;
  padding-inline: 0;
  text-align: center;
  vertical-align: top;
}
.pair-selection input { margin: 0; accent-color: var(--accent); }

.pair {
  grid-template-columns: repeat(2, minmax(0, 1fr));
  margin-bottom: 4px;
}
</style>
