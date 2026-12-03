"""Read-only browser acceptance for a running talent workspace with published profiles."""

import argparse
import re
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
    chart = drawer.get_by_role("region", name="七维资料覆盖图")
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
        expect(drawer.get_by_role("region", name="七维资料覆盖图")).to_have_count(0)
        expect(drawer.locator("[data-facet]")).to_have_count(0)
        expect(drawer.get_by_role("button", name="对照岗位要求")).to_have_count(0)
        rebuild = drawer.get_by_role("button", name="重新生成画像")
        if state in (4, 6):
            expect(rebuild).to_be_visible()
        else:
            expect(rebuild).to_have_count(0)
        if state in (3, 6):
            tab(drawer, "来源与证据").click()
            expect(drawer.locator("details.source-record")).to_have_count(0)
            expect(
                drawer.get_by_role(
                    "link", name=f"查看简历 #{portrait['primaryResumeId']}"
                )
            ).to_be_visible()
            tab(drawer, "人才画像").click()
            expect(
                drawer.get_by_role("heading", name=label, exact=True)
            ).to_be_visible()
    drawer.get_by_role("button", name="刷新人才画像").click()
    expect(drawer.get_by_role("navigation", name="人才画像目录")).to_be_visible()


def tab(drawer, label):
    return drawer.get_by_role("button", name=label, exact=True)


def check_evidence_page(page, drawer, portrait):
    tab(drawer, "来源与证据").press("Enter")
    search = drawer.get_by_role("searchbox", name="查找来源与证据")
    expect(search).to_be_visible()
    records = drawer.locator("details.source-record")
    expect(records.first).to_be_visible()
    facts = [
        i
        for g in portrait["featureGroups"] + portrait["dimensions"]
        for i in g["items"]
    ]
    keys = {
        (e["resumeId"], e["revision"], e["sourceType"], e["recordId"])
        for fact in facts + portrait["strengths"] + portrait["risks"]
        for e in fact["evidence"]
    }
    more = drawer.get_by_role("button", name="显示更多证据")
    while more.count():
        more.click()
    assert records.count() >= len(keys)
    search.fill("acceptance-no-such-proof-f953")
    expect(records).to_have_count(0)
    search.fill("")
    record = records.first
    record.locator("summary").press("Enter")
    expect(record).to_have_attribute("open", "")
    expect(record.locator("blockquote").first).to_be_visible()
    link = record.locator('a[href*="/resumes?id="]').first
    source = link.get_attribute("href")
    assert source
    link.click()
    expect(page).to_have_url(re.compile(re.escape(source) + "$"))
    resume = page.get_by_role("dialog")
    expect(resume.get_by_role("region", name="档案摘要")).to_be_visible()
    resume.get_by_role("link", name="查看人才画像", exact=True).click()
    expect(page).to_have_url(
        re.compile(rf"/talents\?id={portrait['talentId']}&tab=sources$")
    )
    expect(tab(drawer, "来源与证据")).to_have_attribute("aria-pressed", "true")
    radar = drawer.get_by_role("region", name="七维资料覆盖图")
    open_chart = drawer.locator("summary").filter(has_text="七维证据覆盖")
    if not radar.is_visible():
        open_chart.press("Enter")
    check_chart(drawer, portrait)
    tab(drawer, "人才画像").click()


def verify_portrait(page, drawer, row, portrait):
    talent_id = row["id"]
    nav = drawer.get_by_role("navigation", name="人才画像目录")
    expect(nav).to_be_visible()
    expect(drawer.locator("blockquote, details.source-record")).to_have_count(0)
    expect(drawer.get_by_role("region", name="七维资料覆盖图")).to_have_count(0)
    check_evidence_page(page, drawer, portrait)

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
    expect(nav).to_be_visible(timeout=15000)
    check_unavailable_states(page, drawer, portrait, profile_url)
    check_rebuild_conflict(page, drawer, portrait)
    expect(nav).to_be_visible()
    drawer.get_by_role("button", name="关闭面板").press("Escape")
    expect(drawer).not_to_be_visible()
    expect(page).to_have_url(re.compile(r"/talents$"))
    assert body_fits(page), "Directory overflows after closing the profile"


def check_selected_source(page, request, talent_id, group_key, basis):
    if not talent_id:
        return
    portrait = response_data(request, f"/v1/talents/{talent_id}/profile")
    group = next(g for g in portrait["featureGroups"] if g["key"] == group_key)
    item = next(
        i for i in group["items"] if i["basis"] == basis and not i["historical"]
    )
    page.goto(f"/talents?id={talent_id}", wait_until="networkidle")
    drawer = page.get_by_role("dialog")
    tab(drawer, "来源与证据").click()
    search = drawer.get_by_role("searchbox", name="查找来源与证据")
    search.fill(item["evidence"][0]["snippet"][:24])
    records = drawer.locator("details.source-record")
    expect(records.first).to_be_visible()
    records.first.locator("summary").press("Enter")
    expect(
        records.first.locator("blockquote")
        .filter(has_text=item["evidence"][0]["snippet"])
        .first
    ).to_be_visible()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--url", default="http://localhost:5173")
    parser.add_argument("--channel", default="chrome")
    parser.add_argument(
        "--practice-id", help="Check a real skill practice in the source register"
    )
    parser.add_argument(
        "--language-id",
        help="Check a real disclosed language grade in the source register",
    )
    args = parser.parse_args()
    if urlsplit(args.url).hostname not in {"localhost", "127.0.0.1", "::1"}:
        parser.error("Use a local running workspace")
    with sync_playwright() as driver:
        browser = driver.chromium.launch(channel=args.channel)
        try:
            request = driver.request.new_context(base_url=args.url)
            row, portrait = sample(request)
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
                    check_selected_source(
                        page, request, args.practice_id, "skill", "skill_practice"
                    )
                    check_selected_source(
                        page, request, args.language_id, "language", "language_record"
                    )
                    assert not errors, f"{len(errors)} uncaught browser error(s)"
                    print(f"{width} × {height} passed")
                finally:
                    context.close()
            request.dispose()
        finally:
            browser.close()


if __name__ == "__main__":
    main()
