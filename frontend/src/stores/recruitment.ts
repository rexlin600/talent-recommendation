import { defineStore } from 'pinia'
import { ref, shallowRef } from 'vue'
import { completeProfiles, type Recruitment } from '../domain/recruitment'
import { exampleRecruitment } from '../domain/recruitment-examples'

const dbName = 'talent-recruitment-workbench'
const dataKey = 'recruitment'
type Change = (data: Recruitment) => void

function openDatabase() {
  return new Promise<IDBDatabase>((resolve, reject) => {
    const request = indexedDB.open(dbName, 1)
    request.onupgradeneeded = () => {
      request.result.createObjectStore('workspace').put(exampleRecruitment(), dataKey)
      request.result.createObjectStore('attachments')
    }
    request.onsuccess = () => resolve(request.result)
    request.onerror = () => reject(request.error)
  })
}

function read<T>(request: IDBRequest<T>) {
  return new Promise<T>((resolve, reject) => {
    request.onsuccess = () => resolve(request.result)
    request.onerror = () => reject(request.error)
  })
}

export const useRecruitment = defineStore('recruitment', () => {
  const data = shallowRef<Recruitment>(exampleRecruitment())
  const ready = ref(false)
  const storageError = ref('')
  let opening: Promise<IDBDatabase> | undefined
  const database = () =>
    (opening ??= openDatabase().catch(error => {
      opening = undefined
      throw error
    }))

  async function load() {
    try {
      const db = await database()
      data.value = completeProfiles(
        await read<Recruitment>(db.transaction('workspace').objectStore('workspace').get(dataKey)),
      )
      storageError.value = ''
    } catch {
      storageError.value = '无法读取浏览器存储。请检查浏览器存储设置后重试。'
    } finally {
      ready.value = true
    }
  }

  const channel = typeof BroadcastChannel === 'undefined' ? undefined : new BroadcastChannel(dbName)
  if (channel) channel.onmessage = () => void load()
  void load()

  async function save(change: Change, attachments = new Map<string, File>()) {
    try {
      const db = await database()
      data.value = await new Promise<Recruitment>((resolve, reject) => {
        const transaction = db.transaction(['workspace', 'attachments'], 'readwrite')
        const workspace = transaction.objectStore('workspace')
        const request = workspace.get(dataKey)
        let failure: unknown
        request.onsuccess = () => {
          try {
            const state = completeProfiles(request.result)
            change(state)
            workspace.put(state, dataKey)
            const files = transaction.objectStore('attachments')
            attachments.forEach((file, id) => files.put(file, id))
          } catch (error) {
            failure = error
            transaction.abort()
          }
        }
        transaction.oncomplete = () => resolve(request.result)
        transaction.onabort = () => reject(failure ?? transaction.error)
      })
      storageError.value = ''
      channel?.postMessage('refresh')
    } catch (error) {
      const message = error instanceof Error ? error.message : ''
      if (error instanceof DOMException || !message)
        throw new Error('保存失败。请确认浏览器存储可用且有足够空间。')
      throw error
    }
  }

  async function attachment(id: string) {
    const db = await database()
    return read<File | undefined>(db.transaction('attachments').objectStore('attachments').get(id))
  }

  return { data, ready, storageError, load, save, attachment }
})
