export interface Page<T> {
  list: T[]
  total: number
  pageNo: number
  pageSize: number
}

const services: Record<string, string> = {
  files: '文件',
  resumes: '简历',
  jobs: '岗位',
  talents: '人才',
  knowledge: '知识库',
  recommendations: '推荐',
}

/** Only expose the API's public message and structured recovery information. */
export class ApiError extends Error {
  readonly status: number
  readonly code?: number
  readonly retryable: boolean
  readonly fields: (string | number)[][]
  readonly requestId?: string

  constructor(
    message: string,
    status: number,
    code?: number,
    retryable = false,
    fields: (string | number)[][] = [],
    requestId?: string,
  ) {
    super(message)
    this.name = 'ApiError'
    this.status = status
    this.code = code
    this.retryable = retryable
    this.fields = fields
    this.requestId = requestId
  }
}

export const apiErrorMessage = (error: unknown, fallback: string) =>
  error instanceof ApiError ? error.message : fallback

type Envelope<T> = {
  status: 'ok' | 'error'
  msg: string
  data: T | { retryable?: boolean; fields?: (string | number)[][] } | null
  errorCode?: number
}

export async function request<T>(path: string, init: RequestInit | undefined, prefix: string): Promise<T> {
  const service = services[prefix.split('/')[2]] ?? '业务'
  const started = performance.now()
  // Never log the request URL, form, response payload or exception text.
  function warn(status: number, requestId?: string) {
    console.warn('API 请求异常', {
      service,
      status,
      requestId,
      durationMs: Math.round(performance.now() - started),
    })
  }
  let response: Response
  try {
    response = await fetch(prefix + path, { ...init, cache: 'no-store' })
  } catch (error) {
    if (error instanceof DOMException && error.name === 'AbortError') throw error
    warn(0)
    throw new ApiError(`无法连接${service}服务，请稍后重试。`, 0, undefined, true)
  }
  const body: Envelope<T> | undefined = await response.json().catch((error: unknown) => {
    // An abort can also arrive after the headers, while consuming the body.
    if (error instanceof DOMException && error.name === 'AbortError') throw error
    return undefined
  })
  if (response.ok && body?.status === 'ok' && body.data != null) return body.data as T
  const id = response.headers.get('X-Request-ID')
  const requestId = id && /^[0-9a-f]{32}$/i.test(id) ? id : undefined
  if (response.status >= 500 || !body || response.ok) warn(response.status, requestId)
  const data = body?.data as { retryable?: boolean; fields?: (string | number)[][] } | undefined
  throw new ApiError(
    body?.msg || (response.status >= 500 ? `${service}服务暂不可用，请稍后重试。` : '请求未完成，请重试。'),
    response.status,
    body?.errorCode,
    data?.retryable ?? response.status >= 500,
    data?.fields,
    requestId,
  )
}

export function withQuery(path: string, values: Record<string, string | number | boolean | null | undefined>) {
  const query = new URLSearchParams()
  for (const [key, value] of Object.entries(values)) {
    if (value != null && value !== '') query.set(key, String(value))
  }
  const suffix = query.toString()
  return suffix ? path + '?' + suffix : path
}

export function createApi(prefix: string) {
  const get = <T>(path: string, signal?: AbortSignal) => request<T>(path, { signal }, prefix)
  function send<T>(path: string, method: 'POST' | 'PUT' | 'PATCH' | 'DELETE', body?: unknown) {
    return request<T>(
      path,
      {
        method,
        headers: body === undefined ? undefined : { 'Content-Type': 'application/json' },
        body: body === undefined ? undefined : JSON.stringify(body),
      },
      prefix,
    )
  }
  // FormData sets its own multipart boundary. Do not set Content-Type here.
  const upload = <T>(path: string, body: FormData) => request<T>(path, { method: 'POST', body }, prefix)
  return { get, send, upload }
}
