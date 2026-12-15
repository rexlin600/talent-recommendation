<script setup lang="ts">
import { computed, ref } from 'vue'
import { catalogs, relationLabels, relationTypes, type Directory, type Reference } from '../../api/knowledge'

const props = withDefaults(defineProps<{ row: Directory['list'][number]; previewSize?: number }>(), { previewSize: 2 })
const emit = defineEmits<{ open: [term: Reference]; children: [] }>()
const expanded = ref<Record<string, boolean>>({})
const directChildren = computed(() => props.row.catalog === 'language' ? props.row.relations.direct_children : undefined)

type Target = Reference & { label: string }
const groups = computed(() => {
  const { relations, rules } = props.row
  const byType = new Map<string, Map<string, Target>>()
  function targets(type: string) {
    if (!byType.has(type)) byType.set(type, new Map())
    return byType.get(type)!
  }
  for (const [field, type] of Object.entries(relationTypes)) {
    const link = relations[field]
    if (!link?.refs.length) continue
    const { catalog } = link
    link.refs.forEach((id, i) => {
      const reference = String(id)
      const label = String(link.labels?.[i] || id)
      targets(type).set(catalog + ':' + reference, { catalog, reference, label })
    })
  }
  // 特殊规则可以补充或停用同一条关系，不能重复计数。
  for (const { relation, catalog, ref, enabled, label } of rules) {
    const group = targets(relation)
    const reference = String(ref)
    const key = catalog + ':' + reference
    if (enabled === false) group.delete(key)
    else if (!group.has(key)) group.set(key, { catalog, reference, label: String(label || reference) })
  }
  return Array.from(byType, ([type, group]) => ({
    type,
    label:
      props.row.catalog === 'language' && type === 'EQUIVALENT' ? '标准引用' : relationLabels[type] || type,
    items: [...group.values()],
  })).filter(group => group.items.length)
})
</script>

<template>
  <dl v-if="groups.length || row.childCount" class="relations">
    <template v-if="row.childCount">
      <dt data-relation="NARROWER">下级</dt>
      <dd>
        <template v-for="(reference, i) in directChildren?.refs" :key="reference">
          <span v-if="i">、</span><button
            type="button"
            class="kb-link target"
            :title="String(reference)"
            @click="emit('open', { catalog: row.catalog, reference: String(reference) })"
          >{{ directChildren?.labels?.[i] || reference }}</button>
        </template>
        <button
          v-if="!directChildren?.refs.length || row.childCount > directChildren.refs.length"
          type="button"
          class="kb-link children"
          :class="{ more: directChildren?.refs.length }"
          :aria-label="'查看' + row.label + '的' + row.childCount + '个下级' + catalogs[row.catalog]"
          @click="emit('children')"
        >
          {{ directChildren?.refs.length ? '查看全部 ' : '' }}{{ row.childCount.toLocaleString('zh-CN') }} 个{{ catalogs[row.catalog] }} ›
        </button>
      </dd>
    </template>
    <template v-for="{ type, label, items } in groups" :key="type">
      <dt :data-relation="type">{{ label }}</dt>
      <dd>
        <template
          v-for="(item, i) in expanded[type] ? items : items.slice(0, previewSize)"
          :key="item.catalog + item.reference"
        >
          <span v-if="i">、</span
          ><button
            type="button"
            class="kb-link target"
            :title="catalogs[item.catalog] + ' · ' + item.reference"
            @click="emit('open', { catalog: item.catalog, reference: item.reference })"
          >
            {{ item.label }}
            <span v-if="row.catalog === 'language' && item.label !== item.reference" class="relation-code">{{
              item.reference
            }}</span>
          </button>
        </template>
        <button
          v-if="items.length > previewSize"
          type="button"
          class="kb-link more"
          :aria-expanded="!!expanded[type]"
          :aria-label="
            (expanded[type] ? '收起' : '展开') + row.label + '的' + label + '（共' + items.length + '项）'
          "
          @click="expanded[type] = !expanded[type]"
        >
          {{ expanded[type] ? '收起' : '+' + (items.length - previewSize) }}
        </button>
      </dd>
    </template>
  </dl>
  <span v-else class="empty">—</span>
</template>

<style scoped>
.relations {
  display: grid;
  grid-template-columns: max-content minmax(0, 1fr);
  gap: 4px 8px;
  align-items: baseline;
  margin: 0;
}
dt {
  justify-self: start;
  color: var(--candidate-blue);
  background: color-mix(in srgb, currentColor 9%, var(--paper));
  font-size: var(--font-size-meta);
  font-weight: var(--font-weight-semibold);
  line-height: var(--line-height-compact);
  border-radius: 3px;
  padding: 3px 6px;
}
dt[data-relation='BROADER'],
dt[data-relation='NARROWER'] {
  color: var(--accent);
}
dt[data-relation='EQUIVALENT'] {
  color: var(--candidate-purple);
}
dt[data-relation='IMPLIES'] {
  color: var(--candidate-orange);
}
dd {
  margin: 0;
}
.children {
  padding: 0;
}
.target {
  display: inline;
  padding: 0;
  color: var(--ink);
  font-weight: var(--font-weight-regular);
  text-align: left;
  overflow-wrap: anywhere;
}
.target:is(:hover, :focus-visible) {
  color: var(--accent);
  text-decoration: underline;
}
.more {
  padding: 1px 4px;
  margin-left: 4px;
  white-space: nowrap;
}
.empty {
  color: var(--quiet);
}
</style>
