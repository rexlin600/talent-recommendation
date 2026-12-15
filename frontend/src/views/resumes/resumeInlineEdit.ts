import type { InjectionKey, Ref } from 'vue'
import type { ResumeProfile } from '../../api/resumes'

export const resumeInlineEdit: InjectionKey<{
  draft: Ref<ResumeProfile>
  sections: Ref<readonly (keyof ResumeProfile)[]>
  busy: Ref<boolean>
  formId: string
  experienceFacts?: boolean
}> = Symbol('resumeInlineEdit')
