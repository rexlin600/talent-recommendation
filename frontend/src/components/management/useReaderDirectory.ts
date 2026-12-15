import { onBeforeUnmount, onMounted, ref, watch, type Ref } from 'vue'

export function focusReaderTarget(target: HTMLElement) {
  if (!target.hasAttribute('tabindex')) {
    target.tabIndex = -1
    target.addEventListener('blur', () => target.removeAttribute('tabindex'), { once: true })
  }
  target.focus({ preventScroll: true })
}

/** Keep a chapter directory aligned with the independently scrolling drawer. */
export function useReaderDirectory(
  root: Ref<HTMLElement | undefined>,
  navigation: Ref<HTMLElement | undefined>,
  chapters: Readonly<Ref<readonly { key: string }[]>>,
) {
  const active = ref(chapters.value[0]?.key ?? '')
  let scroller: HTMLElement | null = null
  let jumpTop: number | undefined

  function mobileHeight() {
    const nav = navigation.value
    return nav && getComputedStyle(nav).display === 'flex' && getComputedStyle(nav).flexDirection === 'row'
      ? nav.offsetHeight
      : 0
  }

  function activate(key: string) {
    active.value = key
    const nav = navigation.value
    const button = nav?.querySelector<HTMLButtonElement>(`button[data-target="${key}"]`)
    if (!nav || !button || !mobileHeight()) return
    const bounds = nav.getBoundingClientRect()
    const item = button.getBoundingClientRect()
    if (item.left < bounds.left || item.right > bounds.right) {
      nav.scrollLeft += item.left - bounds.left - (nav.clientWidth - button.offsetWidth) / 2
    }
  }

  function go(key: string) {
    const heading = root.value?.querySelector<HTMLElement>(`[data-reader-section="${key}"] h3`)
    if (!heading || !scroller) return
    const top =
      scroller.scrollTop + heading.getBoundingClientRect().top - scroller.getBoundingClientRect().top
    scroller.scrollTop = top - mobileHeight() - 10
    jumpTop = scroller.scrollTop
    focusReaderTarget(heading)
    activate(key)
  }

  function followScroll() {
    if (!scroller || !root.value || Math.abs(scroller.scrollTop - (jumpTop ?? -10)) < 1) return
    jumpTop = undefined
    const last = chapters.value.at(-1)
    if (
      last &&
      scroller.scrollTop > 0 &&
      scroller.scrollHeight - scroller.clientHeight - scroller.scrollTop <= 1
    ) {
      activate(last.key)
      return
    }
    const edge = scroller.getBoundingClientRect().top + mobileHeight() + 20
    let current = chapters.value[0]?.key ?? ''
    for (const section of root.value.querySelectorAll<HTMLElement>('[data-reader-section]')) {
      if (section.getBoundingClientRect().top > edge) break
      current = section.dataset.readerSection!
    }
    if (current !== active.value) activate(current)
  }

  watch(chapters, items => {
    if (!items.some(item => item.key === active.value)) active.value = items[0]?.key ?? ''
  })
  onMounted(() => {
    if (!navigation.value) return
    scroller = root.value?.closest('.drawer-body') ?? null
    scroller?.addEventListener('scroll', followScroll, { passive: true })
  })
  onBeforeUnmount(() => scroller?.removeEventListener('scroll', followScroll))
  return { active, go }
}
