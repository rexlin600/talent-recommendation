<script setup lang="ts">
defineProps<{ labels: string[] }>()

// Published portraits can carry earlier display names for the same rule.
const tones: Record<string, string> = {
  GAP期长: 'gap',
  履历空档: 'gap',
  时间冲突: 'conflict',
  时间或经历冲突: 'conflict',
  教育经历时间重叠: 'conflict',
  经历时间重叠: 'conflict',
  '跨行/跨岗': 'career-change',
  跨行业: 'career-change',
  频繁跳槽: 'short-tenure',
  频繁跳槽提示: 'short-tenure',
  项目任职日期矛盾: 'conflict',
  至今日期矛盾: 'conflict',
  任职性质矛盾: 'conflict',
  披露证照已到期: 'short-tenure',
}
</script>

<template>
  <ul v-if="labels.length" class="talent-risk-tags" aria-label="命中规则">
    <li v-for="label in labels" :key="label" :data-tone="tones[label]">{{ label }}</li>
  </ul>
</template>

<style scoped>
.talent-risk-tags {
  display: flex;
  flex-wrap: wrap;
  align-items: flex-start;
  gap: 5px;
  min-width: 0;
  margin: 0;
  padding: 0;
  list-style: none;
}
.talent-risk-tags li {
  --tone: var(--quiet);
  max-width: 100%;
  padding: 2px 8px;
  border: 1px solid var(--tone);
  border-radius: 999px;
  color: #fff;
  background: var(--tone);
  font-size: var(--font-size-meta);
  font-weight: var(--font-weight-semibold);
  line-height: var(--line-height-body);
  overflow-wrap: anywhere;
}
li[data-tone='gap'] {
  --tone: var(--candidate-blue);
}
li[data-tone='conflict'] {
  --tone: var(--candidate-red);
}
li[data-tone='career-change'] {
  --tone: var(--candidate-purple);
}
li[data-tone='short-tenure'] {
  --tone: var(--candidate-orange);
}
</style>
