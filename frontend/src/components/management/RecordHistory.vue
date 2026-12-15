<script setup lang="ts">
import { dateLabel, type History } from '../../domain/recruitment'
defineProps<{ history: History[] }>()
</script>

<template>
  <div v-if="history.length" class="detail-table-wrap">
    <table class="detail-table" aria-label="操作记录">
      <thead>
        <tr>
          <th scope="col">时间</th>
          <th scope="col">操作人</th>
          <th scope="col">动作</th>
          <th scope="col">说明 / 结果</th>
        </tr>
      </thead>
      <tbody>
        <tr v-for="(item, index) in [...history].reverse()" :key="index">
          <td>
            <time :datetime="item.at">{{ dateLabel(item.at) }}</time>
          </td>
          <td>{{ item.actor || '本地记录' }}</td>
          <td>
            <strong>{{ item.action }}</strong>
          </td>
          <td>
            <div v-if="item.reason">{{ item.reason }}</div>
            <small v-if="item.result">{{ item.result }}</small>
          </td>
        </tr>
      </tbody>
    </table>
  </div>
  <p v-else class="secondary">暂无操作记录</p>
</template>
