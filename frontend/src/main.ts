import { createPinia } from 'pinia'
import { createApp } from 'vue'
import WorkbenchLayout from './layouts/WorkbenchLayout.vue'
import { router } from './router'
import './styles/typography.css'
import './styles/base.css'
import './styles/management.css'

createApp(WorkbenchLayout).use(createPinia()).use(router).mount('#app')
