"""Read-only browser acceptance for a running talent workspace with published profiles."""

import argparse
import re
from copy import deepcopy
from urllib.parse import urlsplit

from playwright.sync_api import expect, sync_playwright


def response_data(request, path):
    response = request.get(path)
    assert response.ok, f"API returned {response.status}"
    return response.json()["data"]


def sample(request):
    directory = response_data(request, "/v1/talents?pageSize=100")
    for row in directory["list"]:
        if row["profileState"] != 2 or not row["profileHighlights"]:
            continue
        portrait = response_data(request, f"/v1/talents/{row['id']}/profile")
        if (
            portrait["risks"]
            and sum(bool(d["items"]) for d in portrait["dimensions"]) >= 4
        ):
            return row, portrait
    raise AssertionError(
        "Test dataset needs a published profile with strengths and a verification item"
    )


def ability_samples(request, practice_id, language_id):
    ids = [practice_id, language_id]
    if not all(ids):
        ids += [
            row["id"]
            for row in response_data(request, "/v1/talents?pageSize=100")["list"]
            if row["profileState"] == 2
        ]
    found = {}
    for talent_id in dict.fromkeys(filter(None, ids)):
        portrait = response_data(request, f"/v1/talents/{talent_id}/profile")
        for dimension in portrait["dimensions"]:
            for item in dimension["items"]:
                types = {e["sourceType"] for e in item["evidence"]}
                if (
                    dimension["key"] == "skill_method"
                    and not item["historical"]
                    and types & {"resume_work_experience", "resume_project_experience"}
                    and not item["disclosedLevel"]
                    and not item["disclosedLevelText"]
                    and practice_id in (None, talent_id)
                ):
                    found.setdefault("practice", (portrait, item))
                if (
                    "resume_language" in types
                    and item["disclosedLevelText"]
                    and language_id in (None, talent_id)
                ):
                    found.setdefault("language", (portrait, item))
                if (
                    dimension["key"] == "skill_method"
                    and "resume_skill" in types
                    and not item["historical"]
                    and language_id in (None, talent_id)
                ):
                    found.setdefault("declared", (portrait, item))
        if len(found) == 3:
            return found
    raise AssertionError(
        "Test dataset needs a practiced skill, a declared skill and a language grade"
    )


def directory_flow(page, row):
    page.goto("/talents", wait_until="networkidle")
    table = page.get_by_role("table", name="人才档案", exact=True)
    first_row = table.locator("tbody tr").first
    expect(first_row).to_be_visible()
    next_page = page.get_by_role("button", name="下一页", exact=True)
    if next_page.is_enabled():
        first_target = first_row.locator('a[href*="/talents?id="]').first
        first_url = first_target.get_attribute("href")
        next_page.click()
        expect(first_target).not_to_have_attribute("href", first_url)
        page.get_by_role("button", name="上一页").click()
        expect(first_target).to_have_attribute("href", first_url)
    search = page.get_by_label("搜索人才", exact=True)
    search.fill("synthetic-no-such-talent-a11b")
    search.press("Enter")
    expect(page.get_by_text("没有符合条件的人才", exact=True)).to_be_visible()
    search.fill(row["id"])
    search.press("Enter")
    target = table.locator(f'a[href="/talents?id={row["id"]}"]').first
    expect(target).to_be_visible()
    if row["profileHighlights"]:
        expect(first_row).to_contain_text(row["profileHighlights"][0])
    target.click()
    drawer = page.get_by_role("dialog")
    expect(drawer).to_be_visible()
    expect(
        drawer.get_by_role("heading", level=3, name=row["name"], exact=True)
    ).to_be_visible()
    drawer.get_by_role("button", name="关闭面板").press("Escape")
    expect(drawer).not_to_be_visible()
    expect(target).to_be_focused()
    target.press("Enter")
    expect(drawer).to_be_visible()
    return drawer


def body_fits(page):
    return page.evaluate(
        "document.documentElement.scrollWidth <= window.innerWidth + 1"
    )


def browser_errors(page):
    errors = []
    page.on("pageerror", lambda exc: errors.append(type(exc).__name__))
    return errors


def check_chart(drawer, portrait):
    chart = drawer.get_by_role("region", name="七维证据覆盖")
    expect(chart).to_be_visible()
    axes = chart.get_by_role("group", name="选择画像维度").get_by_role("button")
    expect(axes).to_have_count(7)
    # Verify the rendered chart has painted sectors as well as operable textual labels.
    painted = chart.locator("canvas").evaluate("""c => {
        const pixels = c.getContext('2d').getImageData(0, 0, c.width, c.height).data;
        let colored = 0;
        for (let i = 0; i < pixels.length; i += 4)
            if (pixels[i + 3] && Math.max(pixels[i], pixels[i+1], pixels[i+2]) -
                Math.min(pixels[i], pixels[i+1], pixels[i+2]) >= 18) colored++;
        return colored > 100;
    }""")
    assert painted, "Radar canvas contains no painted dimension sectors"
    colors = axes.evaluate_all(
        "(buttons) => buttons.map(b => getComputedStyle(b).color)"
    )
    assert len(set(colors)) == 7
    fits = axes.evaluate_all("""buttons => {
        const parent = buttons[0].parentElement.getBoundingClientRect();
        const boxes = buttons.map(b => b.getBoundingClientRect());
        return boxes.every((a, i) => a.left >= parent.left - 1 && a.right <= parent.right + 1 &&
            a.top >= parent.top - 1 && a.bottom <= parent.bottom + 1 &&
            boxes.every((b, j) => i === j || a.bottom <= b.top || b.bottom <= a.top ||
                a.right <= b.left || b.right <= a.left));
    }""")
    assert fits, "Dimension labels overlap or leave the chart"
    for index, dim in enumerate(portrait["dimensions"]):
        name = (
            dim["label"]
            + "，"
            + ("暂无证据" if dim["score"] is None else f"证据覆盖 {dim['score']} 级")
        )
        expect(axes.nth(index)).to_have_accessible_name(name)
    axes.first.focus()
    axes.first.press("End")
    expect(axes.last).to_be_focused()
    expect(axes.last).to_have_attribute("aria-pressed", "true")
    expect(chart.get_by_role("heading", level=4)).to_have_text(
        portrait["dimensions"][-1]["label"]
    )
    axes.last.press("ArrowRight")
    expect(axes.first).to_be_focused()
    dim_index = next(i for i, dim in enumerate(portrait["dimensions"]) if dim["items"])
    dim = portrait["dimensions"][dim_index]
    axes.nth(dim_index).click()
    fact = dim["items"][0]
    proof = chart.locator(".fact-list details").first
    toggle = proof.locator("summary")
    toggle.focus()
    toggle.press("Enter")
    expect(proof).to_have_attribute("open", "")
    link = proof.get_by_role(
        "link", name="简历 #" + fact["evidence"][0]["resumeId"], exact=True
    ).first
    expect(link).to_be_visible()
    expect(proof).to_contain_text(fact["evidence"][0]["snippet"])
    toggle.press("Enter")
    expect(link).not_to_be_visible()
    toggle.press("Enter")
    return link


def envelope(route, status, message, code):
    route.fulfill(
        status=status,
        json={
            "status": "error",
            "msg": message,
            "data": None,
            "errorCode": code,
            "errorMsg": message,
            "requestId": "browser-acceptance",
        },
    )


def mock_profile(payload):
    return lambda route: route.fulfill(
        json={"status": "ok", "msg": "", "data": payload}
    )


def check_findings(drawer, portrait):
    for css_class, field in (("strengths", "strengths"), ("risks", "risks")):
        item = portrait[field][0]
        finding = drawer.locator(f".finding-pane.{css_class} details").first
        toggle = finding.locator("summary")
        toggle.focus()
        toggle.press("Enter")
        expect(finding).to_have_attribute("open", "")
        expect(finding).to_contain_text(item["title"])
        expect(finding).to_contain_text(item["detail"])
        expect(finding.locator("blockquote").first).to_have_text(
            item["evidence"][0]["snippet"]
        )
        toggle.press("Enter")
        expect(finding.locator("blockquote").first).not_to_be_visible()


def check_rebuild_conflict(page, drawer, portrait):
    payloads = []

    def conflict(route):
        payloads.append(route.request.post_data_json)
        envelope(route, 409, "画像版本已变更，请刷新后再试。", 40901)

    page.route("**/v1/talents/*/profile/rebuild", conflict)
    drawer.get_by_role("button", name="重新生成画像").click()
    reason = drawer.get_by_label("重建原因", exact=True)
    expect(reason).to_be_focused()
    submit = drawer.get_by_role("button", name="确认重新生成")
    expect(submit).to_be_disabled()
    reason.fill("浏览器隔离测试")
    submit.click()
    error = drawer.get_by_role("alert")
    expect(error).to_contain_text("画像版本已变更")
    expect(submit).to_be_disabled()
    assert payloads == [
        {
            "expectedTalentVersion": portrait["talentVersion"],
            "expectedProfileVersion": portrait["profileVersion"],
            "reason": "浏览器隔离测试",
        }
    ], "Rebuild request did not match the displayed version pair"
    error.get_by_role("button", name="刷新档案").click()
    expect(submit).to_be_enabled()
    drawer.get_by_role("button", name="取消").click()


def check_unavailable_states(page, drawer, portrait, profile_url):
    for state, label in (
        (1, "待生成"),
        (5, "生成中"),
        (6, "待更新"),
        (3, "已撤下"),
        (4, "失败"),
    ):
        message = f"测试状态：{label}"
        payload = {
            **portrait,
            "state": state,
            "message": message,
            "dimensions": [],
            "strengths": [],
            "risks": [],
        }
        page.route(
            profile_url,
            mock_profile(payload),
            times=1,
        )
        drawer.get_by_role("button", name="刷新人才画像").click()
        expect(drawer.get_by_role("heading", name=label, exact=True)).to_be_visible()
        expect(drawer.get_by_text(message, exact=True)).to_be_visible()
        expect(drawer.get_by_role("region", name="七维证据覆盖")).to_have_count(0)
        rebuild = drawer.get_by_role("button", name="重新生成画像")
        if state in (4, 6):
            expect(rebuild).to_be_visible()
        else:
            expect(rebuild).to_have_count(0)
    drawer.get_by_role("button", name="刷新人才画像").click()
    expect(drawer.get_by_role("region", name="七维证据覆盖")).to_be_visible()


def capability_row(region, label):
    return region.get_by_role("row").filter(
        has=region.page.get_by_role("rowheader", name=label, exact=True)
    )


def check_capabilities(page, profiles):
    region = page.get_by_role("region", name="能力表现")
    for kind, (portrait, item) in profiles.items():
        page.goto(f"/talents?id={portrait['talentId']}", wait_until="networkidle")
        expect(region.get_by_role("columnheader", name="披露的熟练度")).to_be_visible()
        all_items = region.get_by_role(
            "button", name=re.compile(r"查看全部 \d+ 项能力")
        )
        if all_items.count():
            all_items.click()
        row = capability_row(region, item["label"])
        expect(row).to_be_visible()
        if item["disclosedLevel"]:
            expect(row.get_by_role("meter")).to_have_attribute(
                "aria-valuenow", str(item["disclosedLevel"])
            )
        else:
            expect(row.get_by_role("meter")).to_have_count(0)
            expect(row).to_contain_text(item["disclosedLevelText"] or "未披露")
        origin = row.get_by_role("button", name=f"查看{item['label']}的来源证据")
        expect(origin).to_contain_text("实践" if kind == "practice" else "自述")
        origin.press("Enter")
        expect(origin).to_have_attribute("aria-expanded", "true")
        expect(region.get_by_role("blockquote").first).to_have_text(
            item["evidence"][0]["snippet"]
        )
        origin.press("Enter")
        expect(origin).to_have_attribute("aria-expanded", "false")
        assert body_fits(page)

    portrait, declared = profiles["declared"]
    fixture = deepcopy(portrait)
    dimension = next(d for d in fixture["dimensions"] if d["key"] == "skill_method")
    item = next(i for i in dimension["items"] if i["label"] == declared["label"])
    # The intentionally different values catch a meter that reuses evidence coverage.
    dimension["score"] = 1
    item["disclosedLevel"] = 4
    path = f"/v1/talents/{portrait['talentId']}/profile"
    page.route(
        "**" + path,
        mock_profile(fixture),
        times=1,
    )
    page.goto(f"/talents?id={portrait['talentId']}", wait_until="networkidle")
    row = capability_row(region, item["label"])
    meter = row.get_by_role("meter", name=item["label"] + "熟练度")
    expect(meter).to_have_attribute("aria-valuenow", "4")
    expect(meter).to_have_attribute("aria-valuetext", "精通")
    axis = page.get_by_role(
        "button", name=dimension["label"] + "，证据覆盖 1 级", exact=True
    )
    expect(axis).to_be_visible()


def verify_portrait(page, drawer, row, portrait):
    talent_id = row["id"]
    chart = drawer.get_by_role("region", name="七维证据覆盖")
    check_findings(drawer, portrait)
    link = check_chart(drawer, portrait)
    source = link.get_attribute("href")
    assert source and "/resumes?id=" in source
    link.click()
    expect(page).to_have_url(re.compile(re.escape(source) + "$"))
    resume = page.get_by_role("dialog")
    expect(resume.get_by_role("region", name="档案摘要")).to_be_visible()
    resume.locator(f'a[href="/talents?id={talent_id}"]').first.click()
    expect(page).to_have_url(re.compile(rf"/talents\?id={talent_id}$"))
    expect(chart).to_be_visible()

    tabs = drawer.get_by_role("button", name=re.compile("^档案与来源"))
    tabs.click()
    expect(tabs).to_have_attribute("aria-pressed", "true")
    expect(drawer.get_by_role("heading", name="档案资料")).to_be_visible()
    expect(
        drawer.get_by_role("link", name=f"查看简历 #{row['primaryResumeId']}")
    ).to_be_visible()
    drawer.get_by_role("button", name="人才画像", exact=True).click()
    expect(chart).to_be_visible()
    expand = drawer.get_by_role("button", name="全屏查看")
    if expand.is_visible():
        expand.click()
        restore = drawer.get_by_role("button", name="恢复侧栏")
        expect(restore).to_be_visible()
        restore.click()

    profile_url = re.compile(rf"/v1/talents/{talent_id}/profile(?:\?.*)?$")
    page.route(
        profile_url, lambda route: envelope(route, 503, "暂时无法读取", 503), times=1
    )
    drawer.get_by_role("button", name="刷新人才画像").click()
    error = drawer.get_by_role("alert")
    expect(error).to_contain_text("无法读取画像")
    error.get_by_role("button", name="重新加载").click()
    expect(chart).to_be_visible()
    check_unavailable_states(page, drawer, portrait, profile_url)
    check_rebuild_conflict(page, drawer, portrait)
    expect(drawer.get_by_role("region", name="七维证据覆盖")).to_be_visible()
    drawer.get_by_role("button", name="关闭面板").press("Escape")
    expect(drawer).not_to_be_visible()
    expect(page).to_have_url(re.compile(r"/talents$"))
    assert body_fits(page), "Directory overflows after closing the profile"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--url", default="http://localhost:5173")
    parser.add_argument("--channel", default="chrome")
    parser.add_argument(
        "--practice-id", help="Verify the practiced skill on this local talent"
    )
    parser.add_argument(
        "--language-id",
        help="Verify the language grade and declared skill on this local talent",
    )
    args = parser.parse_args()
    if urlsplit(args.url).hostname not in {"localhost", "127.0.0.1", "::1"}:
        parser.error("Use a local running workspace")
    with sync_playwright() as driver:
        browser = driver.chromium.launch(channel=args.channel)
        try:
            request = driver.request.new_context(base_url=args.url)
            row, portrait = sample(request)
            capabilities = ability_samples(request, args.practice_id, args.language_id)
            for width, height in ((1440, 900), (390, 844)):
                context = browser.new_context(
                    base_url=args.url, viewport={"width": width, "height": height}
                )
                page = context.new_page()
                errors = browser_errors(page)
                try:
                    drawer = directory_flow(page, row)
                    assert body_fits(page), "Workspace overflows the viewport"
                    verify_portrait(page, drawer, row, portrait)
                    check_capabilities(page, capabilities)
                    assert not errors, f"{len(errors)} uncaught browser error(s)"
                    print(f"{width} × {height} passed")
                finally:
                    context.close()
            request.dispose()
        finally:
            browser.close()


if __name__ == "__main__":
    main()
