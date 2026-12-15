import assert from 'node:assert/strict'
import test from 'node:test'
import { ApiError, createApi, request, withQuery } from '../src/api/client.ts'

test('request failures are traceable without logging sensitive input', async t => {
  const requestId = 'a'.repeat(32)
  const log = t.mock.method(console, 'warn', () => {})
  t.mock.method(globalThis, 'fetch', async () =>
    Response.json(
      { status: 'error', msg: 'private-message', errorCode: 10000007, data: { retryable: true } },
      { status: 503, headers: { 'X-Request-ID': requestId } },
    ),
  )
  await assert.rejects(
    request('/private-path?q=private-query', { method: 'POST', body: 'private-body' }, '/v1/talents'),
    error =>
      error instanceof ApiError &&
      error.requestId === requestId &&
      error.code === 10000007 &&
      error.retryable,
  )
  assert.equal(log.mock.callCount(), 1)
  assert.equal(log.mock.calls[0].arguments[1].requestId, requestId)
  assert.doesNotMatch(JSON.stringify(log.mock.calls[0].arguments), /private-/)
})
test('cancelling an old selection is silent', async t => {
  const log = t.mock.method(console, 'warn', () => {})
  t.mock.method(globalThis, 'fetch', async () => {
    throw new DOMException('cancelled', 'AbortError')
  })
  await assert.rejects(createApi('/v1/jobs').get('/'), { name: 'AbortError' })
  assert.equal(log.mock.callCount(), 0)
})
test('cancelling while consuming the response leaves no error log', async t => {
  const log = t.mock.method(console, 'warn', () => {})
  const response = new Response()
  t.mock.method(response, 'json', async () => {
    throw new DOMException('cancelled', 'AbortError')
  })
  t.mock.method(globalThis, 'fetch', async () => response)
  await assert.rejects(createApi('/v1/knowledge').get('/entry'), { name: 'AbortError' })
  assert.equal(log.mock.callCount(), 0)
})

test('shared client keeps zero-valued filters and leaves upload boundaries to fetch', async t => {
  const fetch = t.mock.method(globalThis, 'fetch', async () =>
    Response.json({ status: 'ok', data: { ready: true } }),
  )
  const form = new FormData()
  const result = await createApi('/v1/jobs').upload(withQuery('/batches', { status: 0, keyword: '' }), form)
  const [path, init] = fetch.mock.calls[0].arguments
  assert.deepEqual(result, { ready: true })
  assert.equal(path, '/v1/jobs/batches?status=0')
  assert.equal(init.body, form)
  assert.equal(init.headers, undefined)
})
