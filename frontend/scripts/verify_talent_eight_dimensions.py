"""Exercise the live directory and the current and historical portrait contracts."""
import argparse
import re
from copy import deepcopy
from urllib.parse import urlsplit

from playwright.sync_api import expect, sync_playwright

from verify_talent_portrait import body_fits, browser_errors, mock_profile, response_data


def rule(key, label, status, *, items=(), context=()):
    return dict(key=key, label=label, status=status, basis=label + "的评估依据", items=list(items), contextItems=list(context))


def exercise(page, directory, sample, portrait):
    profile_id = sample["id"]
    page_calls = []
    page.on("request", lambda request: page_calls.append(urlsplit(request.url).path))
    page.goto("/talents", wait_until="networkidle")
    table = page.get_by_role("table", name="人才档案", exact=True)
    assert "/v1/talents" in page_calls
    assert not any(path.startswith("/v1/talents/") for path in page_calls)
    row = table.locator("tbody tr").filter(has=page.locator(f'a[href="/talents?id={profile_id}"]')).first
    row.locator("summary", has_text="查看画像摘要").press("Enter")
    expect(row.get_by_role("link", name="阅读完整画像")).to_be_visible()
    assert not any(path.startswith("/v1/talents/") for path in page_calls)
    row.get_by_role("link", name="阅读完整画像").click()
    drawer = page.get_by_role("dialog")
    nav = drawer.get_by_role("navigation", name="人才画像目录")
    eight_titles = ["基本信息", "求职意向", "行业与企业", "岗位与职能", "经历与项目", "证书与语言", "技能与方法", "风险与冲突"]
    expect(nav.locator("button")).to_contain_text(eight_titles)
    nav.get_by_role("button", name="风险与冲突").press("Enter")
    risk = drawer.locator("[data-portrait-section='risk-assessment']")
    expect(risk.get_by_role("heading", name="风险与冲突")).to_be_focused()
    expect(risk.locator("[data-rule]")).to_have_count(4)
    assert body_fits(page)

    # Both contracts are checked even if all local profiles are from the same generator.
    payload = deepcopy(portrait)
    payload["riskAssessment"] = None
    url = re.compile(rf"/v1/talents/{profile_id}/profile(?:\?.*)?$")
    page.route(url, mock_profile(payload), times=1)
    drawer.get_by_role("button", name="刷新人才画像").click()
    expect(risk.get_by_text("未评估", exact=True)).to_have_count(4)
    expect(risk.get_by_text("未命中", exact=True)).to_have_count(0)

    proof = dict(resumeId=payload["primaryResumeId"], revision=3, sourceType="resume_project_experience",
                 recordId="22", snippet="该项目使用数据库迁移方案。")
    finding = dict(code="TEST", title="观察期间", detail="查对两条任职记录。", evidence=[proof])
    historic = dict(
        groupKey="education", label="历史院校", value="院校属性依据", basis="school_directory", historical=True,
        fields=[dict(key="schoolAttributes", label="工程属性", value="985、211")],
        catalogRefs=[dict(catalog="school", reference="966", label="教育目录记录")], evidence=[proof],
    )
    management = dict(
        groupKey="management", label="项目带教", value="指导新同事", basis="people_management", historical=False,
        fields=[dict(key="managedScope", label="管理范围", value="指导三名同事")],
        catalogRefs=[], evidence=[proof],
    )
    payload["featureGroups"] = [dict(key=f["groupKey"], label=f["label"], items=[f]) for f in (historic, management)]
    payload["strengths"] = [finding | {"title": "优势判断 " + str(i)} for i in range(5)]
    payload["risks"] = [finding | {"title": "待核实判断 " + str(i)} for i in range(5)]
    payload["riskAssessment"] = dict(
        ruleVersion="rule-test-1", assessedOn="2026-11-20", checks=[
            rule("employment_gap", "履历空档", "triggered", items=[finding]),
            rule("date_conflict", "时间或经历冲突", "insufficient"),
            rule("industry_change", "跨行业", "not_triggered", context=[finding | {"title": "客户行业发生变化"}]),
            rule("frequent_moves", "频繁跳槽提示", "not_triggered"),
        ],
    )
    experience = next(d for d in payload["dimensions"] if d["key"] == "experience")
    experience["items"] = [
        dict(label="项目记录 " + str(i), detail="实践和交付", evidence=[proof],
             fields=[dict(key="role", label="本人角色", value="负责实施")])
        for i in range(1, 6)
    ]
    page.route(url, mock_profile(payload), times=1)
    drawer.get_by_role("button", name="刷新人才画像").click()
    expect(risk).to_contain_text("rule-test-1")
    expect(risk).to_contain_text("2026-11-20")
    expect(risk.locator("[data-status='triggered']")).to_have_count(1)
    expect(risk.locator("[data-status='insufficient']")).to_have_count(1)
    expect(risk.locator("[data-status='not_triggered']")).to_have_count(2)
    risk.locator("summary", has_text="客户行业发生变化").press("Enter")
    expect(risk.locator("details[open]")).to_contain_text("修订 3")
    expect(risk.locator("details[open] q")).to_have_text(proof["snippet"])
    nav.get_by_role("button", name="经历与项目").press("Enter")
    chapter = drawer.locator("[data-portrait-section='facts-experience']")
    expect(chapter.locator(".dimension-item > details")).to_have_count(3)
    chapter.get_by_role("button", name="展开其余 2 项").press("Enter")
    last = chapter.locator("details", has_text="项目记录 5")
    last.locator("summary").press("Enter")
    expect(last.get_by_text("负责实施", exact=True)).to_be_visible()
    expect(last.locator("q")).to_be_visible()
    chapter.get_by_role("button", name="收起其余条目").press("Enter")
    expect(last).to_have_count(0)
    education = drawer.locator("[data-portrait-section='facts-education'] .derived-features")
    education.locator(":scope > summary").press("Enter")
    education.locator("li summary").press("Enter")
    expect(education.locator("li summary")).to_contain_text("历史补充")
    expect(education).to_contain_text("985、211")
    expect(education).to_contain_text("教育目录记录 · #966")
    expect(education.locator("q")).to_have_text(proof["snippet"])
    role = drawer.locator("[data-portrait-section='facts-position_function'] .derived-features")
    role.locator(":scope > summary").press("Enter")
    role.locator("li summary").press("Enter")
    expect(role).to_contain_text("指导三名同事")
    for section, title in [("overview", "优势判断"), ("questions", "待核实判断")]:
        all_findings = drawer.locator(f"[data-portrait-section='{section}'] .original-findings")
        all_findings.locator(":scope > summary").press("Enter")
        expect(all_findings.locator(".finding")).to_have_count(5)
        final = all_findings.locator(".finding").last
        final.locator("summary").press("Enter")
        expect(final.locator("summary")).to_contain_text(title + " 4")
        expect(final.locator("q")).to_have_text(proof["snippet"])
    assert body_fits(page)

    # A directory read must distinguish absence of an assessment from four inconclusive checks.
    assessed = {
        **sample,
        "profileRiskSummary": {"assessedOn": "2026-11-20", "triggeredCount": 1,
                               "insufficientCount": 1, "labels": ["履历空档"]},
    }
    uncertain = {
        **sample, "id": "299", "profileRiskSummary": {
            "assessedOn": "2026-11-20", "triggeredCount": 0, "insufficientCount": 4, "labels": []},
    }
    legacy = {**sample, "id": "300", "profileRiskSummary": None}
    page.route(re.compile(r"/v1/talents\?"), mock_profile({
        **directory, "total": 3, "list": [assessed, uncertain, legacy],
    }))
    page_calls.clear()
    page.goto("/talents", wait_until="networkidle")
    rows = table.locator("tbody tr")
    expect(rows.nth(0)).to_contain_text("1 项规则命中")
    expect(rows.nth(1)).to_contain_text("4 项资料不足")
    expect(rows.nth(1)).not_to_contain_text("均未命中")
    expect(rows.nth(2)).to_contain_text("本版未评估")
    assert not any(path.startswith("/v1/talents/") for path in page_calls)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--url", default="http://127.0.0.1:5173")
    args = parser.parse_args()
    if urlsplit(args.url).hostname not in {"localhost", "127.0.0.1", "::1"}:
        parser.error("Use a local running workspace")
    with sync_playwright() as driver:
        request = driver.request.new_context(base_url=args.url)
        directory = response_data(request, "/v1/talents?pageNo=1&pageSize=10")
        sample = next((row for row in directory["list"] if row["profileState"] == 2), None)
        assert sample, "A published portrait on the first directory page is required"
        portrait = response_data(request, f"/v1/talents/{sample['id']}/profile")
        request.dispose()
        browser = driver.chromium.launch(channel="chrome")
        try:
            for width, height in [(1440, 900), (390, 844)]:
                context = browser.new_context(base_url=args.url, viewport=dict(width=width, height=height))
                try:
                    page = context.new_page()
                    errors = browser_errors(page)
                    exercise(page, directory, sample, portrait)
                    assert not errors, errors
                    print(f"{width} × {height} passed")
                finally:
                    context.close()
        finally:
            browser.close()


if __name__ == "__main__":
    main()
