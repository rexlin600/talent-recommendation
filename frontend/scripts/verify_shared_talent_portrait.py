"""Check the shared portrait outline and evidence boundary in a running local app."""

import argparse
from urllib.parse import urlsplit

from playwright.sync_api import expect, sync_playwright

CHAPTERS = [
    "教育经历", "求职意向", "行业与企业", "岗位与职能", "经历与项目",
    "证书与语言", "技能与方法", "风险提示",
]
SNIPPET = "仅允许出现在来源与字段证据的合成原文"


def sample(request, origin):
    response = request.get(f"{origin}/v1/talents?pageSize=100")
    assert response.ok
    return next(person for person in response.json()["data"]["list"] if person["profileState"] == 2)


def exercise(browser, origin, person, width):
    page = browser.new_page(viewport={"width": width, "height": 900})
    errors = []
    page.on("pageerror", lambda error: errors.append(str(error)))
    person_id = person["id"]
    target = f"/v1/talents/{person_id}/profile"

    def intercept(route):
        url = urlsplit(route.request.url)
        if url.netloc != urlsplit(origin).netloc or route.request.method != "GET":
            route.abort()
        elif url.path == target:
            response = route.fetch()
            assert response.ok
            payload = response.json()
            profile = payload["data"]
            profile["strengths"] = [{"title": "合成个人优势", "code": "ACCEPTANCE", "detail": "", "evidence": []}]
            profile["riskAssessment"] = {
                "ruleVersion": "ui-acceptance",
                "assessedOn": "2026-12-09",
                "checks": [{
                    "key": "date_conflict", "label": "合成日期冲突", "status": "triggered",
                    "basis": "合成检验", "items": [{
                        "code": "TEST", "title": "合成核实项", "detail": "仅供核实",
                        "evidence": [{
                            "resumeId": profile["primaryResumeId"], "revision": 1,
                            "sourceType": "resume_work_experience", "recordId": "101", "snippet": SNIPPET,
                        }],
                    }],
                }],
            }
            route.fulfill(json=payload)
        else:
            route.continue_()

    page.route("**/*", intercept)
    page.goto(f"{origin}/talents?id={person_id}")
    dialog = page.get_by_role("dialog", name="人才档案")
    expect(dialog.get_by_role("navigation", name="人才画像目录")).to_be_visible()
    expect(dialog.locator(".portrait-chapter > header > h3")).to_have_text(CHAPTERS)
    expect(dialog.get_by_role("heading", name="个人优势", exact=True)).to_be_visible()
    expect(dialog.get_by_text("合成个人优势", exact=True)).to_be_visible()
    expect(dialog.get_by_text("待人工核对", exact=True)).to_have_count(0)
    expect(dialog.get_by_text("人才事实", exact=True)).to_be_visible()
    risk = dialog.get_by_role("region", name=CHAPTERS[-1], exact=True)
    expect(risk.get_by_text("合成日期冲突", exact=True)).to_be_visible()
    expect(dialog.get_by_text(SNIPPET, exact=True)).to_have_count(0)
    expect(dialog.locator(".portrait-evidence, .job-match-proof")).to_have_count(0)
    assert page.evaluate("document.documentElement.scrollWidth <= innerWidth")

    dialog.get_by_role("button", name="岗位对照", exact=True).click()
    expect(dialog.get_by_role("heading", name="岗位要求对照", exact=True)).to_be_visible()
    expect(dialog.get_by_role("button", name="对照岗位要求")).to_be_visible()
    expect(dialog.get_by_role("navigation", name="人才画像目录")).to_have_count(0)
    dialog.get_by_role("button", name="来源与字段证据", exact=True).click()
    expect(dialog.get_by_role("navigation", name="画像证据目录")).to_be_visible()
    expect(dialog.locator(".portrait-chapter > header > h3")).to_have_text(CHAPTERS)
    risk.locator("summary").filter(has_text="合成日期冲突").click()
    risk.get_by_text("合成核实项", exact=True).click()
    expect(risk.get_by_text(SNIPPET, exact=True)).to_be_visible()
    assert urlsplit(page.url).query.endswith("tab=sources")
    page.reload()
    expect(dialog.get_by_role("navigation", name="画像证据目录")).to_be_visible()
    dialog.get_by_role("button", name="人才画像", exact=True).click()
    expect(dialog.get_by_text(SNIPPET, exact=True)).to_have_count(0)
    assert not errors, errors
    print(f"Talent portrait/evidence boundary passed at {width}px")
    page.close()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--url", required=True)
    args = parser.parse_args()
    origin = args.url.rstrip("/")
    parsed = urlsplit(origin)
    assert parsed.scheme == "http" and parsed.hostname in {"127.0.0.1", "localhost"} and parsed.port
    with sync_playwright() as playwright:
        request = playwright.request.new_context()
        person = sample(request, origin)
        browser = playwright.chromium.launch(channel="chrome")
        for width in (1360, 390):
            exercise(browser, origin, person, width)
        browser.close()


if __name__ == "__main__":
    main()
