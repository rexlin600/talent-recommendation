<script setup lang="ts">
import { computed } from 'vue'
import CredentialProficiencyEditor from './CredentialProficiencyEditor.vue'
import {
  availability,
  credentialFields,
  degrees,
  historyFields,
  profileGroups,
  type Profile,
} from '../../domain/recruitment'

const props = defineProps<{ only?: keyof Profile }>()
const model = defineModel<Profile>({ required: true })
const groups = computed(() =>
  props.only
    ? profileGroups.flatMap(group => {
        const fields = group.fields.filter(field => field.key === props.only)
        return fields.length ? [{ ...group, fields }] : []
      })
    : profileGroups,
)
const extended = [...historyFields, ...credentialFields, 'selfReview']
const hints: Partial<Record<keyof Profile, string>> = {
  work: '每行一段，按 时间 | 公司 | 岗位 | 职责：… | 工作内容：…；… | 工作成果：… 填写',
  education: '每行一段，按 时间 | 学校 | 学历 | 专业 填写',
  projects: '每行一段，按 时间 | 项目名称 | 角色 | 职责：… | 项目内容：…；… | 项目成果：… 填写',
  certificates: '每行一项，可填写 证书名称 | 状态 | 有效期：YYYY.MM',
  languages: '每行一项，可填写 语言 | 水平',
}
const numberFields = ['years', 'age']
</script>

<template>
  <section v-for="group in groups" :key="group.title" class="detail-section">
    <h3 v-if="!only">{{ group.title }}</h3>
    <div class="form-grid">
      <template v-for="field in group.fields" :key="field.key">
        <CredentialProficiencyEditor
          v-if="field.key === 'skills' || field.key === 'tools'"
          v-model="model[field.key]"
          :kind="field.key"
          class="full-field"
        />
        <label v-else class="form-field" :class="{ 'full-field': only || extended.includes(field.key) }">
          <span>{{ field.label }}<template v-if="field.key === 'name'"> *</template></span>
          <textarea
            v-if="extended.includes(field.key)"
            v-model="model[field.key]"
            rows="3"
            :placeholder="hints[field.key]"
          />
          <select
            v-else-if="field.key === 'availability' || field.key === 'degree'"
            v-model="model[field.key]"
          >
            <option value="">请选择</option>
            <option
              v-if="
                model[field.key] &&
                !(field.key === 'degree' ? degrees : availability).includes(model[field.key])
              "
            >
              {{ model[field.key] }}
            </option>
            <option v-for="option in field.key === 'degree' ? degrees : availability" :key="option">
              {{ option }}
            </option>
          </select>
          <input
            v-else-if="numberFields.includes(field.key)"
            :value="model[field.key]"
            type="number"
            min="0"
            :step="field.key === 'age' ? 1 : 'any'"
            @input="model[field.key] = ($event.target as HTMLInputElement).value"
          />
          <input
            v-else
            v-model="model[field.key]"
            :required="field.key === 'name'"
            :type="field.key === 'email' ? 'email' : 'text'"
          />
        </label>
      </template>
    </div>
  </section>
</template>
