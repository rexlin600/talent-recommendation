"""Read-only browser acceptance for a running talent workspace with published profiles."""

import argparse
import re
from urllib.parse import urlsplit

from playwright.sync_api import expect, sync_playwright
from verify_resume_detail import check_intent_presentation

PORTRAIT_CHAPTERS = [
    "基本信息", "个人优势", "岗位要求对照", "求职意向", "教育经历", "工作经历", "项目经历", "技能与资质", "岗位画像标签",
]
SUMMARY_COLUMNS = (
    ("industry", "行业", "industries"),
    ("position", "岗位", "positions"),
    ("roleTags", "岗位标签", "profileRoleTags"),
)
DIRECTORY_LAYOUT_KEY = "recruitment-table-talent-directory"


def expect_portrait_chapters(drawer, portrait):
    reviews = (portrait.get("modelAssistance") or {}).get("items")
    enabled = ["模型辅助复核"] if reviews else []
    chapters = [*PORTRAIT_CHAPTERS[:-1], *enabled, PORTRAIT_CHAPTERS[-1]]
    navigation = drawer.get_by_role("navigation", name="人才画像目录", exact=True)
    expect(navigation).to_be_visible()
    expect(navigation.get_by_role("button")).to_have_count(len(chapters))
    for index, chapter in enumerate(chapters):
        expect(navigation.get_by_role("button").nth(index)).to_contain_text(chapter)
    expect(drawer.locator(".portrait-chapter > header > h3")).to_have_text(chapters)


def check_chapter_navigation(page, drawer):
    navigation = drawer.get_by_role("navigation", name="人才画像目录", exact=True)
    basic = drawer.get_by_role("region", name="基本信息", exact=True)
    first = navigation.get_by_role("button", name="基本信息", exact=True)
    expect(first).to_have_attribute("aria-current", "location")
    nav_box, basic_box = navigation.bounding_box(), basic.bounding_box()
    if page.viewport_size["width"] >= 1000:
        expect(navigation.get_by_text("档案目录", exact=True)).to_be_visible()
        assert basic_box["x"] + basic_box["width"] <= nav_box["x"] + 1
    else:
        assert nav_box["y"] + nav_box["height"] <= basic_box["y"] + 1
        assert navigation.evaluate("node => node.scrollWidth > node.clientWidth")

    work = navigation.get_by_role("button", name=re.compile(r"^工作经历"))
    work.click()
    expect(work).to_have_attribute("aria-current", "location")
    heading = drawer.get_by_role("heading", name="工作经历", exact=True)
    expect(heading).to_be_focused()
    scroller = drawer.locator(".drawer-body")
    assert scroller.evaluate("node => node.scrollTop > 0")
    if page.viewport_size["width"] < 1000:
        last = navigation.get_by_role("button", name=re.compile(r"^岗位画像标签"))
        last.click()
        expect(last).to_have_attribute("aria-current", "location")
        assert navigation.evaluate("node => node.scrollLeft > 0")

    scroller.evaluate("node => node.scrollTop = 0")
    expect(first).to_have_attribute("aria-current", "location")


def response_data(request, path):
    response = request.get(path)
    assert response.ok, f"API returned {response.status}"
    return response.json()["data"]


def sample(request):
    directory = response_data(request, "/v1/talents?pageSize=100")
    for row in directory["list"]:
        if row["profileState"] == 2:
            return row, response_data(request, f"/v1/talents/{row['id']}/profile")
    raise AssertionError("A published portrait is required")


def check_summary_cells(record, row):
    for column, label, field in SUMMARY_COLUMNS:
        cell = record.locator(f'[data-column="{column}"]')
        values = row[field]
        if values:
            for value in values:
                expect(cell).to_contain_text(value, use_inner_text=True)
        else:
            expect(cell).to_have_text(
                re.compile(rf"^(?:{label}\s*)?—$"), use_inner_text=True
            )


def column_keys(table):
    return table.locator("thead th[data-column]").evaluate_all(
        "items => items.map(item => item.dataset.column)"
    )


def check_directory_summary_columns(page, row):
    populated = {
        **row,
        "industries": ["测试新能源制造", "测试商用设备"],
        "positions": ["测试区域销售", "测试售前顾问"],
        "profileRoleTags": ["测试续约管理", "测试团队统筹"],
    }
    empty = {
        **row,
        "id": str(int(row["id"]) + 1),
        "industries": [],
        "positions": [],
        "profileRoleTags": [],
    }
    directory = {
        "list": [populated, empty],
        "total": 2,
        "pageNo": 1,
        "pageSize": 10,
        "stateCounts": {str(row["state"]): 2},
    }
    directory_url = re.compile(r"/v1/talents(?:\?.*)?$")
    page.route(
        directory_url,
        lambda route: route.fulfill(json={"status": "ok", "msg": "", "data": directory}),
    )
    try:
        page.goto("/talents", wait_until="networkidle")
        table = page.get_by_role("table", name="人才档案", exact=True)
        expect(table.locator("tbody tr")).to_have_count(2)
        for column, label, _ in SUMMARY_COLUMNS:
            expect(table.locator(f'thead th[data-column="{column}"]')).to_have_text(label)
        columns = column_keys(table)
        new_columns = [column for column, _, _ in SUMMARY_COLUMNS]
        advantage = columns.index("portrait")
        assert columns[max(0, advantage - len(new_columns)):advantage] == new_columns
        for index, example in enumerate(directory["list"]):
            check_summary_cells(table.locator("tbody tr").nth(index), example)

        if page.viewport_size["width"] >= 1000:
            legacy = ["candidate", "portrait", "work", "intent", "risk", "actions"]
            saved = {"order": legacy, "widths": {"intent": 150}, "hidden": ["risk"]}
            page.evaluate(
                "([key, layout]) => localStorage.setItem(key, JSON.stringify(layout))",
                [DIRECTORY_LAYOUT_KEY, saved],
            )
            page.reload(wait_until="networkidle")
            restored = column_keys(table)
            assert [column for column in restored if column not in new_columns] == [
                column for column in legacy if column != "risk"
            ]
            advantage = restored.index("portrait")
            assert restored[max(0, advantage - len(new_columns)):advantage] == new_columns
            expect(
                table.get_by_role("separator", name="调整求职意向列宽", exact=True)
            ).to_have_attribute("aria-valuenow", "150")
    finally:
        page.unroute(directory_url)
        page.evaluate("key => localStorage.removeItem(key)", DIRECTORY_LAYOUT_KEY)


def check_list_primary_resume_projection(page):
    directory = response_data(page.request, "/v1/talents?pageSize=10")
    table = page.get_by_role("table", name="人才档案", exact=True)
    for talent in directory["list"]:
        record = table.locator("tbody tr").filter(
            has=page.locator(f'a[href="/talents?id={talent["id"]}"]')
        )
        check_summary_cells(record, talent)
        if not talent.get("primaryResumeId"):
            continue
        resume = response_data(page.request, f'/v1/resumes/{talent["primaryResumeId"]}')
        profile = resume.get("profile") or {}
        paths = (resume.get("dictionaryLabels") or {}).get("regionPath") or {}
        location = paths.get((profile.get("basic") or {}).get("currentCityCode"))
        if location:
            expect(record.locator('[data-column="candidate"]')).to_contain_text(location)
        disclosed = profile.get("intents") or []
        # A source may disclose alternatives without choosing a main intention.
        if disclosed and not any(intent.get("isPrimary") for intent in disclosed):
            visible = next((intent for intent in disclosed if any(
                intent.get(field) not in (None, "") for field in (
                    "expectedTitle", "expectedCity", "expectedCityRaw", "expectedCityCode",
                    "salaryText", "salaryMin", "salaryMax", "noticePeriodDays",
                )
            )), None)
            if not visible:
                continue
            cell = record.locator('[data-column="intent"]')
            if title := visible.get("expectedTitle"):
                expect(cell).to_contain_text(title)
            if city := paths.get(visible.get("expectedCityCode")):
                expect(cell).to_contain_text(city)
            if salary := visible.get("salaryText"):
                expect(cell).to_contain_text(salary)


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
    expect(drawer.get_by_text(row["name"], exact=True).first).to_be_visible()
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


def check_list_actions(page, row, portrait):
    page.goto("/talents", wait_until="networkidle")
    check_list_primary_resume_projection(page)
    table = page.get_by_role("table", name="人才档案", exact=True)
    record = table.locator("tbody tr").filter(
        has=page.locator(f'a[href="/talents?id={row["id"]}"]')
    )
    actions = record.locator('[data-column="actions"] .cell-actions')
    expect(record.locator('[data-column="candidate"]')).not_to_contain_text(
        re.compile(r"#\s*\d+")
    )
    detail = actions.get_by_role("link", name="详情", exact=True)
    trigger = actions.get_by_role("button", name=re.compile("重新生成"))
    expect(actions).to_have_text(re.compile(r"^详情\s*重新生成$"))
    expect(detail).to_have_attribute("href", f'/talents?id={row["id"]}')
    detail_box, trigger_box = detail.bounding_box(), trigger.bounding_box()
    assert detail_box["x"] + detail_box["width"] <= trigger_box["x"]
    assert abs(
        detail_box["y"] + detail_box["height"] / 2
        - trigger_box["y"] - trigger_box["height"] / 2
    ) <= 2, "List actions should share one horizontal line"

    requests = []
    route_pattern = "**/v1/talents/*/profile/rebuild"

    def rebuild(route):
        assert urlsplit(route.request.url).path == f'/v1/talents/{row["id"]}/profile/rebuild'
        requests.append(route.request.post_data_json)
        if len(requests) == 1:
            envelope(route, 409, "画像版本已变更，请刷新后再试。", 40901)
        else:
            mock_profile({**portrait, "state": 6})(route)

    page.route(route_pattern, rebuild)
    try:
        dialog = page.get_by_role("dialog", name="重新生成画像", exact=True)
        reason = dialog.get_by_label("重建原因", exact=True)
        cancel = dialog.get_by_role("button", name="取消", exact=True)
        submit = dialog.get_by_role("button", name="确认重新生成", exact=True)
        reason_text = "浏览器隔离测试"

        trigger.click()
        expect(dialog).to_be_visible()
        expect(reason).to_be_focused()
        box = dialog.bounding_box()
        assert abs(2 * box["x"] + box["width"] - page.viewport_size["width"]) <= 2
        assert abs(2 * box["y"] + box["height"] - page.viewport_size["height"]) <= 2
        expect(page).to_have_url(re.compile(r"/talents$"))
        expect(page.get_by_role("dialog", name="人才档案", exact=True)).to_have_count(0)
        expect(submit).to_be_disabled()
        reason.fill("   ")
        expect(submit).to_be_disabled()
        reason.fill(reason_text)
        cancel.click()
        expect(dialog).not_to_be_visible()
        expect(trigger).to_be_focused()
        assert not requests, "Cancelling the dialog cannot request a rebuild"

        trigger.press("Enter")
        expect(dialog).to_be_visible()
        expect(reason).to_have_value("")
        reason.press("Escape")
        expect(dialog).not_to_be_visible()
        expect(trigger).to_be_focused()
        assert not requests, "Dismissing the dialog cannot request a rebuild"

        trigger.click()
        expect(dialog).to_be_visible()
        reason.fill(reason_text)
        submit.click()
        expect(dialog.get_by_role("alert")).to_contain_text("画像版本已变更")
        expect(submit).to_be_disabled()
        expect(page).to_have_url(re.compile(r"/talents$"))
        cancel.click()

        trigger.click()
        expect(dialog).to_be_visible()
        reason.fill(reason_text)
        submit.click()
        expect(dialog).not_to_be_visible()
        expect(page.get_by_role("status").filter(has_text="重建请求已登记。")).to_be_visible()
        expect(page).to_have_url(re.compile(r"/talents$"))
        assert requests == [
            {
                "expectedTalentVersion": portrait["talentVersion"],
                "expectedProfileVersion": portrait["profileVersion"],
                "reason": reason_text,
            }
        ] * 2
    finally:
        page.unroute(route_pattern, rebuild)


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
        expect(drawer.get_by_text(message, exact=True)).to_be_visible()
        expect(
            drawer.get_by_role("region", name="基本信息", exact=True)
        ).to_be_visible()
        expect(drawer.get_by_role("region", name="七维画像", exact=True)).to_have_count(
            0
        )
        expect(drawer.locator("[data-facet]")).to_have_count(0)
        expect(drawer.get_by_role("button", name="对照岗位要求")).to_have_count(0)
        rebuild = drawer.get_by_role("button", name="重新生成画像")
        if state in (4, 6):
            expect(rebuild).to_be_visible()
        else:
            expect(rebuild).to_have_count(0)
        if state in (3, 6):
            tab(drawer, "来源与证据").click()
            basics = drawer.get_by_role("region", name="基本信息", exact=True)
            expect(basics.locator(".record-status").first).to_be_visible()
            expect(basics.get_by_role("region", name="七维画像", exact=True)).to_have_count(0)
            expect(
                drawer.locator(
                    f'a[href*="/resumes?id={portrait["primaryResumeId"]}"]'
                ).first
            ).to_be_visible()
            tab(drawer, "人才画像").click()
            expect(drawer.get_by_text(message, exact=True)).to_be_visible()
    drawer.get_by_role("button", name="刷新人才画像").click()
    expect_portrait_chapters(drawer, portrait)


def tab(drawer, label):
    return drawer.get_by_role("button", name=label, exact=True)


def chapter_styles(drawer):
    styles = {}
    for title in ("基本信息", "教育经历", "工作经历", "项目经历"):
        chapter = drawer.get_by_role("region", name=title, exact=True)
        expect(chapter).to_be_visible()
        styles[title] = chapter.evaluate("""chapter => {
            const s = getComputedStyle(chapter);
            const title = getComputedStyle(chapter.querySelector('h3'));
            return [s.padding, title.fontSize, title.fontWeight, title.color];
        }""")
    return styles


def experience_field_styles(drawer):
    styles = {}
    for chapter in ("教育经历", "工作经历", "项目经历"):
        scope = drawer.get_by_role("region", name=chapter, exact=True)
        fields = scope.locator(
            '.read-field:is([data-field-key="schoolName"], [data-field-key="majorName"], '
            '[data-field-key="companyName"], [data-field-key="positionTitle"], '
            '[data-field-key="projectName"], [data-field-key="responsibilities"])'
        )
        styles[chapter] = fields.evaluate_all("""fields => Object.fromEntries(fields.map(field => {
            const label = field.querySelector('dt');
            const value = field.querySelector('dd');
            const text = value.querySelector('[data-resume-unmatched], .resume-field-value, span') || value;
            const fieldStyle = getComputedStyle(field);
            const dateStyle = getComputedStyle(field.closest('.resume-experience-row').querySelector('.resume-experience-period'));
            return [field.dataset.fieldKey + '/' + text.textContent.trim(), [label.textContent.trim(),
                fieldStyle.display, fieldStyle.paddingBlock, fieldStyle.borderBottomWidth,
                getComputedStyle(text).color, getComputedStyle(text).fontSize, dateStyle.borderInlineEndWidth]];
        }))""")
    return styles


def check_primary_resume(page, drawer, portrait):
    basics = drawer.get_by_role("region", name="基本信息", exact=True)
    primary = basics.get_by_role("link", name="查看主简历", exact=True)
    resume_id, talent_id = portrait["primaryResumeId"], portrait["talentId"]
    expect(primary).to_have_attribute("href", f"/resumes?id={resume_id}&fromTalent={talent_id}")
    primary.click()
    page.wait_for_url(f"**/resumes?id={resume_id}&fromTalent={talent_id}")
    summary = drawer.get_by_role("region", name="档案摘要", exact=True)
    years = summary.locator(".dossier-work-years").inner_text()
    mapped = drawer.locator(".resume-mapping-summary span").all_text_contents()
    summary.get_by_role("link", name="查看人才画像", exact=True).click()
    expect(tab(drawer, "人才画像")).to_have_attribute("aria-pressed", "true")
    if years != "工作年限 -":
        expect(primary.locator("xpath=preceding-sibling::*[1]")).to_have_text(years)
    if mapped:
        expect(basics.locator(".resume-mapping-summary span")).to_have_text(mapped)


def check_linked_resumes(page, drawer, portrait):
    portrait_styles = chapter_styles(drawer)
    portrait_fields = experience_field_styles(drawer)
    basics = drawer.get_by_role("region", name="基本信息", exact=True)
    portrait_details = basics.inner_text()
    page.goto(
        f"/talents?id={portrait['talentId']}&tab=sources", wait_until="networkidle"
    )
    tab_linked = tab(drawer, "来源与证据")
    expect(tab_linked).to_have_attribute("aria-pressed", "true")
    expect(drawer.get_by_role("navigation", name="人才画像目录", exact=True)).to_have_count(0)
    expect(basics.get_by_role("region", name="七维画像", exact=True)).to_be_visible()
    assert basics.inner_text() == portrait_details, "Both tabs should show the same talent card."
    sources = drawer.get_by_role("table", name="关联简历列表", exact=True)
    expect(sources.locator("thead th")).to_have_text([
        "ID/编号", "简历名称", "来源渠道", "接入方式", "简历状态", "更新人", "更新时间", "操作",
    ])
    resume_id = portrait["primaryResumeId"]
    details = response_data(page.request, f"/v1/talents/{portrait['talentId']}")
    expect(sources.locator("tbody tr")).to_have_count(len(details["sources"]))
    link = sources.locator(f'a[href*="/resumes?id={resume_id}"]').first
    expect(link).to_be_visible()
    metadata = next(item for item in details["sources"] if item["resumeId"] == resume_id)
    source = link.locator("xpath=ancestor::tr[1]")
    expect(source.get_by_role("cell").first).to_have_text(resume_id)
    expect(link).to_have_text(metadata["fileName"] or f"简历 #{resume_id}")
    expect(source.get_by_text("主简历", exact=True)).to_be_visible()
    preview = source.get_by_role("button", name="预览原件", exact=True)
    download = source.get_by_role("link", name="下载原件", exact=True)
    if metadata["fileAvailable"]:
        preview.click()
        preview_dialog = page.get_by_role("dialog", name="简历原件预览", exact=True)
        expect(preview_dialog).to_be_visible()
        preview_dialog.get_by_role("button", name="关闭原件预览", exact=True).click()
        expect(preview_dialog).to_have_count(0)
        expect(preview).to_be_focused()
        expect(download).to_have_attribute("href", f"/v1/resumes/{resume_id}/original")
        with page.expect_download() as downloaded:
            download.click()
        assert downloaded.value.failure() is None
    else:
        expect(preview).to_have_count(0)
        expect(download).to_have_count(0)
    assert body_fits(page), "The linked résumé table overflows the page."
    link.click()
    page.wait_for_url(re.compile(r"/resumes\?"))
    expect(drawer.get_by_role("navigation", name="档案明细目录")).to_be_visible()
    assert chapter_styles(drawer) == portrait_styles
    resume_fields = experience_field_styles(drawer)
    for chapter, fields in portrait_fields.items():
        matching = fields.keys() & resume_fields[chapter].keys()
        if resume_fields[chapter]:
            assert matching, f"{chapter} should share field rows with its primary résumé"
        for key in matching:
            assert fields[key] == resume_fields[chapter][key], f"{chapter}: {key} has inconsistent presentation"
    summary = drawer.get_by_role("region", name="档案摘要", exact=True)
    summary.get_by_role("link", name="查看人才画像", exact=True).click()
    expect(tab(drawer, "人才画像")).to_have_attribute("aria-pressed", "true")


def check_basic_layout(page, drawer, row, portrait):
    basic = drawer.get_by_role("region", name="基本信息", exact=True)
    radar = basic.get_by_role("region", name="七维画像", exact=True)
    name = basic.get_by_role("heading", name=row["name"], exact=True)
    expect(name).to_be_visible()
    expect(radar).to_be_visible()
    expect(radar.get_by_text("七维画像", exact=True)).to_have_count(0)
    axes = radar.get_by_role("group", name="画像维度", exact=True)
    scores = portrait["coverageScores"]
    assert len(scores) == 7
    assert scores[0]["key"] == "basic" and scores[0]["total"] == 10
    assert scores[0]["score"] == scores[0]["count"] / 10
    for score in scores:
        axis = axes.locator(f'[data-axis="{score["key"]}"]')
        expect(axis.get_by_text(score["label"], exact=True)).to_be_visible()
        expect(axis.get_by_text(f'{score["score"]:.1f}', exact=True)).to_be_visible()
        assert 0 <= score["score"] <= 1
    expect(radar.get_by_text(re.compile(r"证据|来源片段"))).to_have_count(0)
    header = basic.locator(".name-line")
    expect(header.get_by_text(re.compile(r"^#\d+$"))).to_have_count(0)
    expect(header.locator(".work-duration")).to_contain_text("工作年限")
    expect(header.get_by_role("link", name="查看主简历", exact=True)).to_be_visible()
    expect(header.locator(".record-status").first).to_be_visible()
    facts = basic.locator(".identity-facts")
    for index, labels in enumerate(
        (
            ["性别", "出生年月", "所在地"],
            ["学历", "学校/专业"],
            ["最近任职"],
            ["总工龄", "平均任期", "换工作次数"],
        )
    ):
        expect(facts.nth(index).locator("dt")).to_have_text(labels)
    if row.get("currentLocation"):
        expect(facts.nth(0).locator("dd").nth(2)).to_have_text(row["currentLocation"])
    employment = "/".join(filter(None, (row.get("company"), row.get("position"))))
    if employment:
        expect(facts.nth(2).get_by_text(employment, exact=True)).to_be_visible()
    values = facts.nth(3).locator("dd")
    for index, warned in (
        (
            1,
            portrait.get("avgTenureMonths") is not None and portrait["avgTenureMonths"] < 12,
        ),
        (2, portrait.get("jobChangeCount") is not None and portrait["jobChangeCount"] > 3),
    ):
        classes = values.nth(index).get_attribute("class") or ""
        assert ("metric-warning" in classes.split()) == warned
    expect(basic.get_by_role("region", name="岗位画像标签", exact=True)).to_have_count(0)
    tags = drawer.get_by_role("region", name="岗位画像标签", exact=True)
    expect(tags.get_by_role("link")).to_have_count(0)
    name_box, chart_box = [item.bounding_box() for item in (name, radar)]
    if page.viewport_size["width"] >= 1000:
        assert name_box["x"] + name_box["width"] <= chart_box["x"] + 1
        assert chart_box["y"] <= name_box["y"] + name_box["height"]
    else:
        assert name_box["y"] + name_box["height"] <= chart_box["y"] + 1
    assert basic.evaluate("node => node.scrollWidth <= node.clientWidth + 1")


def check_timeline_overlaps(drawer, portrait):
    assessment = portrait.get("riskAssessment") or {}
    codes = {"EDUCATION_PERIOD_OVERLAP", "CAREER_PERIOD_OVERLAP", "OVERLAPPING_FULL_TIME"}
    evidence = set()
    for check in assessment.get("checks", []):
        overlaps = [item for item in check["items"] if item["code"] in codes]
        if check["status"] != "triggered" or not overlaps:
            continue
        risks = drawer.get_by_role("region", name="风险与冲突", exact=True)
        badge = risks.locator('li[data-tone="conflict"]').filter(
            has_text=re.compile(rf'^{re.escape(check["label"])}$')
        )
        expect(badge).to_have_count(1)
        evidence.update(
            (ref["sourceType"], ref["resumeId"], ref["revision"], ref["recordId"])
            for item in overlaps for ref in item["evidence"]
        )
    dimensions = {group["key"]: group["items"] for group in portrait["dimensions"]}
    for key, title, source in (
        ("education", "教育经历", "resume_education"),
        ("experience", "工作经历", "resume_work_experience"),
        ("experience", "项目经历", "resume_project_experience"),
    ):
        count = sum(
            any(
                ref["sourceType"] == source
                and (source, ref["resumeId"], ref["revision"], ref["recordId"]) in evidence
                for ref in item["evidence"]
            )
            for item in dimensions[key]
        )
        chapter = drawer.get_by_role("region", name=title, exact=True)
        expect(chapter.get_by_text("时间重叠 · 待核对", exact=True)).to_have_count(count)


def check_latest_education(page, drawer, detail, profile_url, portrait):
    detail_url = re.compile(rf'/v1/talents/{detail["id"]}(?:\?.*)?$')
    school, major = "合成最近院校标准名", "合成最近专业"
    refresh = drawer.get_by_role("button", name="刷新人才画像")
    education = drawer.get_by_role("region", name="基本信息", exact=True).locator(
        ".education-facts"
    )
    education_profile = mock_profile({
        **portrait,
        "educationSummary": {"school": school, "major": major, "attributes": []},
    })
    for level, degree in ((4, "硕士"), (None, "—")):
        education_detail = mock_profile({
            **detail,
            "educationLevel": level,
            "degree": "合成旧学历",
            "school": "合成近期院校原词",
        })
        page.route(detail_url, education_detail, times=1)
        page.route(profile_url, education_profile, times=1)
        try:
            refresh.click()
            expect(education.locator("dd").nth(0)).to_have_text(degree)
            expect(education.locator("dd").nth(1)).to_have_text(f"{school}/{major}")
            expect(education.get_by_text("合成旧学历", exact=True)).to_have_count(0)
        finally:
            page.unroute(detail_url, education_detail)
            page.unroute(profile_url, education_profile)
    with page.expect_response(profile_url) as restored:
        refresh.click()
    assert restored.value.ok


def check_intent_list(page, drawer, portrait):
    intents = next(item for item in portrait["dimensions"] if item["key"] == "intent")["items"]
    if not intents:
        return
    intent_list = drawer.get_by_role("list", name="求职意向列表", exact=True)
    rows = intent_list.locator("li[data-intent-index]")
    expect(rows).to_have_count(len(intents))
    panel = drawer.get_by_role("region", name="求职意向", exact=True)
    expect(panel.get_by_text("安排与偏好", exact=True)).to_have_count(0)
    expect(panel.locator("header small, h3 small")).to_contain_text(str(len(intents)))
    navigation = drawer.get_by_role("navigation", name="人才画像目录", exact=True)
    badge = navigation.get_by_role("button", name=re.compile(r"^求职意向")).locator("small")
    expect(badge).to_have_text(str(len(intents)))
    resume = response_data(page.request, f'/v1/resumes/{portrait["primaryResumeId"]}')
    regions = (resume.get("dictionaryLabels") or {}).get("regionPath") or {}
    for i, intent in enumerate(intents):
        fields = {field["key"]: field["value"] for field in intent.get("fields", [])}
        row = rows.nth(i)
        expect(row).to_have_attribute("data-intent-index", str(i + 1))
        check_intent_presentation(row)
        if title := fields.get("expected_title"):
            expect(row.locator('[data-field-key="expectedTitle"]')).to_contain_text(title)
        if city := regions.get(fields.get("expected_city_code")):
            expect(row.locator('[data-field-key="expectedCity"]')).to_contain_text(city)
        if salary := fields.get("salary_text"):
            expect(row.locator('[data-field-key="salaryText"]')).to_contain_text(salary)
        if industry := fields.get("expected_industry"):
            expect(row.locator('[data-field-key="expectedIndustry"]')).to_contain_text(industry)
        if available_on := fields.get("available_on"):
            expect(row.locator('[data-field-key="noticePeriodDays"]')).to_contain_text(available_on)


def check_intent_wrapping(page, drawer, portrait, profile_url):
    title = "跨区域企业客户交付与数据治理顾问" + "EnterpriseDeliveryConsulting" * 7
    primary_values = {
        "expectedCity": "北京市、天津市",
        "salaryText": "28–35 千元/月，可面议",
        "noticePeriodDays": "15 天 · 2027-01-15",
    }
    secondary_values = {
        "expectedIndustry": "企业服务",
        "expectedTitle": title,
    }
    fields = {
        "expected_title": title,
        "expected_city": primary_values["expectedCity"],
        "salary_text": primary_values["salaryText"],
        "notice_period_days": "15",
        "available_on": "2027-01-15",
        "expected_job_type": "全职",
        "expected_industry": secondary_values["expectedIndustry"],
        "expected_function": "合成不可显示期望职能",
        "work_arrangement": "合成不可显示工作安排",
        "preference_note": "合成不可显示偏好",
        "reported_on": "2039-12-29",
    }
    intents = [
        {
            "label": "求职意向",
            "fields": [{"key": key, "value": value} for key, value in values.items()],
        }
        for values in (fields, {"expected_title": "独立的第二意向", "notice_period_days": "0"})
    ]
    mocked = {
        **portrait,
        "dimensions": [
            {**dimension, "items": intents} if dimension["key"] == "intent" else dimension
            for dimension in portrait["dimensions"]
        ],
    }
    handler = mock_profile(mocked)
    refresh = drawer.get_by_role("button", name="刷新人才画像")
    page.route(profile_url, handler, times=1)
    try:
        refresh.click()
        intent_list = drawer.get_by_role("list", name="求职意向列表", exact=True)
        expect(intent_list.locator("li[data-intent-index]")).to_have_count(2)
        first = intent_list.locator('li[data-intent-index="1"]')
        second = intent_list.locator('li[data-intent-index="2"]')
        expect(first.locator(".talent-intent-number")).to_have_text("1")
        expect(second.locator(".talent-intent-number")).to_have_text("2")
        check_intent_presentation(first)
        check_intent_presentation(second)
        primary = first.locator(".talent-intent-primary")
        secondary = first.locator(".talent-intent-secondary")
        for group, values in ((primary, primary_values), (secondary, secondary_values)):
            for key, value in values.items():
                expect(group.locator(f'[data-field-key="{key}"]')).to_contain_text(value)
        for text in (
            "安排与偏好", "合成不可显示工作安排", "合成不可显示偏好",
            "2039-12-29", "全职", "合成不可显示期望职能",
        ):
            expect(intent_list).not_to_contain_text(text)
        expect(second.locator('[data-field-key="expectedTitle"]')).to_contain_text(
            "独立的第二意向"
        )
        expect(second.locator('[data-field-key="noticePeriodDays"]')).to_contain_text("随时")
        expect(second.locator('[data-field-key="expectedIndustry"] dd')).to_have_text("—")

        assert first.get_by_text(title, exact=True).evaluate("""element => {
            const range = document.createRange();
            range.selectNodeContents(element);
            return new Set([...range.getClientRects()].map(rect => Math.round(rect.top))).size > 1;
        }"""), "Long intent title should wrap onto multiple visible lines"
        assert intent_list.evaluate("node => node.scrollWidth <= node.clientWidth + 1")
        assert body_fits(page), "Long talent intent content overflows the page"
    finally:
        page.unroute(profile_url, handler)
        with page.expect_response(profile_url) as restored:
            refresh.click()
        assert restored.value.ok


def verify_portrait(page, drawer, row, portrait):
    talent_id = row["id"]
    expect_portrait_chapters(drawer, portrait)
    check_chapter_navigation(page, drawer)
    expect(drawer.locator("blockquote:visible, details.source-record:visible")).to_have_count(0)
    check_basic_layout(page, drawer, row, portrait)
    check_timeline_overlaps(drawer, portrait)
    check_intent_list(page, drawer, portrait)
    check_primary_resume(page, drawer, portrait)
    check_linked_resumes(page, drawer, portrait)
    profile_url = re.compile(rf"/v1/talents/{talent_id}/profile(?:\?.*)?$")
    detail = response_data(page.request, f"/v1/talents/{talent_id}")
    check_latest_education(page, drawer, detail, profile_url, portrait)
    check_intent_wrapping(page, drawer, portrait, profile_url)

    expand = drawer.get_by_role("button", name="全屏查看")
    if expand.is_visible():
        expand.click()
        restore = drawer.get_by_role("button", name="恢复侧栏")
        expect(restore).to_be_visible()
        restore.click()
    page.route(
        profile_url, lambda route: envelope(route, 503, "暂时无法读取", 503), times=1
    )
    drawer.get_by_role("button", name="刷新人才画像").click()
    error = drawer.get_by_role("alert")
    expect(error).to_contain_text("无法读取画像")
    error.get_by_role("button", name="重新加载").click()
    expect(drawer.get_by_role("alert")).to_have_count(0, timeout=15000)
    check_unavailable_states(page, drawer, portrait, profile_url)
    check_rebuild_conflict(page, drawer, portrait)
    expect_portrait_chapters(drawer, portrait)
    drawer.get_by_role("button", name="关闭面板").press("Escape")
    expect(drawer).not_to_be_visible()
    expect(page).to_have_url(re.compile(r"/talents$"))
    assert body_fits(page), "Directory overflows after closing the profile"


def check_selected_record(page, talent_id):
    if talent_id:
        page.goto(f"/talents?id={talent_id}", wait_until="networkidle")
        drawer = page.get_by_role("dialog")
        portrait = response_data(page.request, f"/v1/talents/{talent_id}/profile")
        expect_portrait_chapters(drawer, portrait)
        check_timeline_overlaps(drawer, portrait)
        expect(drawer.locator("blockquote:visible, details.source-record:visible")).to_have_count(0)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--url", default="http://localhost:5173")
    parser.add_argument("--channel", default="chrome")
    parser.add_argument(
        "--practice-id", help="Read a specific published portrait with practical skills"
    )
    parser.add_argument(
        "--language-id",
        help="Read a specific published portrait with language records",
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
                    check_directory_summary_columns(page, row)
                    check_list_actions(page, row, portrait)
                    drawer = directory_flow(page, row)
                    assert body_fits(page), "Workspace overflows the viewport"
                    verify_portrait(page, drawer, row, portrait)
                    for selected_id in (args.practice_id, args.language_id):
                        check_selected_record(page, selected_id)
                    assert not errors, f"{len(errors)} uncaught browser error(s)"
                    print(f"{width} × {height} passed")
                finally:
                    context.close()
            request.dispose()
        finally:
            browser.close()


if __name__ == "__main__":
    main()
