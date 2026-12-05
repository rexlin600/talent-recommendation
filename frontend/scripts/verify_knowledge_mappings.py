"""Verify mapping review on a local workbench and an optional isolated copy.

uv run --with playwright python frontend/scripts/verify_knowledge_mappings.py
Use --write-url only with an isolated local copy whose review state may change.
Optional local screenshots contain the actual candidate and source fields.
"""

import argparse
import json
import os
import re
from concurrent.futures import ThreadPoolExecutor
from difflib import SequenceMatcher
from pathlib import Path
from traceback import extract_tb
from urllib.parse import parse_qs, urlencode, urlsplit
from urllib.request import urlopen

from playwright.sync_api import Error, expect, sync_playwright
from verify_workbench_desktop import DESKTOP_SIZES

PAGE = "/knowledge/mappings"
API = "/v1" + PAGE
RESUMES = "/v1/resumes"
ENGINES = ("chromium", "firefox", "webkit")
GROUP_SIZE = 20
FIELD_SIZE = 10
ALIAS_LABEL = "将原词作为别名，后续简历解析和画像构建均可按此别名自动匹配"
REASON_LABEL = "处理理由（可选）"
STATUSES = {
    "pending": "待审核",
    "deferred": "暂缓",
    "ignored": "已忽略",
    "mapped": "人工已绑定",
}
ACTIONS = {
    "bind": "绑定已有词条",
    "create": "新增并绑定",
    "ignore": "忽略",
    "defer": "暂缓",
}
CATALOG_FIELDS = {
    "ethnicity": ("民族词库", "民族标准编码"),
    "school": ("院校词库", "标准院校编号"),
    "major": ("专业词库", "标准专业编码"),
    "company": ("企业词库", "标准公司编号"),
    "position": ("岗位词库", "标准岗位编码"),
    "industry": ("行业词库", "标准行业编码"),
    "function": ("职能词库", "标准职能编码"),
    "skill": ("技能与工具词库", "标准技能编码"),
    "language": ("语言词库", "标准语言编码"),
    "certificate": ("证书资质词库", "标准证书编号"),
    "region": ("地区词库", "行政区划代码"),
}


def read(base, endpoint, **query):
    suffix = f"?{urlencode(query)}" if query else ""
    with urlopen(base + endpoint + suffix, timeout=15) as stream:
        payload = json.load(stream)
    assert payload["status"] == "ok", "Expected the review response envelope."
    return payload["data"]


def collect(base, path, **query):
    page = read(base, path, pageSize=50, **query)
    rows = page["list"]
    for number in range(2, (page["total"] + 49) // 50 + 1):
        rows.extend(read(base, path, pageNo=number, pageSize=50, **query)["list"])
    assert len(rows) == page["total"], "Inconsistent page count."
    return rows


def reply(page, path, action, *, method="GET", query=None):
    def matches(response):
        url = urlsplit(response.url)
        return (
            url.path == API + "/" + path
            and response.request.method == method
            and all(
                parse_qs(url.query).get(key) == [str(value)]
                for key, value in (query or {}).items()
            )
        )

    with page.expect_response(matches) as completed:
        action()
    response = completed.value
    assert response.ok, f"{path} API returned HTTP {response.status}."
    data = response.json()
    assert data["status"] == "ok", f"{path} API returned a business error."
    return data["data"], response.request


def overview(base):
    states = {}
    for status in STATUSES:
        result = read(base, API + "/groups", view="resume", status=status, pageSize=1)
        states[status] = {
            "occurrences": result["occurrenceCount"],
            "resumes": result["resumeCount"],
        }
    terms = read(base, API + "/groups", view="term", status="pending", pageSize=1)
    states["pending"]["terms"] = terms["total"]
    return states


def normalized_term(text):
    return re.sub(r"\W+", "", text.casefold())


def plausible_existing_term(base, occurrence):
    original = normalized_term(occurrence["original"])
    if len(original) < 4 or not re.search(r"[\u3400-\u9fff]", original):
        return None
    probes = dict.fromkeys((original, original[:-1], original[-4:], original[:3]))
    options = {}
    for probe in probes:
        for entry in read(
            base, API + "/terms", catalog="position", q=probe, pageSize=20
        )["list"]:
            options[entry["reference"]] = entry
    if not options:
        return None
    candidates = [
        (SequenceMatcher(None, original, normalized_term(term["label"])).ratio(), term)
        for term in options.values()
    ]
    score, target = max(candidates, key=lambda pair: pair[0])
    return (score, occurrence, target) if score >= 0.72 else None


def choose_write_cases(base):
    pending = [
        row
        for row in collect(base, API + "/occurrences", status="pending")
        if row["editable"] and row["original"]
    ]
    positions = [row for row in pending if row["catalog"] == "position"]
    with ThreadPoolExecutor(max_workers=6) as pool:
        matches = [
            match
            for match in pool.map(
                lambda row: plausible_existing_term(base, row), positions[:24]
            )
            if match
        ]
    assert matches, (
        "No locally comparable pending position and active standard term were found."
    )
    _, bind, target = max(matches, key=lambda item: item[0])
    used = {bind["resumeId"]}
    cases = [("bind", bind, target)]
    for action, category in (
        ("create", "skill"),
        ("ignore", "company"),
        ("defer", "certificate"),
    ):
        occurrence = next(
            (
                row
                for row in pending
                if row["catalog"] == category and row["resumeId"] not in used
            ),
            None,
        )
        assert occurrence, f"No representative {category} occurrence for {action}."
        used.add(occurrence["resumeId"])
        cases.append((action, occurrence, None))
    return cases


def nested_value(data, field_path):
    for part in field_path.split("."):
        data = data[int(part)] if isinstance(data, list) else data[part]
    return data


def read_detail(base, item):
    return read(base, f"{RESUMES}/{item['resumeId']}")


def verify_effect(base, action, occurrence, old_detail, receipt):
    rid = occurrence["resumeId"]
    assert receipt["applied"] == receipt["resumeCount"] == 1, (
        f"{action} receipt counted the wrong scope."
    )
    assert not receipt["conflicts"], f"{action} returned a source conflict."
    detail = read_detail(base, occurrence)
    assert receipt["resumes"] == [{"resumeId": rid, "revision": detail["revision"]}]
    assert detail["revision"] > old_detail["revision"], (
        "Review did not advance the revision."
    )
    assert detail["status"] == old_detail["status"], (
        f"{action} changed the résumé workflow status."
    )
    assert detail["confirmedAt"] == old_detail["confirmedAt"], (
        "Review changed human confirmation."
    )
    assert detail["talentId"] == old_detail["talentId"], (
        "Review changed talent ownership."
    )
    assert nested_value(detail["profile"], occurrence["sourceField"]) == nested_value(
        old_detail["profile"], occurrence["sourceField"]
    ), "Review changed source wording."
    target = receipt["reference"]
    if action in ("bind", "create"):
        assert (
            target and nested_value(detail["profile"], occurrence["path"]) == target
        ), f"{action} reference did not reach the current résumé profile."
        status = "mapped"
    else:
        assert not target and detail["profile"] == old_detail["profile"], (
            f"{action} unexpectedly changed the résumé profile."
        )
        status = {"ignore": "ignored", "defer": "deferred"}[action]
    items = read(
        base,
        API + "/occurrences",
        resumeId=rid,
        status=status,
        catalog=occurrence["catalog"],
        path=occurrence["path"],
    )["list"]
    assert len(items) == 1 and items[0]["status"] == status, (
        f"{action} occurrence state was not persisted."
    )
    assert items[0]["id"] == occurrence["id"], "The reviewed field changed identity."
    assert items[0]["reference"] == target
    return items[0]


def session_for(browser, base, size, *, write=False, captures=False):
    width, height = size
    session = browser.new_context(
        viewport={"width": width, "height": height},
        locale="zh-CN",
        timezone_id="Asia/Shanghai",
        reduced_motion="reduce",
        device_scale_factor=2 if captures else 1,
    )
    blocked = []

    def guard(route):
        request = route.request
        address = urlsplit(request.url)
        local = address.netloc == urlsplit(base).netloc
        decision = (
            write and request.method == "POST" and address.path == API + "/decisions"
        )
        if local and (request.method == "GET" or decision):
            route.continue_()
        else:
            if local and request.method != "GET":
                blocked.append(request.method)
            route.abort()

    session.route("**/*", guard)
    page = session.new_page()
    errors = []
    page.on("pageerror", lambda error: errors.append(type(error).__name__))
    page.set_default_timeout(12000)
    return session, page, errors, blocked


def capture(page, output, label, *, full_page=False):
    if output is None:
        return
    page.evaluate("scrollTo(0, 0)")
    page.screenshot(
        path=output / f"{label}.png", animations="disabled", full_page=full_page
    )


def show_board(page, base, **query):
    suffix = f"?{urlencode(query)}" if query else ""
    data, _ = reply(
        page,
        "groups",
        lambda: page.goto(base + PAGE + suffix, wait_until="networkidle"),
        query={
            "view": query.get("view", "resume"),
            "pageNo": 1,
            "pageSize": GROUP_SIZE,
        },
    )
    expect(page.get_by_role("heading", name="词条映射审核", level=1)).to_be_visible()
    check_totals(page, data)
    return data


def check_totals(page, result):
    summary = page.locator(".summary-count")
    expect(summary.locator("b")).to_have_text(
        [str(result["occurrenceCount"]), str(result["resumeCount"])]
    )


def table(page):
    return page.get_by_role("table", name="字段出现位置", exact=True)


def occurrence_row(page, item):
    return table(page).locator(f'tbody tr[data-occurrence-id="{item["id"]}"]')


def verify_rows(page, rows, *, selected_catalog=None):
    field_table = table(page)
    term_view = (
        page.get_by_role("button", name="按词条", exact=True).get_attribute(
            "aria-pressed"
        )
        == "true"
    )
    expect(field_table).to_be_visible()
    catalog_header = field_table.get_by_role(
        "columnheader", name="目标知识库", exact=True
    )
    expect(catalog_header).to_be_visible()
    catalog_column = catalog_header.evaluate("header => header.cellIndex")
    batch_trigger = page.get_by_role("button", name="审核所选", exact=True)
    batch_checkbox = field_table.get_by_role(
        "checkbox", name="选择本页同词库字段", exact=True
    )
    if term_view:
        expect(batch_trigger).to_be_visible()
        expect(batch_checkbox).to_be_visible()
    else:
        expect(batch_trigger).to_have_count(0)
        expect(batch_checkbox).to_have_count(0)
    expect(field_table.locator("tbody tr")).to_have_count(len(rows))
    for item in rows:
        row = occurrence_row(page, item)
        expect(row).to_be_visible()
        assert row.locator(".original").text_content() == item["original"], (
            f"Field #{item['id']} source differs."
        )
        catalog_name, _ = CATALOG_FIELDS[item["catalog"]]
        catalog_cell = row.get_by_role("cell").nth(catalog_column)
        expect(catalog_cell).to_be_visible()
        expect(catalog_cell).to_have_text(catalog_name)
        expect(row.locator(".mapping-state")).to_have_text(STATUSES[item["status"]])
        metadata = (
            row.locator(".row-meta") if term_view else page.locator(".field-header p")
        )
        assert f"#{item['resumeId']}" in metadata.inner_text()
        review = row.get_by_role("button", name="审核", exact=True)
        source = row.get_by_role("link", name="查看简历", exact=True)
        expect(review).to_be_visible()
        expect(source).to_be_visible()
        assert parse_qs(urlsplit(source.get_attribute("href")).query).get("id") == [
            item["resumeId"]
        ]
        first = review.bounding_box()
        second = source.bounding_box()
        assert first and second and abs(
            first["y"] + first["height"] / 2 - second["y"] - second["height"] / 2
        ) <= 2, "Review and source actions must sit on the same row."
        if item["editable"]:
            expect(review).to_be_enabled()
        else:
            expect(review).to_be_disabled()
        checkbox = row.get_by_role("checkbox")
        if not term_view:
            expect(checkbox).to_have_count(0)
        elif item["editable"] and selected_catalog in (None, item["catalog"]):
            expect(checkbox).to_be_enabled()
        else:
            expect(checkbox).to_be_disabled()


def rows_for_group(base, group, *, status="pending"):
    selector = (
        {"resumeId": group["resumeId"]}
        if group["resumeId"]
        else {"catalog": group["catalog"], "termKey": group["termKey"]}
    )
    return read(base, API + "/occurrences", status=status, pageSize=FIELD_SIZE, **selector)[
        "list"
    ]


def verify_group_page(page, view, data, page_no):
    region = page.get_by_role("region", name="词条分组" if view == "term" else "简历分组")
    groups = region.locator(".group-row")
    expect(groups).to_have_count(len(data["list"]))
    expect(groups.locator(".group-label strong")).to_have_text(
        [group["label"] for group in data["list"]]
    )
    expected_count = min(GROUP_SIZE, max(0, data["total"] - (page_no - 1) * GROUP_SIZE))
    assert len(data["list"]) == expected_count


def change_group_page(page, view, page_no):
    button = page.get_by_role(
        "button", name="上一页分组" if page_no == 1 else "下一页分组", exact=True
    )
    result, _ = reply(
        page,
        "groups",
        button.click,
        query={"view": view, "pageNo": page_no, "pageSize": GROUP_SIZE},
    )
    verify_group_page(page, view, result, page_no)
    return result


def board_dialog(page):
    return page.get_by_role("dialog").last


def review_action(page, item=None):
    if item is not None:
        return occurrence_row(page, item).get_by_role("button", name="审核", exact=True)
    return page.get_by_role("button", name="审核所选", exact=True)


def open_review(page, item=None):
    button = review_action(page, item)
    expect(button).to_be_enabled()
    button.press("Enter")
    panel = board_dialog(page)
    expect(panel).to_be_visible()
    return panel


def cancel_review(page, item=None):
    drawer = board_dialog(page)
    cancel = drawer.get_by_role("button", name="取消", exact=True)
    if cancel.count():
        cancel.click()
    else:
        page.keyboard.press("Escape")
    expect(drawer).not_to_be_visible()
    expect(review_action(page, item)).to_be_focused()


def verify_review_scope(panel, items):
    catalog, field = CATALOG_FIELDS[items[0]["catalog"]]
    section = panel.get_by_role("region", name="处理范围", exact=True)
    scope = section.get_by_role("list", name="所选词条来源")
    expect(scope.locator(".scope-original")).to_have_text(
        [item["original"] for item in items]
    )
    for index, item in enumerate(items):
        source = scope.get_by_role("listitem").nth(index)
        if item.get("talentId"):
            expect(
                source.get_by_text(f"人才画像 #{item['talentId']}", exact=True)
            ).to_be_visible()
        else:
            expect(source.get_by_text("映射到简历字段", exact=True)).to_be_visible()
            path = item["path"].split(".")
            prefix = rf"/ {int(path[1]) + 1} / .*" if len(path) == 3 and path[1].isdigit() else ""
            expect(
                source.get_by_text(re.compile(prefix + re.escape(field) + "$"))
            ).to_be_visible()
    target = section.locator(".scope-catalog")
    expect(target.get_by_text("目标知识库", exact=True)).to_be_visible()
    expect(target.get_by_text(catalog, exact=True)).to_be_visible()
    method = panel.get_by_role("region", name="处理方式", exact=True)
    expect(
        method.get_by_role("heading", name=f"从「{catalog}」选择标准词条")
    ).to_be_visible()
    settings = panel.get_by_role("region", name="提交设置", exact=True)
    reason = settings.get_by_role("textbox", name=REASON_LABEL, exact=True)
    expect(reason).to_have_value("人工审核")
    assert reason.get_attribute("required") is None
    expect(settings.get_by_role("checkbox", name=ALIAS_LABEL, exact=True)).not_to_be_checked()


def verify_single_review(page, item, output=None):
    panel = open_review(page, item)
    verify_review_scope(panel, [item])
    for action, label in ACTIONS.items():
        if action == "create" and item["catalog"] == "region":
            continue
        expect(panel.get_by_role("radio", name=label, exact=True)).to_be_enabled()
    if item["catalog"] != "region":
        select_action(panel, "create")
        catalog, _ = CATALOG_FIELDS[item["catalog"]]
        method = panel.get_by_role("region", name="处理方式", exact=True)
        expect(
            method.get_by_role("heading", name=f"向「{catalog}」新增词条")
        ).to_be_visible()
        expect(
            method.get_by_role("heading", name=f"从「{catalog}」选择标准词条")
        ).to_have_count(0)
        if item["catalog"] == "position":
            expect(
                method.get_by_role("heading", name="从「行业词库」选择岗位所属行业 *")
            ).to_be_visible()
        select_action(panel, "bind")
    capture(page, output, "04-单条审核面板")
    cancel_review(page, item)


def evidence_for(base, item, *, source_view=False):
    endpoint = "source" if source_view else "evidence"
    query = {"maskContacts": "true"} if source_view else {}
    return [
        row
        for row in read(
            base,
            f"{RESUMES}/{item['resumeId']}/parse-tasks/{item['parseTaskId']}/{endpoint}",
            **query,
        )["evidence"]
        if row["field"] == item["sourceField"]
    ]


def verify_inline_evidence(page, base, item):
    rows = evidence_for(base, item)
    assert rows, "The selected real occurrence needs source evidence."
    field = occurrence_row(page, item)
    toggle = field.get_by_role("button", name="原文证据", exact=True)
    toggle.click()
    expect(toggle).to_have_attribute("aria-expanded", "true")
    quotes = field.locator("blockquote")
    expect(quotes).to_have_count(len(rows))
    for index, evidence in enumerate(rows):
        quote = quotes.nth(index)
        assert evidence["quote"] in quote.text_content(), (
            "Inline quotation differs from the original mapping evidence."
        )
        assert quote.locator("cite").text_content() == evidence["location"], (
            "Inline source location differs."
        )


def verify_source(page, base, item):
    source = occurrence_row(page, item).get_by_role("link", name="查看简历", exact=True)
    query = parse_qs(urlsplit(source.get_attribute("href")).query)
    expected = {
        "id": item["resumeId"],
        "mappingField": item["sourceField"],
    }
    if item["parseTaskId"]:
        expected["mappingTask"] = item["parseTaskId"]
    assert all(query.get(key) == [value] for key, value in expected.items()), (
        "Source route lost the exact occurrence anchor."
    )
    source.click()
    expect(board_dialog(page)).to_be_visible()
    if item["parseTaskId"]:
        expect(
            board_dialog(page).get_by_role("button", name="原文与证据", exact=True)
        ).to_have_attribute("aria-pressed", "true")
        proofs = (
            board_dialog(page)
            .get_by_role("table", name="字段原文映射")
            .locator("tbody tr")
        )
        mapped = evidence_for(base, item, source_view=True)
        expect(proofs).to_have_count(len(mapped))
        for index, evidence in enumerate(mapped):
            proof = proofs.nth(index)
            assert (
                proof.get_attribute("data-resume-evidence-field") == item["sourceField"]
            )
            quote = evidence["quote"] or "原引文无法唯一定位"
            assert quote == proof.get_by_role("cell").nth(0).text_content()
            assert (
                evidence["location"] == proof.get_by_role("cell").nth(1).text_content()
            )


def verify_resume_pending_link(page, base, item, output):
    page.goto(f"{base}/resumes?id={item['resumeId']}", wait_until="networkidle")
    drawer = board_dialog(page)
    field = drawer.locator(f'[data-resume-field="{item["sourceField"]}"]')
    expect(field).to_be_visible()
    expect(field).to_have_text(item["original"])
    review = drawer.get_by_role("link", name="查看词条审核", exact=True)
    href = parse_qs(urlsplit(review.get_attribute("href")).query)
    for name, value in (
        ("resumeId", item["resumeId"]),
        ("status", "pending"),
    ):
        assert href.get(name) == [value], (
            "Resume mapping link must open the pending review scope."
        )
    field.scroll_into_view_if_needed()
    capture(page, output, "08-简历详情-待审核入口")
    review.click()
    expect(page.get_by_role("heading", name="词条映射审核", level=1)).to_be_visible()
    expect(page.locator(".scope-bar")).to_be_visible()
    expect(page.get_by_role("combobox", name="审核状态")).to_have_value("pending")
    expect(table(page).locator("tbody .mapping-state").first).to_have_text("待审核")


def verify_term_batch(page, term, rows):
    first = next((row for row in rows if row["editable"]), None)
    if not first:
        return
    expect(review_action(page)).to_be_disabled()
    checkbox = occurrence_row(page, first).get_by_role("checkbox")
    checkbox.check()
    catalog, _ = CATALOG_FIELDS[first["catalog"]]
    expect(page.locator(".review-action")).to_contain_text(f"目标知识库 {catalog}")
    verify_single_review(page, first)
    expect(checkbox).to_be_checked()

    selected = [first]
    next_fields = page.get_by_role("button", name="下一页字段", exact=True)
    if next_fields.count() and next_fields.is_enabled():
        second, _ = reply(
            page,
            "occurrences",
            next_fields.click,
            query={"pageNo": 2, "pageSize": FIELD_SIZE, "catalog": first["catalog"]},
        )
        verify_rows(page, second["list"], selected_catalog=first["catalog"])
        item = next((row for row in second["list"] if row["editable"]), None)
        if item:
            occurrence_row(page, item).get_by_role("checkbox").check()
            selected.append(item)
        previous_fields = page.get_by_role("button", name="上一页字段", exact=True)
        reply(page, "occurrences", previous_fields.click, query={"pageNo": 1})
        expect(checkbox).to_be_checked()

    other_group = next(
        (
            (index, group)
            for index, group in enumerate(term["list"])
            if group["catalog"] != first["catalog"]
        ),
        None,
    )
    if other_group:
        index, group = other_group
        alternate = (
            page.get_by_role("region", name="词条分组").locator(".group-row").nth(index)
        )
        alternate_rows, _ = reply(
            page,
            "occurrences",
            alternate.click,
            query={"catalog": group["catalog"], "termKey": group["termKey"]},
        )
        verify_rows(page, alternate_rows["list"], selected_catalog=first["catalog"])
        check_page = table(page).get_by_role(
            "checkbox", name="选择本页同词库字段", exact=True
        )
        expect(check_page).to_be_disabled()
    verify_review_scope(open_review(page), selected)
    cancel_review(page)
    page.get_by_role("button", name="清空", exact=True).click()


def check_readonly(browser, base, size, output):
    session, page, errors, blocked = session_for(
        browser, base, size, captures=bool(output)
    )
    try:
        source = show_board(page, base)
        expect(page.get_by_role("button", name="按简历", exact=True)).to_have_attribute(
            "aria-pressed", "true"
        )
        verify_group_page(page, "resume", source, 1)
        assert page.evaluate(
            "document.documentElement.scrollWidth <= innerWidth + 1"
        ), "Desktop board overflowed."
        assert source["list"], "Need a pending source group."
        group = source["list"][0]
        rows = rows_for_group(base, group)
        verify_rows(page, rows)
        capture(page, output, "01-按简历审核视图")
        original = next(row for row in rows if row["editable"])
        verify_single_review(page, original, output)
        if size == (1440, 900):
            verify_submission_defaults(page, original)
        verify_inline_evidence(page, base, original)
        capture(page, output, "03-审核工作台-行内原文证据")
        if source["total"] > GROUP_SIZE:
            second = change_group_page(page, "resume", 2)
            verify_rows(page, rows_for_group(base, second["list"][0]))
            change_group_page(page, "resume", 1)
        capture_target = page.get_by_role("button", name="按词条", exact=True)
        term, _ = reply(
            page,
            "groups",
            capture_target.click,
            query={"view": "term", "pageNo": 1, "pageSize": GROUP_SIZE},
        )
        expect(capture_target).to_have_attribute("aria-pressed", "true")
        verify_group_page(page, "term", term, 1)
        check_totals(page, term)
        assert (term["occurrenceCount"], term["resumeCount"]) == (
            source["occurrenceCount"],
            source["resumeCount"],
        ), "Views disagree on the pending scope."
        term_rows = rows_for_group(base, term["list"][0])
        verify_rows(page, term_rows)
        capture(page, output, "02-按词条审核视图")
        verify_term_batch(page, term, term_rows)
        if term["total"] > GROUP_SIZE:
            second = change_group_page(page, "term", 2)
            verify_rows(page, rows_for_group(base, second["list"][0]))
            change_group_page(page, "term", 1)
            expect(occurrence_row(page, term_rows[0])).to_be_visible()
        else:
            show_board(page, base, view="term")
        verify_source(page, base, term_rows[0])
        verify_resume_pending_link(page, base, original, output)

        assert not errors and not blocked, (
            f"Browser errors: {errors}; blocked writes: {blocked}."
        )
    finally:
        session.close()


def select_action(panel, action):
    panel.get_by_role("radio", name=ACTIONS[action], exact=True).check()


def verify_submission_defaults(page, item):
    term_route = f"**{API}/terms?*"
    decision_route = f"**{API}/decisions"
    reference = "mock-review-reference"
    term = {
        "reference": reference,
        "label": "验证用标准词条",
        "qualifier": next(iter(item["qualifiers"]), None),
    }
    page.route(
        term_route,
        lambda route: route.fulfill(
            json={"status": "ok", "data": {"list": [term], "total": 1}}
        ),
    )
    page.route(
        decision_route,
        lambda route: route.fulfill(json={"status": "ok", "data": {
            "requestKey": route.request.post_data_json["requestKey"],
            "applied": 1,
            "conflicts": [],
            "reference": reference,
            "resumeCount": 1,
            "resumes": [],
        }}),
    )
    try:
        for reason, expected, publish in (
            ("  ", "人工审核", False),
            ("  核对原文  ", "核对原文", True),
        ):
            panel = open_review(page, item)
            verify_review_scope(panel, [item])
            panel.get_by_role("radio", name=re.compile(re.escape(reference))).check()
            panel.get_by_role("textbox", name=REASON_LABEL, exact=True).fill(reason)
            if publish:
                panel.get_by_role("checkbox", name=ALIAS_LABEL, exact=True).check()
            _, request = reply(
                page,
                "decisions",
                panel.get_by_role("button", name="确认提交", exact=True).click,
                method="POST",
            )
            decision = request.post_data_json
            assert decision["reason"] == expected and decision["publishAlias"] is publish
            assert decision["items"] == [
                {"id": item["id"], "revision": item["revision"]}
            ]
            expect(panel).not_to_be_visible()
            expect(review_action(page, item)).to_be_visible()
    finally:
        page.unroute(term_route)
        page.unroute(decision_route)


def choose_existing(page, panel, target, catalog):
    search = panel.get_by_role("searchbox", name="搜索标准词条")
    search.fill(target["reference"])
    results, _ = reply(
        page,
        "terms",
        lambda: search.press("Enter"),
        query={"catalog": catalog, "q": target["reference"]},
    )
    assert any(item["reference"] == target["reference"] for item in results["list"]), (
        "The target standard term cannot be selected."
    )
    option = panel.get_by_role("radio", name=re.compile(re.escape(target["reference"])))
    option.check()


def display_case(page, base, item, *, status="pending"):
    scope = {"resumeId": item["resumeId"], "catalog": item["catalog"]}
    state = show_board(page, base, **scope)
    if state["list"]:
        expect(table(page)).to_be_visible()
    if status != "pending":
        result, _ = reply(
            page,
            "groups",
            lambda: page.get_by_role("combobox", name="审核状态").select_option(status),
            query={"status": status},
        )
        check_totals(page, result)
    expect(occurrence_row(page, item)).to_be_visible()
    return occurrence_row(page, item)


def submit_case(page, base, case, output):
    action, occurrence, target = case
    old_detail = read_detail(base, occurrence)
    display_case(page, base, occurrence)
    panel = open_review(page, occurrence)
    select_action(panel, action)
    if action == "bind":
        choose_existing(page, panel, target, occurrence["catalog"])
    if action == "create":
        name = f"验收专用 {occurrence['original'][:56]}"
        panel.get_by_role("textbox", name="标准名称 *", exact=True).fill(name)
        qualifier = (
            "SKILL"
            if "SKILL" in occurrence["qualifiers"]
            else occurrence["qualifiers"][0]
        )
        panel.get_by_role("combobox", name="技能种类 *", exact=True).select_option(
            qualifier
        )
    panel.get_by_role("textbox", name=REASON_LABEL, exact=True).fill(
        f"隔离副本浏览器验收 · {ACTIONS[action]}"
    )
    term, request = reply(
        page,
        "decisions",
        panel.get_by_role("button", name="确认提交", exact=True).click,
        method="POST",
    )
    sent = request.post_data_json
    assert sent["action"] == action and sent["catalog"] == occurrence["catalog"]
    assert sent["items"] == [
        {"id": occurrence["id"], "revision": occurrence["revision"]}
    ], "Decision exceeded the manually selected scope."
    expect(board_dialog(page)).not_to_be_visible()
    result = page.get_by_role("status", name="审核结果")
    expect(result).to_contain_text("已处理 1 处，涉及 1 份简历")
    expect(result).to_contain_text(f"#{occurrence['resumeId']}")
    current = verify_effect(base, action, occurrence, old_detail, term)
    if action in ("bind", "create"):
        capture(page, output, f"05-{ACTIONS[action]}回填结果")
        row = display_case(page, base, current, status="mapped")
        expect(row.locator(".mapping-state")).to_have_text("人工已绑定")
        assert term["reference"] in row.inner_text(), (
            "The backfilled field does not show its reference."
        )
        capture(page, output, f"06-{ACTIONS[action]}后字段")
    if action == "ignore":
        row = display_case(page, base, current, status="ignored")
        expect(row.locator(".mapping-state")).to_have_text("已忽略")
        review = open_review(page, current)
        expect(
            review.get_by_role("radio", name=ACTIONS["bind"], exact=True)
        ).to_be_enabled()
        cancel_review(page, current)
        capture(page, output, "07-已忽略字段仍可重审")
    return {
        "action": action,
        "occurrenceId": occurrence["id"],
        "resumeId": occurrence["resumeId"],
        "previousRevision": occurrence["revision"],
        "revision": current["revision"],
        "status": current["status"],
    }


def check_writes(browser, base, output):
    baseline = overview(base)
    cases = choose_write_cases(base)
    session, page, errors, blocked = session_for(
        browser, base, (1440, 900), write=True, captures=bool(output)
    )
    try:
        results = [submit_case(page, base, case, output) for case in cases]
        assert not errors and not blocked, (
            f"Browser errors: {errors}; blocked writes: {blocked}."
        )
    finally:
        session.close()
    after = overview(base)
    for state, delta in (
        ("pending", -4),
        ("mapped", 2),
        ("ignored", 1),
        ("deferred", 1),
    ):
        assert after[state]["occurrences"] == baseline[state]["occurrences"] + delta, (
            f"Unexpected global effect on {state}."
        )
    return {"before": baseline, "after": after, "decisions": results}


def main(args):
    base = args.url.rstrip("/")
    assert urlsplit(base).hostname in {"127.0.0.1", "localhost", "::1"}, (
        "Use a local workbench."
    )
    write_base = args.write_url.rstrip("/") if args.write_url else None
    if write_base:
        write_address = urlsplit(write_base)
        assert write_address.hostname in {"127.0.0.1", "localhost", "::1"}, (
            "Use a local isolated write copy."
        )
        assert (
            write_address.port != (urlsplit(base).port or 80)
            and write_address.port != 15185
        ), "The read-only preview cannot receive test decisions."
    before = overview(base)
    if args.expected_pending is not None:
        assert before["pending"]["occurrences"] == args.expected_pending, (
            "Unexpected real pending occurrence count."
        )
    output = args.output
    if output:
        output.mkdir(parents=True, exist_ok=True, mode=0o700)
    checks = []
    written = None
    with sync_playwright() as playwright:
        for engine in args.browser or ENGINES:
            launch = getattr(playwright, engine).launch
            options = (
                {"channel": args.chromium_channel}
                if engine == "chromium" and args.chromium_channel
                else {}
            )
            browser = launch(**options)
            try:
                for size in DESKTOP_SIZES:
                    shots = (
                        output if engine == "chromium" and size == (1440, 900) else None
                    )
                    check_readonly(browser, base, size, shots)
                    checks.append(
                        {
                            "browser": engine,
                            "version": browser.version,
                            "viewport": list(size),
                        }
                    )
                    print(
                        f"{engine} {browser.version} {size[0]}×{size[1]} read-only passed",
                        flush=True,
                    )
            finally:
                browser.close()
        if write_base:
            options = (
                {"channel": args.chromium_channel} if args.chromium_channel else {}
            )
            browser = playwright.chromium.launch(**options)
            try:
                written = check_writes(browser, write_base, output)
                print(
                    "Four real isolated decisions and ignored-field review passed",
                    flush=True,
                )
            finally:
                browser.close()
    assert overview(base) == before, "The read-only preview was changed."
    if output:
        report = {
            "original": before,
            "browserChecks": checks,
            "isolatedWrites": written,
        }
        (output / "验收数据.json").write_text(
            json.dumps(report, ensure_ascii=False, indent=2) + "\n"
        )


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--url", default="http://127.0.0.1:15185")
    parser.add_argument(
        "--write-url",
        help="A separate local workbench that is safe for four test decisions.",
    )
    parser.add_argument("--browser", choices=ENGINES, action="append")
    parser.add_argument(
        "--chromium-channel", help="Use an installed Chromium channel such as chrome."
    )
    parser.add_argument("--expected-pending", type=int)
    parser.add_argument("--output", type=Path)
    os.umask(0o077)
    try:
        main(parser.parse_args())
    except (AssertionError, Error, KeyError, OSError, ValueError) as error:
        for frame in extract_tb(error.__traceback__):
            if Path(frame.filename).resolve() == Path(__file__).resolve():
                print(f"{frame.name}: {frame.lineno}")
        message = str(error).splitlines()
        print(
            message[0]
            if isinstance(error, AssertionError) and message
            else type(error).__name__
        )
        raise SystemExit(1) from None
