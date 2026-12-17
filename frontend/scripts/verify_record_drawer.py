"""Exercise dismissal policy on the real drawer and centered modal via local Vite."""

import argparse
from urllib.parse import urlsplit

from playwright.sync_api import expect, sync_playwright


def check(page, base):
    fixture = base + "/__record-drawer-test"
    page.route(fixture, lambda route: route.fulfill(
        content_type="text/html",
        body="""<div id="fixture"></div>
        <style>
        .record-drawer {position:fixed;inset:0 0 0 auto;width:65vw;height:100vh;margin:0}
        dialog::backdrop {background:#0006}
        </style>""",
    ))
    page.goto(fixture)
    page.evaluate(r"""async () => {
      const drawerPath = '/src/components/management/RecordDrawer.vue';
      const code = await (await fetch(drawerPath)).text();
      const vuePath = code.match(/from ["']([^"']+\/vue\.js[^"']*)["']/)?.[1];
      if (!vuePath) throw Error('Expected Vite-transformed component at ' + drawerPath);
      const { createApp, h, ref } = await import(vuePath);
      const { default: RecordDrawer } = await import(drawerPath);
      const { default: CenteredModal } =
        await import('/src/components/management/DetailEntryDialog.vue');
      const open = ref(false);
      const nested = ref(false);
      const modal = ref(false);
      const draft = ref('');
      window.fixtureRouteClose = () => { open.value = false; };
      createApp({
        render() {
          return h('div', [
            h('button', { onClick: () => { open.value = true; } }, '打开详情'),
            h(RecordDrawer, {
              open: open.value, title: '档案详情',
              onClose: () => { open.value = false; },
            }, {
              default: () => [
                h('input', { 'aria-label': '草稿', value: draft.value,
                             onInput: event => { draft.value = event.target.value; } }),
                h('button', { onClick: () => { nested.value = true; } }, '打开关联详情'),
                h('button', { onClick: () => { modal.value = true; } }, '打开居中弹窗'),
                h('button', { popovertarget: 'fixture-popover' }, '打开下拉'),
                h('div', { popover: 'auto', id: 'fixture-popover' }, '下拉内容'),
              ],
              footer: () => [
                h('button', { onClick: () => { open.value = false; } }, '取消'),
                h('button', { onClick: () => { open.value = false; } }, '保存'),
              ],
            }),
            h(RecordDrawer, {
              open: nested.value, title: '关联详情',
              onClose: () => { nested.value = false; },
            }, { default: () => h('p', '关联内容') }),
            modal.value && h(CenteredModal, {
              title: '真正的居中弹窗', onCancel: () => { modal.value = false; },
            }, { default: () => h('input', { 'aria-label': '弹窗内容' }) }),
          ]);
        },
      }).mount('#fixture');
    }""")

    open_button = page.get_by_role("button", name="打开详情")
    open_button.click()
    drawer = page.get_by_role("dialog", name="档案详情")
    draft = drawer.get_by_role("textbox", name="草稿")
    draft.fill("尚未保存的内容")
    page.mouse.click(8, 180)
    expect(draft).to_have_value("尚未保存的内容")
    page.keyboard.press("Escape")
    expect(draft).to_have_value("尚未保存的内容")

    drawer.get_by_role("button", name="打开下拉").click()
    expect(drawer.locator("#fixture-popover")).to_be_visible()
    page.keyboard.press("Escape")
    expect(drawer.locator("#fixture-popover")).to_be_hidden()
    expect(draft).to_have_value("尚未保存的内容")

    drawer.get_by_role("button", name="打开居中弹窗").click()
    modal = page.get_by_role("dialog", name="真正的居中弹窗")
    expect(modal).to_be_visible()
    page.keyboard.press("Escape")
    expect(modal).to_have_count(0)
    expect(draft).to_have_value("尚未保存的内容")

    drawer.get_by_role("button", name="打开关联详情").click()
    inner = page.get_by_role("dialog", name="关联详情")
    expect(inner).to_be_visible()
    page.mouse.click(8, 180)
    page.keyboard.press("Escape")
    expect(inner).to_be_visible()
    inner.get_by_role("button", name="关闭面板").click()
    expect(inner).to_be_hidden()
    expect(draft).to_have_value("尚未保存的内容")

    drawer.get_by_role("button", name="取消").click()
    expect(drawer).to_be_hidden()
    expect(open_button).to_be_focused()
    open_button.click()
    drawer.get_by_role("button", name="关闭面板").click()
    expect(drawer).to_be_hidden()
    open_button.click()
    drawer.get_by_role("button", name="保存").click()
    expect(drawer).to_be_hidden()
    open_button.click()
    page.evaluate("window.fixtureRouteClose()")
    expect(drawer).to_be_hidden()


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--url", default="http://127.0.0.1:5173")
    base = parser.parse_args().url.rstrip("/")
    assert urlsplit(base).hostname in ("localhost", "127.0.0.1")
    with sync_playwright() as playwright:
        browser = playwright.chromium.launch(channel="chrome")
        for width in (1440, 390):
            page = browser.new_page(viewport={"width": width, "height": 940})
            check(page, base)
            page.close()
        browser.close()
    print("PASS drawer dirty state, backdrop, Escape, explicit dismissal and other overlays.")
