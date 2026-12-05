"""Check the desktop workbench, including layout changes that can trigger ResizeObserver loops.

uv run --with playwright python frontend/scripts/verify_workbench_desktop.py --url http://127.0.0.1:15185
"""

import argparse
import re

from playwright.sync_api import expect, sync_playwright

from verify_resume_workspace import no_page_overflow

PAGES = (
    ("resumes", "简历管理", ("全部简历", "待解析", "解析中", "已解析", "解析失败", "待复核", "标记无效")),
    ("talents", "人才管理", ("全部人才", "活跃", "待构建画像", "待更新画像", "冻结")),
    ("jobs", "岗位管理", ("全部岗位", "待启动", "招聘中", "已暂停", "已关闭", "已满员")),
)
MODULE_LINKS = (
    ("评测中心", "查看人才", "人才管理"),
)
DESKTOP_SIZES = ((1280, 720), (1440, 900), (1920, 1080))


def exercise(browser, url):
    context = browser.new_context(locale="zh-CN", reduced_motion="reduce")
    page = context.new_page()
    errors = []
    page.on("pageerror", lambda error: errors.append(str(error)))
    try:
        for width, height in DESKTOP_SIZES:
            page.set_viewport_size({"width": width, "height": height})
            for path, title, statuses in PAGES:
                page.goto(f"{url}/{path}", wait_until="networkidle")
                expect(page.get_by_role("heading", name=title, exact=True)).to_be_visible()
                tabs = page.get_by_role("group", name=f"{title}状态", exact=True).get_by_role("button")
                expect(tabs).to_have_count(len(statuses))
                for tab, label in zip(tabs.all(), statuses, strict=True):
                    expect(tab).to_have_accessible_name(re.compile(rf"^{label}\s*\d+$"))
                    expect(tab).to_be_in_viewport(ratio=0.99)
                    if path == "resumes" and label == "已解析":
                        expect(tab.locator('svg[aria-hidden="true"]')).to_be_visible()
                no_page_overflow(page)
                table = page.get_by_role("table")
                expect(table.first).to_be_visible()
                trigger = page.get_by_role("button", name="列设置")
                trigger.click()
                expect(trigger).to_have_attribute("aria-expanded", "true")
                trigger.click()

            page.get_by_role("button", name="收起导航", exact=True).press("Enter")
            page.reload(wait_until="networkidle")
            expect(page.get_by_role("button", name="展开导航", exact=True)).to_be_visible()
            page.get_by_role("link", name="知识库运营", exact=True).click()
            expect(page.get_by_role("heading", name="词条映射审核", exact=True)).to_be_visible()
            no_page_overflow(page)
            page.get_by_role("link", name="以岗找人", exact=True).click()
            expect(page.get_by_role("heading", name="人才推荐", exact=True)).to_be_visible()
            expect(page.get_by_label("搜索岗位", exact=True)).to_be_visible()
            for title, action, destination in MODULE_LINKS:
                page.get_by_role("link", name=title, exact=True).click()
                expect(page.get_by_role("heading", name=title, exact=True)).to_be_visible()
                page.get_by_role("link", name=action, exact=True).press("Enter")
                expect(page.get_by_role("heading", name=destination, exact=True)).to_be_visible()
                no_page_overflow(page)
            page.get_by_role("button", name="展开导航", exact=True).click()

        page.goto(f"{url}/__missing_workbench_page__")
        page.get_by_role("link", name="返回简历管理", exact=True).click()
        expect(page.get_by_role("heading", name="简历管理", exact=True)).to_be_visible()
        page.wait_for_load_state("networkidle")
        assert not errors, errors
    finally:
        context.close()


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--url", default="http://127.0.0.1:5173")
    parser.add_argument("--browser", choices=["chromium", "firefox", "webkit"], action="append")
    parser.add_argument("--chromium-channel", help="Use an installed Chromium browser, e.g. chrome")
    args = parser.parse_args()
    with sync_playwright() as playwright:
        for engine in args.browser or ["chromium", "firefox", "webkit"]:
            options = {"channel": args.chromium_channel} if engine == "chromium" and args.chromium_channel else {}
            browser = getattr(playwright, engine).launch(**options)
            try:
                exercise(browser, args.url.rstrip("/"))
                print(f"{engine} {browser.version} passed", flush=True)
            finally:
                browser.close()
