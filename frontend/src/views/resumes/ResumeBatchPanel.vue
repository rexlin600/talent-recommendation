<script setup lang="ts">
import { parsingApi } from '../../api/parsing'
import { computed, nextTick, onMounted, onUnmounted, ref, watch } from 'vue'
import {
  resumeChannelLabels,
  resumeStatusLabels,
  type BatchDetail,
  type BatchSummary,
} from '../../api/resumes'
import { apiErrorMessage } from '../../api/client'
import RecordDrawer from '../../components/management/RecordDrawer.vue'
import RecordStatus from '../../components/management/RecordStatus.vue'
import RecordTime from '../../components/management/RecordTime.vue'
import { resumeConstructionPathLabel } from './resumePresentation'

const props = defineProps<{ receipt?: BatchDetail; batchId: string; focusResumeId?: string }>()
const emit = defineEmits<{ close: []; selectBatch: [id: string]; openResume: [resumeId: string] }>()
const labels = { uploading: '上传中', complete: '接入完成', interrupted: '已中断' }
const outcomes = { new: '新建人才', existing: '关联现有人才' }
const tones = { uploading: 'progress', complete: 'positive', interrupted: 'warning' }
const pageSize = 10
const pollMs = 2500

const page = defineModel<number>('page', { required: true })
const immediateReceipt = computed(() =>
  props.receipt?.id === (props.batchId || null) ? props.receipt : undefined,
)
const records = ref<BatchSummary[]>([])
const total = ref(0)
const detail = ref<BatchDetail | undefined>(props.receipt)
const loading = ref(false)
const error = ref('')
const listHeading = ref<HTMLElement>()
const detailHeading = ref<HTMLElement>()
let request: AbortController | undefined
let timer: ReturnType<typeof setTimeout> | undefined

const pageCount = computed(() => Math.max(1, Math.ceil(total.value / pageSize)))
const showingDetail = computed(() => Boolean(props.batchId || immediateReceipt.value))
const active = computed(() =>
  props.batchId
    ? detail.value?.state === 'uploading' ||
      detail.value?.items.some(item => item.status === 1 || item.status === 2)
    : records.value.some(record => record.state === 'uploading'),
)

function clearPoll() {
  clearTimeout(timer)
  timer = undefined
}

function schedulePoll() {
  clearPoll()
  if (!error.value && active.value && document.visibilityState === 'visible') {
    timer = setTimeout(() => void load(true), pollMs)
  }
}

async function load(background = false) {
  if (background && document.visibilityState !== 'visible') return
  clearPoll()
  request?.abort()
  const controller = new AbortController()
  request = controller
  const id = props.batchId
  const requestedPage = page.value
  if (!id && immediateReceipt.value) return
  if (!background) loading.value = true
  error.value = ''
  try {
    if (id) {
      const result = await parsingApi.batch('resume', id, controller.signal)
      if (request === controller) {
        const receipt = immediateReceipt.value
        const currentItems = new Map(result.items.map(item => [item.ordinal, item]))
        detail.value = receipt
          ? {
              ...receipt,
              ...result,
              items: receipt.items.map(item => {
                const current = currentItems.get(item.ordinal)
                return current ? { ...item, ...current, replayed: item.replayed || current.replayed } : item
              }),
            }
          : result
        if (!background && props.focusResumeId) {
          void nextTick(() =>
            document.getElementById('batch-resume-' + props.focusResumeId)?.focus({ preventScroll: true }),
          )
        }
      }
    } else {
      const result = await parsingApi.batches('resume', requestedPage, pageSize, controller.signal)
      if (request === controller) {
        records.value = result.list
        total.value = result.total
      }
    }
  } catch (cause) {
    if (request === controller && !controller.signal.aborted) {
      error.value = apiErrorMessage(cause, id ? '无法读取批次详情。' : '无法读取接入批次。')
    }
  } finally {
    if (request === controller && !controller.signal.aborted) {
      loading.value = false
      schedulePoll()
    }
  }
}

function visibilityChanged() {
  if (document.visibilityState === 'hidden') clearPoll()
  else if (active.value && !loading.value) void load(true)
}

function openBatch(id: string) {
  emit('selectBatch', id)
}

function returnToList() {
  emit('selectBatch', '')
}

watch(
  [() => props.batchId, page, immediateReceipt],
  ([id], previous) => {
    if (id !== detail.value?.id) detail.value = immediateReceipt.value
    if (previous?.[0] !== undefined && previous[0] !== id) {
      void nextTick(() => (id ? detailHeading.value : listHeading.value)?.focus())
    }
    void load()
  },
  { immediate: true },
)

watch(
  () => props.focusResumeId,
  id => {
    if (!id) return
    document.getElementById('batch-resume-' + id)?.focus({ preventScroll: true })
    void load(Boolean(detail.value))
  },
  { flush: 'post' },
)

onMounted(() => document.addEventListener('visibilitychange', visibilityChanged))
onUnmounted(() => {
  document.removeEventListener('visibilitychange', visibilityChanged)
  clearPoll()
  request?.abort()
})
</script>

<template>
  <RecordDrawer open :title="showingDetail ? '接入批次详情' : '接入批次'" @close="emit('close')">
    <section class="detail-section" :aria-busy="loading">
      <div v-if="showingDetail" class="detail-section-heading batch-heading">
        <h3 ref="detailHeading" tabindex="-1">{{ batchId ? '批次 #' + batchId : '上传结果' }}</h3>
        <div class="batch-item-actions">
          <button v-if="batchId" type="button" class="text-button" :disabled="loading" @click="load()">
            刷新结果
          </button>
          <button type="button" class="text-button" @click="returnToList">返回批次列表</button>
        </div>
      </div>
      <h3 v-else ref="listHeading" class="sr-only" tabindex="-1">批次记录列表</h3>
      <p v-if="loading && (!showingDetail || !detail)" class="secondary" role="status">正在读取接入批次…</p>
      <p v-if="error" class="register-warning" role="alert">
        {{ error }} <button type="button" class="text-button" @click="load()">重新加载</button>
      </p>

      <template v-if="showingDetail && detail">
        <dl class="detail-facts batch-facts">
          <div>
            <dt>来源渠道</dt>
            <dd>{{ resumeChannelLabels[detail.channelCode] }}</dd>
          </div>
          <div>
            <dt>批次状态</dt>
            <dd>
              <span class="record-status" :data-tone="tones[detail.state]">{{ labels[detail.state] }}</span>
            </dd>
          </div>
          <div>
            <dt>接入时间</dt>
            <dd><RecordTime :value="detail.createdAt" /></dd>
          </div>
          <div>
            <dt>文件总数</dt>
            <dd>{{ detail.fileCount }} 份</dd>
          </div>
          <div>
            <dt>已受理</dt>
            <dd>{{ detail.acceptedCount }} 份</dd>
          </div>
          <div v-if="detail.rejectedCount" class="batch-issue">
            <dt>未受理</dt>
            <dd>{{ detail.rejectedCount }} 份</dd>
          </div>
          <div v-if="detail.sourceLabel">
            <dt>来源备注</dt>
            <dd>{{ detail.sourceLabel }}</dd>
          </div>
        </dl>
        <ul class="drawer-list batch-items" aria-label="批次文件">
          <li v-for="item in detail.items" :key="item.ordinal">
            <div class="batch-item-main">
              <strong>{{ item.fileName }}</strong>
              <small v-if="item.errorMessage" class="batch-issue">{{ item.errorMessage }}</small>
              <small v-else-if="item.replayed">重复复用</small>
              <small v-if="item.talentConstructionPath">
                {{ resumeConstructionPathLabel(item.talentConstructionPath, item.talentOutcome) }}
              </small>
              <small v-else-if="item.status === 3 && !item.talentId">未关联人才</small>
              <small v-if="item.talentId" class="batch-outcome">
                <span>{{ item.talentOutcome ? outcomes[item.talentOutcome] : '已关联人才' }}</span>
                <RouterLink
                  class="text-button"
                  :to="{ name: 'talents', query: { id: item.talentId } }"
                  :aria-label="'查看人才 #' + item.talentId"
                  >#{{ item.talentId }}</RouterLink
                >
              </small>
            </div>
            <div class="batch-item-actions">
              <RecordStatus v-if="item.status" :status="resumeStatusLabels[item.status]" />
              <span v-else class="secondary">{{ item.errorMessage ? '未受理' : '待受理' }}</span>
              <button
                v-if="item.resumeId"
                :id="'batch-resume-' + item.resumeId"
                type="button"
                class="text-button"
                @click="emit('openResume', item.resumeId)"
              >
                查看简历
              </button>
            </div>
          </li>
        </ul>
      </template>

      <template v-else-if="!showingDetail">
        <ul v-if="records.length" class="drawer-list batch-list" aria-label="接入批次">
          <li v-for="item in records" :key="item.id">
            <div class="batch-item-main">
              <strong>{{ resumeChannelLabels[item.channelCode] }} · 批次 #{{ item.id }}</strong>
              <small><RecordTime :value="item.createdAt" /></small>
              <small v-if="item.sourceLabel">{{ item.sourceLabel }}</small>
            </div>
            <div class="batch-item-actions">
              <span class="secondary">{{ item.acceptedCount }}/{{ item.fileCount }} 份已受理</span>
              <span class="record-status" :data-tone="tones[item.state]">{{ labels[item.state] }}</span>
              <button type="button" class="text-button" @click="openBatch(item.id)">查看批次</button>
            </div>
          </li>
        </ul>
        <p v-else-if="!loading && !error" class="secondary">暂无接入批次。</p>
        <nav v-if="total > pageSize" class="batch-pagination" aria-label="批次分页">
          <button type="button" class="register-button" :disabled="loading || page <= 1" @click="page--">
            上一页
          </button>
          <span>第 {{ page }} / {{ pageCount }} 页</span>
          <button
            type="button"
            class="register-button"
            :disabled="loading || page >= pageCount"
            @click="page++"
          >
            下一页
          </button>
        </nav>
      </template>
    </section>
    <template #footer>
      <button type="button" class="register-button" @click="emit('close')">关闭</button>
    </template>
  </RecordDrawer>
</template>

<style scoped>
.batch-heading {
  align-items: center;
}
.batch-facts {
  margin-block: 8px 12px;
}
.batch-list li:first-child {
  border-block-start: 0;
}
.batch-items li,
.batch-list li {
  flex-wrap: wrap;
}
.drawer-list li .batch-item-main {
  flex: 1 1 9rem;
}
.batch-item-actions,
.drawer-list li .batch-item-actions {
  display: flex;
  flex: none;
  flex-wrap: wrap;
  align-items: center;
  gap: 6px 8px;
  max-width: 100%;
}
.batch-item-main .batch-issue {
  color: #863b32;
}
.batch-item-main .batch-outcome {
  display: flex;
  flex-wrap: wrap;
  align-items: baseline;
  gap: 4px 8px;
  color: var(--candidate-green);
}
.batch-outcome .text-button {
  font-size: inherit;
}
</style>
