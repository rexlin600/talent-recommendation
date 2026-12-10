"""Verify directory columns, risk chips and sparse portraits at desktop and mobile widths."""

import argparse
import re
from copy import deepcopy
from urllib.parse import urlsplit

from playwright.sync_api import expect, sync_playwright

from workbench_checks.archive_layout import expect_portrait_chapters
from workbench_checks.browser import assert_page_fits, browser_error_types
from workbench_checks.responses import mock_data, response_data


def rule(key, label, status, *, items=(), context=()):
    return {
        "key": key,
        "label": label,
        "status": status,
        "basis": label + "的评估依据",
        "items": list(items),
        "contextItems": list(context),
    }


def assert_risk_capsules(container, labels):
    chips = container.get_by_role("listitem")
    expect(chips).to_have_text(labels)
    styles = chips.evaluate_all("""nodes => nodes.map(node => {
        const css = getComputedStyle(node);
        const context = document.createElement('canvas').getContext('2d');
        const luminance = color => {
            context.clearRect(0, 0, 1, 1);
            context.fillStyle = color;
            context.fillRect(0, 0, 1, 1);
            const [r, g, b] = Array.from(context.getImageData(0, 0, 1, 1).data)
                .slice(0, 3).map(v => v / 255)
                .map(v => v <= 0.04045 ? v / 12.92 : ((v + 0.055) / 1.055) ** 2.4);
            return .2126 * r + .7152 * g + .0722 * b;
        };
        return [css.backgroundColor, luminance(css.backgroundColor), luminance(css.color),
            parseFloat(css.borderTopLeftRadius), node.getBoundingClientRect().height];
    })""")
    assert len({style[0] for style in styles}) >= 2
    for _, background, foreground, radius, height in styles:
        assert background < 0.3 and (foreground + 0.05) / (background + 0.05) >= 4.5
        assert radius >= height / 2 - 1


def exercise(page, directory, sample, portrait):
    tid = sample["id"]
    requests = []
    page.on("request", lambda request: requests.append(urlsplit(request.url).path))
    page.goto("/talents", wait_until="networkidle")
    table = page.get_by_role("table", name="人才档案", exact=True)
    expect(page.get_by_role("region", name="本页画像概览")).to_have_count(0)
    expect(page.get_by_role("heading", name="本页画像", exact=True)).to_have_count(0)
    expect(table.get_by_role("columnheader", name="七维数据", exact=True)).to_have_count(0)
    expect(table.locator('[data-column="radar"]')).to_have_count(0)
    row = (
        table.locator("tbody tr")
        .filter(has=page.locator(f'a[href="/talents?id={tid}"]'))
        .first
    )
    assert "/v1/talents" in requests
    assert not any(path.startswith("/v1/talents/") for path in requests)
    target = row.get_by_role("link", name="详情", exact=True)
    target.click()
    drawer = page.get_by_role("dialog")
    expect_portrait_chapters(drawer)
    assert {p for p in requests if p.startswith("/v1/talents/")} <= {
        f"/v1/talents/{tid}",
        f"/v1/talents/{tid}/profile",
    }

    # A sparse portrait keeps readable chapters and marks uncovered axes explicitly.
    sparse = deepcopy(portrait)
    for key in ("featureGroups", "featuredFeatures", "strengths", "risks", "tags"):
        sparse[key] = []
    for dimension in sparse["dimensions"]:
        dimension["items"] = []
        dimension["score"] = None
    for coverage in sparse["coverageScores"]:
        coverage["score"] = coverage["count"] = 0
    sparse["avgTenureMonths"] = 12
    sparse["jobChangeCount"] = 3
    sparse["riskAssessment"] = None
    profile_path = re.compile(rf"/v1/talents/{tid}/profile(?:\?.*)?$")
    page.route(profile_path, mock_data(sparse))
    page.reload(wait_until="networkidle")
    expect_portrait_chapters(drawer)
    expect(drawer.locator(".career-metrics .metric-warning")).to_have_count(0)
    expect(drawer.get_by_role("group", name="画像维度")).to_have_count(0)
    expect(drawer.locator("blockquote, .source-record")).to_have_count(0)
    credentials = drawer.get_by_role("region", name="证书与语言", exact=True)
    expect(credentials.locator(".portrait-empty")).to_be_visible()
    for label in ("行业与企业", "岗位与职能", "技能与方法", "风险提示"):
        empty = drawer.get_by_role("region", name=label, exact=True).locator(".portrait-empty")
        expect(empty).to_be_visible()
    assert drawer.locator(".portrait-empty").evaluate_all("""nodes => nodes.every(node =>
        node.getBoundingClientRect().height + 0.1 >= 3 * parseFloat(getComputedStyle(node).lineHeight)
    )"""), "Empty portrait chapters should reserve at least three text lines."

    proof = {
        "resumeId": portrait["primaryResumeId"],
        "revision": 3,
        "sourceType": "resume_work_experience",
        "recordId": "22",
        "snippet": "需要核对的任职日期证据",
    }
    finding = {
        "code": "PERIOD_ORDER",
        "title": "合成日期核对",
        "detail": "检查任职期间。",
        "evidence": [proof],
    }
    hits = [
        rule("date_conflict", "时间冲突", "triggered", items=[finding]),
        rule("frequent_moves", "频繁跳槽", "triggered", items=[finding]),
        rule("certificate_expired", "披露证照已到期", "triggered", items=[finding]),
    ]
    unflagged = [
        rule("employment_gap", "合成空档资料不足", "insufficient"),
        rule("industry_change", "合成行业未命中", "not_triggered"),
    ]
    labels = [check["label"] for check in hits]
    sparse["riskAssessment"] = {
        "ruleVersion": "acceptance-1",
        "assessedOn": "2026-12-03",
        "checks": hits + unflagged,
    }
    risk_summary = {
        "assessedOn": "2026-12-03",
        "triggeredCount": len(hits),
        "insufficientCount": 1,
        "labels": labels,
        "insufficientLabels": [unflagged[0]["label"]],
    }
    detail_path = re.compile(rf"/v1/talents/{tid}(?:\?.*)?$")
    detail_summary = risk_summary

    def detail_with_risks(route):
        payload = route.fetch().json()
        payload["data"]["profileRiskSummary"] = detail_summary
        route.fulfill(json=payload)

    page.route(detail_path, detail_with_risks)
    page.reload(wait_until="networkidle")
    risk = drawer.get_by_role("region", name="风险提示", exact=True)
    triggered = risk.locator("[data-state=triggered] dd")
    for label in labels:
        expect(triggered).to_contain_text(label)
    expect(risk.locator("[data-state=insufficient] dd")).to_contain_text(unflagged[0]["label"])
    expect(risk.locator("[data-state=not_triggered] dd")).to_contain_text(unflagged[1]["label"])
    expect(drawer.get_by_text(proof["snippet"], exact=True)).to_have_count(0)
    expect_portrait_chapters(drawer)
    drawer.get_by_role("button", name="来源与字段证据", exact=True).click()
    directory_nav = drawer.get_by_role("navigation", name="画像证据目录", exact=True)
    expect(directory_nav.get_by_role("button")).to_have_count(8)
    directory_nav.get_by_role("button", name="风险提示", exact=True).click()
    review = drawer.get_by_role("region", name="风险提示", exact=True)
    conflict = review.locator("summary").filter(has_text="时间冲突")
    expect(conflict).to_contain_text("命中 · 待核实")
    conflict.click()
    review.get_by_text(finding["title"], exact=True).first.click()
    expect(review.get_by_text(proof["snippet"], exact=True).first).to_be_visible()
    expect(review.locator("summary").filter(has_text=unflagged[0]["label"])).to_contain_text("资料不足")
    expect(review.locator("summary").filter(has_text=unflagged[1]["label"])).to_contain_text("未命中")
    drawer.get_by_role("button", name="人才画像", exact=True).click()
    assert_page_fits(page)

    only_insufficient = {
        **risk_summary,
        "triggeredCount": 0,
        "insufficientCount": 1,
        "labels": [],
    }
    sparse["riskAssessment"]["checks"] = unflagged
    detail_summary = only_insufficient
    page.reload(wait_until="networkidle")
    expect(risk.locator("[data-state=triggered]")).to_have_count(0)
    expect(risk.locator("[data-state=insufficient] dd")).to_contain_text(unflagged[0]["label"])

    # List risk labels also come from the summary response without row fetches.
    assessed = {**sample, "profileRiskSummary": risk_summary}
    insufficient = {
        **sample,
        "id": "299",
        "profileRiskSummary": only_insufficient,
    }
    page.route(
        re.compile(r"/v1/talents\?"),
        mock_data(
            {
                **directory,
                "total": 2,
                "list": [assessed, insufficient],
            }
        ),
    )
    requests.clear()
    page.goto("/talents", wait_until="networkidle")
    rows = table.locator("tbody tr")
    hit_cell = rows.nth(0).locator('[data-column="risk"]')
    assert_risk_capsules(hit_cell, labels)
    clear_cell = rows.nth(1).locator('[data-column="risk"]')
    expect(clear_cell.get_by_role("listitem")).to_have_count(0)
    expect(clear_cell.get_by_text(unflagged[0]["label"], exact=True)).to_have_count(0)
    expect(table.get_by_text(re.compile(r"资料不足|待评估"))).to_have_count(0)
    expect(table.locator('[data-column="risk"] [title*="资料不足"]')).to_have_count(0)
    assert not any(path.startswith("/v1/talents/") for path in requests)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--url", default="http://127.0.0.1:5173")
    args = parser.parse_args()
    if urlsplit(args.url).hostname not in {"localhost", "127.0.0.1", "::1"}:
        parser.error("Use a local running workspace")
    with sync_playwright() as driver:
        request = driver.request.new_context(base_url=args.url)
        directory = response_data(request, "/v1/talents?pageNo=1&pageSize=10")
        sample = next(
            (row for row in directory["list"] if row["profileState"] == 2), None
        )
        assert sample, "A published portrait on the first directory page is required"
        portrait = response_data(request, f"/v1/talents/{sample['id']}/profile")
        request.dispose()
        browser = driver.chromium.launch(channel="chrome")
        try:
            for width, height in [(1440, 900), (390, 844)]:
                context = browser.new_context(
                    base_url=args.url, viewport={"width": width, "height": height}
                )
                try:
                    page = context.new_page()
                    errors = browser_error_types(page)
                    exercise(page, directory, sample, portrait)
                    assert not errors, errors
                    print(f"{width} × {height} passed")
                finally:
                    context.close()
        finally:
            browser.close()


if __name__ == "__main__":
    main()
