/** Forward a row click to its own selection control, without hijacking links or copied text. */
export function selectRowControl(event: MouseEvent) {
  const { target, currentTarget: row } = event
  if (!(row instanceof HTMLElement) || !(target instanceof Element)) return
  if (target.closest('a, button, input, label, select, textarea, [role="button"], [contenteditable="true"]')) return
  const selection = window.getSelection()
  if (selection && !selection.isCollapsed && selection.anchorNode && row.contains(selection.anchorNode)) return
  const input = row.querySelector<HTMLInputElement>('input[data-row-select]:enabled')
  if (!input) return
  input.focus({ preventScroll: true })
  input.click()
}
