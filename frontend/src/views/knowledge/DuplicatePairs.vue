<script setup lang="ts">
import { ref, watch } from 'vue'
import { catalogs, type Reference } from '../../api/knowledge'
import { decidePair, queryPairs, type Pair, type PairAction, type Pairs } from '../../api/governance'
import { apiErrorMessage } from '../../api/client'
defineEmits<{ open: [term: Reference] }>()
const cat = ref(''),
  page = ref(1),
  tick = ref(0),
  selection = ref<Pair[]>([]),
  rows = ref<Pairs>()
const error = ref(''),
  note = ref(''),
  busy = ref(false)
const actions = { keep: '保留独立', related: '标为相关', merge: '归一合并' }
watch(cat, () => {
  page.value = 1
})
watch(
  [cat, page, tick],
  async (_, __, cleanup) => {
    const ctrl = new AbortController()
    cleanup(() => ctrl.abort())
    selection.value = []
    rows.value = undefined
    try {
      const result = await queryPairs({ catalog: cat.value, pageNo: page.value, pageSize: 20 }, ctrl.signal)
      if (!ctrl.signal.aborted) {
        rows.value = result
        page.value = Math.min(page.value, Math.max(1, Math.ceil(result.total / 20)))
      }
    } catch (e) {
      if (!ctrl.signal.aborted) error.value = apiErrorMessage(e, '加载同库问题失败')
    }
  },
  { immediate: true },
)
async function apply(items: Pair[], action: PairAction['action'], reverse = false) {
  const first = items[0]
  if (!first || busy.value) return
  const effect =
    action === 'merge'
      ? '将「' +
        (reverse ? first.right : first.left).label +
        '」归一到「' +
        (reverse ? first.left : first.right).label +
        '」，等价关系可满足推荐硬条件'
      : actions[action] + '，涉及 ' + items.length + ' 组词条'
  if (!window.confirm(effect + '。确认继续？')) return
  busy.value = true
  error.value = ''
  let done = 0
  try {
    for (const item of items) {
      await decidePair({
        id: item.id,
        action,
        reverse,
        reason: actions[action] + '，经同库词条核对',
        requestKey: crypto.randomUUID(),
      })
      done++
    }
  } catch (e) {
    error.value = apiErrorMessage(e, '操作失败，请检查剩余问题')
  } finally {
    note.value = '已处理 ' + done + ' 组'
    busy.value = false
    tick.value++
  }
}
</script>
<template>
  <div class="kb-toolbar">
    <select v-model="cat" aria-label="同库分类">
      <option value="">全部知识库</option>
      <option v-for="(label, key) in catalogs" :key="key" :value="key">{{ label }}</option>
    </select>
    <button
      v-for="action in ['position', 'certificate'].includes(cat || '') ? (['keep'] as const) : (['keep', 'related'] as const)"
      :key="action"
      class="kb-link"
      :disabled="
        busy ||
        !selection.length ||
        (action === 'related' && selection.some(item => ['position', 'certificate'].includes(item.catalog)))
      "
      @click="apply(selection, action)"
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
          <th>选择</th>
          <th>词库</th>
          <th>词条 A</th>
          <th>词条 B</th>
          <th>复核依据</th>
          <th>等价合并</th>
        </tr>
      </thead>
      <tbody>
        <tr v-for="item in rows?.list" :key="item.id">
          <td>
            <input v-model="selection" type="checkbox" :value="item" :aria-label="'选择' + item.left.label" />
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
            <button class="kb-link" :disabled="busy" @click="apply([item], 'merge')">归一到 B</button>
            <button class="kb-link" :disabled="busy" @click="apply([item], 'merge', true)">归一到 A</button>
            </template>
            <small v-else>通过证书详情维护别名</small>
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
</template>
