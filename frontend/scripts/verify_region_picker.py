"""Browser regression for the shared region picker against a local Vite server."""

import argparse
from urllib.parse import urlsplit

from playwright.sync_api import expect, sync_playwright


def check(page, base):
    fixture_url = base + "/__region-picker-test"
    page.route(fixture_url, lambda route: route.fulfill(
        content_type="text/html", body="<div id='fixture'></div><button id='outside' style='position:fixed;bottom:8px;left:8px'>外部按钮</button>"
    ))
    rows = [
        dict(code="510000", name="四川省", parentCode=None, levelNo=1, aliases=["四川"]),
        dict(code="510100", name="成都市", parentCode="510000", levelNo=2, aliases=["成都"]),
        dict(code="510116", name="双流区", parentCode="510100", levelNo=3, aliases=["双流"]),
    ]
    page.route("**/v1/knowledge/management/regions", lambda route: route.fulfill(
        json={"status": "ok", "data": rows}
    ))
    page.goto(fixture_url)
    page.evaluate(r"""async () => {
      const componentPath = '/src/components/management/RegionPicker.vue';
      const response = await fetch(componentPath);
      const source = await response.text();
      const vuePath = source.match(/from ["']([^"']+\/vue\.js[^"']*)["']/)?.[1];
      if (!vuePath) throw Error('Expected Vite-transformed component at ' + componentPath);
      const { createApp, h, reactive } = await import(vuePath);
      const { default: RegionPicker } = await import(componentPath);
      const state = reactive({ primary: {}, other: {} });
      createApp({
        render() {
          return h('div', ['primary', 'other'].map((key, index) => h(RegionPicker, {
            key, label: ['当前所在地', '期望城市'][index],
            value: state[key].value, code: state[key].code,
            onChange: (path, name) => {
              state[key] = { value: name ?? path.map(item => item.name).join('/'),
                             code: path.at(-1)?.code };
            },
          })));
        },
      }).mount('#fixture');
    }""")

    trigger = page.get_by_role("button", name="当前所在地", exact=True)
    menu = page.get_by_role("dialog", name="当前所在地", exact=True)
    trigger.click()
    query = menu.get_by_role("searchbox", name="搜索地区")
    query.fill("双流")
    match = menu.get_by_role("option", name="四川省 / 成都市 / 双流区")
    match.click()
    expect(query).to_have_value("双流")
    expect(match).to_have_attribute("aria-selected", "true")
    menu.get_by_role("button", name="完成").click()
    expect(trigger).to_have_text("四川省/成都市/双流区")
    trigger.click()
    expect(query).to_have_value("双流")
    expect(match).to_be_visible()

    query.press("Escape")
    expect(menu).to_be_hidden()
    trigger.click()
    expect(query).to_have_value("双流")
    page.locator("#outside").click(position={"x": 3, "y": 3})
    expect(menu).to_be_hidden()

    other = page.get_by_role("button", name="期望城市", exact=True)
    other.click()
    expect(page.get_by_role("dialog", name="期望城市").get_by_role("searchbox")).to_have_value("")
    page.keyboard.press("Escape")

    trigger.click()
    query.fill("示例自填地点")
    query.press("Enter")
    expect(menu).to_be_hidden()
    expect(trigger).to_have_text("示例自填地点")
    trigger.click()
    expect(query).to_have_value("示例自填地点")

    menu.get_by_role("button", name="清除", exact=True).click()
    expect(query).to_have_value("")
    expect(trigger).to_have_text("选择地区")
    menu.get_by_role("option", name="四川省", exact=True).click()
    menu.get_by_role("option", name="成都市", exact=True).click()
    menu.get_by_role("option", name="双流区", exact=True).click()
    expect(trigger).to_have_text("四川省/成都市/双流区")
    expect(query).to_have_value("")
    query.fill("成都")
    query.fill("")
    expect(menu.get_by_role("listbox", name="省级")).to_be_visible()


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
    print("PASS region query after selection, close/reopen and free-form; explicit clear and cascade.")
