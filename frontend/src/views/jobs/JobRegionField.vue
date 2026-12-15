<script setup lang="ts">
import { computed } from 'vue'
import type { JobRecordFields } from '../../api/jobs'
import type { RegionOption } from '../../api/regions'
import RegionPicker from '../../components/management/RegionPicker.vue'
import { regionLabel } from './jobProfileFields'

const props = defineProps<{ row: JobRecordFields }>()
const code = computed(() =>
  String(props.row.districtCode || props.row.cityCode || props.row.provinceCode || ''),
)

function choose(path: RegionOption[], enteredName?: string) {
  for (const [index, part] of ['province', 'city', 'district'].entries()) {
    const item = path.find(option => option.levelNo === index + 1)
    props.row[part + 'Name'] = item?.name ?? null
    props.row[part + 'Code'] = item?.code ?? null
  }
  props.row.workCity = enteredName || path.map(option => option.name).join('/') || null
}
</script>

<template>
  <RegionPicker label="工作地区" :value="regionLabel(row)" :code="code" @change="choose" />
</template>
