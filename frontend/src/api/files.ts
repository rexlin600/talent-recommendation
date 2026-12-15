import { createApi, withQuery } from './client'

const { upload } = createApi('/v1/files')

// The purpose is part of the path so the server chooses admission before reading the body.
export const uploadFiles = <T>(
  purpose: 'resume' | 'job',
  files: readonly File[],
  fields: Record<string, string>,
) => {
  const form = new FormData()
  for (const [name, value] of Object.entries(fields)) form.set(name, value)
  for (const file of files) form.append('files', file)
  return upload<T>(`/uploads/${purpose}`, form)
}

export const originalFileHref = (
  source: { purpose: 'resume'; id: string } | { purpose: 'job'; id: string; sourceId: string },
  preview = false,
) =>
  withQuery(`/v1/files/originals/${source.purpose}/${encodeURIComponent(source.id)}`, {
    sourceId: source.purpose === 'job' ? source.sourceId : undefined,
    preview: preview ? 'true' : undefined,
  })
