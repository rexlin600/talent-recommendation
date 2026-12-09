"""Read-only Chrome smoke for the shared job portrait using a local job fixture."""

import argparse
import re
from urllib.parse import urlsplit
from playwright.sync_api import expect, sync_playwright

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("--url", required=True)
parser.add_argument("--job-id", required=True)
parser.add_argument("--requirement-id", required=True)
parser.add_argument("--title", default="音乐标注主管")
parser.add_argument("--education", default="大专及以上")
parser.add_argument("--major", default="音乐类专业")
args = parser.parse_args()
base = args.url.rstrip("/")
assert urlsplit(base).hostname in ("127.0.0.1", "localhost", "::1")
assert args.job_id.isdigit() and args.requirement_id.isdigit()
expected = {
    "education": "基本信息",
    "intent": "供需与意向",
    "industry_company": "行业与企业",
    "position_function": "岗位与职能",
    "experience": "经历与项目",
    "credential_language": "证书与语言",
    "skill_method": "技能与方法",
    "risk": "风险与人工核实",
}
with sync_playwright() as p:
    b = p.chromium.launch(channel="chrome")
    for w in (1440, 390):
        page = b.new_page(
            locale="zh-CN",
            viewport={"width": w, "height": 1050},
            reduced_motion="reduce",
        )
        errors = []
        requests = []
        page.on("pageerror", lambda e: errors.append(str(e)))
        page.route(
            "**/*",
            lambda r: (
                r.continue_()
                if urlsplit(r.request.url).netloc == urlsplit(base).netloc
                and r.request.method == "GET"
                else r.abort()
            ),
        )
        page.on(
            "request", lambda req: requests.append((req.method, urlsplit(req.url).path))
        )
        page.goto(f"{base}/jobs?id={args.job_id}")
        drawer = page.get_by_role("dialog")
        expect(
            drawer.get_by_role("heading", name=args.title, exact=True)
        ).to_be_visible()
        expect(
            drawer.get_by_role("button", name="岗位详情", exact=True)
        ).to_have_attribute("aria-pressed", "true")
        expect(
            drawer.get_by_role("heading", name="岗位与职能", exact=True)
        ).to_be_visible()
        expect(
            drawer.locator(".job-profile-panel").get_by_text("未填写", exact=True)
        ).to_have_count(0)
        expect(drawer.locator(".job-portrait, q, blockquote")).to_have_count(0)
        drawer.get_by_role("button", name="岗位画像", exact=True).click()
        portrait = drawer.locator(".job-portrait")
        expect(
            portrait.get_by_role("heading", name="岗位画像", exact=True)
        ).to_be_visible()
        for key, label in expected.items():
            expect(portrait.locator(f'[data-dimension="{key}"] h4')).to_have_text(label)
        basic = portrait.locator('[data-dimension="education"]')
        education = basic.locator('[data-kind="education"]').first
        expect(education.locator(".condition-kind")).to_have_text("学历")
        expect(education).to_contain_text(args.education)
        major = basic.locator('[data-kind="major"]').first
        expect(major.locator(".condition-kind")).to_have_text("专业")
        expect(major).to_contain_text(args.major)
        expect(
            portrait.get_by_text(re.compile("查看条件证据|核实说明与证据"))
        ).to_have_count(0)
        expect(portrait.locator("q,blockquote,.condition-evidence")).to_have_count(0)
        assert page.evaluate("document.documentElement.scrollWidth <= innerWidth")
        drawer.get_by_role("button", name="字段证据", exact=True).click()
        expect(drawer.get_by_role("heading", name="字段与原文证据")).to_be_visible()
        expect(drawer.get_by_role("heading", name="岗位画像依据")).to_be_visible()
        expect(drawer.locator(".job-proof-list q").first).to_be_attached()
        drawer.get_by_role("button", name="岗位原文", exact=True).click()
        expect(drawer.get_by_role("region", name="岗位原文")).to_be_visible()
        page.goto(f"{base}/jobs?id={args.job_id}&requirement={args.requirement_id}")
        expect(
            drawer.get_by_role("button", name="岗位画像", exact=True)
        ).to_have_attribute("aria-pressed", "true")
        expect(
            drawer.locator(f'[data-requirement-id="{args.requirement_id}"]')
        ).to_be_focused()
        assert not errors, errors
        assert all(method == "GET" for method, path in requests), requests
        print(
            f"Chrome {w}px: archive, same-axis portrait, exact education example, source/evidence separation, deep link; no writes"
        )
        page.close()
    b.close()
