"""Exercise list and detail on a populated local résumé workbench using only GET.

Run with uv run --with playwright python frontend/scripts/verify_resume_draft_list.py.
Start with at least six parsed records, including a record pending review with
education or work. The checks use the first 50 records and derive search terms from details.
Screenshots are optional and contain the actual list in the supplied directory.
"""

import argparse
import json
import os
import re
from concurrent.futures import ThreadPoolExecutor
from copy import deepcopy
from datetime import datetime
from pathlib import Path
from struct import unpack
from traceback import extract_tb
from urllib.parse import parse_qs, urlsplit
from urllib.request import urlopen
from zoneinfo import ZoneInfo

from playwright.sync_api import Error, expect, sync_playwright
from verify_workbench_desktop import DESKTOP_SIZES

API = "/v1/resumes"
ENGINES = ("chromium", "firefox", "webkit")
COLUMNS = (
    "candidate",
    "location",
    "source",
    "work",
    "status",
    "issue",
    "createdAt",
    "completedAt",
    "actions",
)
COLUMN_LABELS = (
    "基本信息",
    "所在地",
    "来源",
    "工作经历",
    "处理状态",
    "说明",
    "接入时间",
    "解析结束时间",
    "操作",
)
FILTERS = (
    ("city", "当前城市", "basic", "currentLocation"),
    ("school", "院校", "education", "schoolName"),
    ("company", "任职公司", "work", "companyName"),
    ("position", "任职岗位", "work", "positionTitle"),
)
STATUSES = {
    1: "待解析",
    2: "解析中",
    3: "已入库",
    4: "解析失败",
    5: "待复核",
    6: "标记无效",
}
GENDERS = {1: "男", 2: "女", 3: "未知"}
EDUCATION_LEVELS = {
    1: "高中及以下",
    2: "大专",
    3: "本科",
    4: "硕士",
    5: "博士",
    6: "其他",
}
CASE_TERMS_PER_VIEWPORT = 3


def read(url, path=""):
    with urlopen(url + API + path, timeout=15) as response:
        payload = json.load(response)
    assert payload["status"] == "ok", "Expected the résumé API response envelope."
    return payload["data"]


def profile(detail):
    return detail.get("profile") or {}


def profile_state(detail):
    return (
        detail["status"],
        detail["revision"],
        detail.get("confirmedAt"),
        detail.get("profileParseTaskId"),
        detail.get("profile"),
    )


def profile_values(detail, group, key):
    data = profile(detail).get(group) or []
    records = [data] if isinstance(data, dict) else data
    keys = (key, "currentLocationRaw") if key == "currentLocation" else (key,)
    return [
        value
        for record in records
        for field in keys
        if isinstance(value := record.get(field), str) and value.strip()
    ]


def search_examples(details, current_ids):
    by_id = {item["id"]: item for item in details}
    off_page = [item for item in details if item["id"] not in current_ids]
    controls = []
    chosen_groups = set()
    for key, label, group, field in FILTERS:
        for item in off_page:
            if item["status"] != 5 or item.get("confirmedAt") or not profile(item):
                continue
            for value in profile_values(item, group, field):
                term = value.strip().splitlines()[0][:64].strip()
                matches = [
                    rid
                    for rid, detail in by_id.items()
                    if any(
                        term.casefold() in value.casefold()
                        for value in profile_values(detail, group, field)
                    )
                ]
                if matches == [item["id"]] and group not in chosen_groups:
                    controls.append((key, label, term, item["id"]))
                    chosen_groups.add(group)
                    break
            if group in chosen_groups:
                break
        if len(controls) >= CASE_TERMS_PER_VIEWPORT:
            break
    assert controls, (
        "Need a searchable profile field on a later page for a record pending review."
    )
    return controls


def table_columns(table):
    return tuple(
        table.locator("thead th[data-column]").evaluate_all(
            "nodes => nodes.map(node => node.dataset.column)"
        )
    )


def visible_ids(table):
    return table.locator("tbody .check-column input").evaluate_all(
        "nodes => nodes.map(node => node.getAttribute('aria-label').replace(/^选择 /, ''))"
    )


def wait_rows(page, table, expected):
    if not expected:
        expect(page.locator(".register-empty")).to_contain_text("没有符合条件")
    page.wait_for_function(
        """expected => JSON.stringify([...document.querySelectorAll(
           '.register-table tbody .check-column input')].map(
           input => input.getAttribute('aria-label').replace(/^选择 /, '')
        )) === JSON.stringify(expected)""",
        arg=expected,
    )
    assert visible_ids(table) == expected, (
        "List row IDs do not match the returned page."
    )


def list_response(page, action, *, param=None):
    def matches(response):
        url = urlsplit(response.url)
        return (
            url.path == API
            and response.request.method == "GET"
            and (param is None or parse_qs(url.query).get(param[0]) == [str(param[1])])
        )

    with page.expect_response(matches) as completed:
        action()
    response = completed.value
    assert response.ok, f"List API returned HTTP {response.status}."
    params = parse_qs(urlsplit(response.url).query, keep_blank_values=True)
    assert "jobSearchStatus" not in params, "The résumé list sent a job search status."
    return response.json()["data"]


def row_by_id(table, rid):
    return table.locator(f'tbody tr:has(input[aria-label="选择 {rid}"])')


def history_period(preview, *, compact=True):
    def date_label(value, precision):
        if not value:
            return ""
        width = 4 if precision == 1 else 7 if compact or precision == 2 else 10
        return value[:width].replace("-", ".") if compact else value[:width]

    start = date_label(preview.get("startDate"), preview.get("startPrecision"))
    ongoing = preview.get("isOngoing")
    end = (
        "至今"
        if ongoing
        else date_label(preview.get("endDate"), preview.get("endPrecision"))
    )
    if start and end:
        return start + (" - " if compact else " — ") + end
    if start:
        return f"{start} 起"
    return f"截至 {end}" if end and not ongoing else end


def check_work_history(cell, row, expected):
    rid = row["id"]
    assert row["workCount"] == len(expected), (
        f"Record {rid}: work count differs from displayed detail."
    )
    empty = cell.get_by_text("暂无工作经历", exact=True)
    compact = cell.locator(".resume-history-summary")
    if not expected:
        expect(empty).to_have_count(1)
        return
    expect(empty).to_have_count(0)
    cards = compact.locator("li:not(.history-more)")
    previews = row["workPreview"]
    assert len(previews) <= min(len(expected), 2), (
        f"Record {rid}: work preview exceeds its bound."
    )
    for preview in previews:
        assert any(
            all(
                preview.get(key) == entry.get(key)
                for key in ("companyName", "positionTitle", "startDate", "endDate")
            )
            for entry in expected
        ), f"Record {rid}: work preview did not come from the current profile."
    expected_cards = []
    for preview in previews:
        period = history_period(preview)
        organization, description = (
            (preview.get("companyName") or "").strip(),
            (preview.get("positionTitle") or "").strip(),
        )
        if period or organization or description:
            expected_cards.append(
                (
                    period,
                    history_period(preview, compact=False),
                    organization,
                    description,
                )
            )
    shown_cards = cards.evaluate_all(
        """cards => cards.map(card => [...card.children].map(field => ({
          tag: field.tagName, key: field.dataset.historyField, text: field.textContent.trim(), title: field.title,
          parts: [...field.children].map(part => [part.tagName, part.dataset.historyField, part.textContent]),
        })))"""
    )
    assert len(shown_cards) == len(expected_cards), (
        f"Record {rid}: work preview length differs."
    )
    for card, (period, period_title, organization, description) in zip(
        shown_cards, expected_cards, strict=True
    ):
        assert [(item["tag"], item["key"]) for item in card] == [
            ("SPAN", "period"),
            ("SPAN", "content"),
        ], f"Record {rid}: work history requires two direct fields."
        date_field, content_field = card
        assert (
            date_field["text"] == (period or "—")
            and date_field["title"] == period_title
        ), f"Record {rid}: work date or tooltip differs."
        description_label = (
            f"（{description}）" if organization and description else description
        )
        combined = organization + description_label
        parts = []
        if organization:
            parts.append(["SPAN", "organization", organization])
        if description:
            parts.append(["SPAN", "description", description_label])
        assert (
            content_field["text"] == (combined or "—")
            and content_field["parts"] == parts
        ), (
            f"Record {rid}: work history must preserve names and place the title directly beside its company."
        )
        assert content_field["title"] == combined, (
            f"Record {rid}: work tooltip lost the complete values."
        )
    if not expected_cards:
        expect(cell.get_by_text("工作记录见详情", exact=True)).to_have_count(1)
    if (remaining := len(expected) - cards.count()) > 0 and cards.count():
        assert cell.get_by_text(f"另 {remaining} 段", exact=True).count(), (
            f"Record {rid}: additional work count absent."
        )


def check_status_and_actions(row, status):
    cell = row.locator('[data-column="status"]')
    expect(cell).to_have_text(STATUSES[status], use_inner_text=True)
    expect(cell.get_by_role("button")).to_have_count(0)
    actions = row.locator('[data-column="actions"]').get_by_role("button")
    allowed = ["详情"]
    if status in {3, 4, 5}:
        allowed.append("编辑")
    if status in {4, 5}:
        allowed.append("处理")
    expect(actions).to_have_text(allowed, use_inner_text=True)


def check_all_status_actions(page, url, actual_rows):
    fixture = deepcopy(actual_rows[:6])
    finished = "2026-01-02T02:00:45Z"
    issues = {
        1: "等待重试",
        3: " ",
        4: "解析服务超时，请稍后重试",
        5: "需核对工作经历",
        6: "重复简历",
    }
    for status, row in enumerate(fixture, start=1):
        row.update(
            status=status,
            issue=issues.get(status),
            currentLocation="测试区（住址距工作地 2 km）" if status != 2 else None,
            workDurationMonths={1: 0, 2: 6, 3: 251}.get(status),
            createdAt="2026-01-02T02:00:00Z",
            parsedAt=finished if status in {3, 4, 5, 6} else None,
            parseCompletedAt=finished if status in {3, 5} else None,
        )
    fixture[2].update(age=67, genderCode=3)
    examples = fixture[0]
    examples.update(
        workCount=2,
        workPreview=[
            {
                "companyName": "合成超长公司名称" * 8,
                "positionTitle": "合成超长职位名称" * 7,
            },
            {"positionTitle": "仅有职位"},
        ],
    )
    partial_work = fixture[1]
    partial_work.update(
        workCount=2,
        workPreview=[
            {"startDate": "2024-09-01", "startPrecision": 2},
            {"companyName": "仅有公司"},
        ],
    )
    pattern = re.compile(re.escape(url + API) + r"(?:\?.*)?$")

    def substitute(route):
        status = parse_qs(urlsplit(route.request.url).query).get("status")
        rows = [fixture[int(status[0]) - 1]] if status else fixture
        route.fulfill(
            json={
                "status": "ok",
                "data": {
                    "list": rows,
                    "total": len(rows),
                    "pageNo": 1,
                    "pageSize": 10,
                    "statusCounts": {str(status): 1 for status in STATUSES},
                },
            }
        )

    page.route(pattern, substitute)
    try:
        page.goto(url + "/resumes", wait_until="networkidle")
        table = page.get_by_role("table", name="简历记录", exact=True)
        wait_rows(page, table, [row["id"] for row in fixture])
        for row in fixture:
            element = row_by_id(table, row["id"])
            check_status_and_actions(element, row["status"])
            check_intake_fields(element, row)
        for entry in (examples, partial_work):
            check_work_history(
                row_by_id(table, entry["id"]).locator('[data-column="work"]'),
                entry,
                entry["workPreview"],
            )
        first = (
            row_by_id(table, examples["id"])
            .locator('[data-column="work"] [data-history-field="content"]')
            .first
        )
        assert first.evaluate(
            """node => {
              const range = document.createRange();
              range.selectNodeContents(node);
              const tops = [...range.getClientRects()].filter(rect => rect.width > 0).map(rect => rect.top);
              return Math.max(...tops) - Math.min(...tops) >= 12;
            }"""
        ), "Long original experience text failed to wrap."
        for row in fixture:
            status = row["status"]
            tab = page.locator(f'button[data-status-value="{status}"]')
            list_response(page, tab.click, param=("status", status))
            wait_rows(page, table, [row["id"]])
            check_default_headers(table)
            cell = row_by_id(table, row["id"]).locator('[data-column="issue"]')
            expect(cell).to_have_text(
                (row["issue"] or "").strip() or "—", use_inner_text=True
            )
    finally:
        page.unroute(pattern, substitute)


def check_gender_symbol(candidate, gender):
    cell = candidate.locator('[data-field="gender"]')
    kind = "male" if gender == "男" else "female"
    symbol = cell.locator(f'[data-gender="{kind}"][role="img"]')
    expect(symbol).to_be_visible()
    expect(symbol).to_have_attribute("aria-label", gender)
    color = symbol.evaluate("node => getComputedStyle(node).color")
    neutral = cell.locator("xpath=..").evaluate("node => getComputedStyle(node).color")
    assert color != neutral, "Gender symbol lacks semantic color."
    return color


def check_history_grid(table):
    entries = table.locator(
        '[data-column="work"] .resume-history-summary li:has(> [data-history-field])'
    )
    tracks = entries.evaluate_all(
        """nodes => nodes.map(node => ({
          cellEnd: node.closest('td').getBoundingClientRect().right,
          segments: [...node.querySelectorAll(':scope > [data-history-field]')].map(part => {
            const text = document.createRange();
            text.selectNodeContents(part);
            return {
              column: part.getBoundingClientRect().toJSON(),
              textEnd: text.getBoundingClientRect().right,
              wrap: getComputedStyle(part).whiteSpace,
            };
          }),
        }))"""
    )
    assert len(tracks) >= 2, "Need multiple work rows to verify alignment."
    expect(table.locator('thead [data-column="work"] .subheads:visible')).to_have_count(
        0
    )
    for track in tracks:
        segments = track["segments"]
        assert len(segments) == 2 and all(
            part["column"]["width"] > 0 for part in segments
        )
        date_column, content_column = segments
        assert date_column["column"]["right"] <= content_column["column"]["left"] + 1
        assert date_column["textEnd"] <= content_column["column"]["left"] + 1
        assert content_column["wrap"] != "nowrap"
        assert content_column["textEnd"] <= track["cellEnd"] + 1, (
            "Work preview overlaps the next table cell."
        )
    for index in range(2):
        lefts = [track["segments"][index]["column"]["left"] for track in tracks]
        assert max(lefts) - min(lefts) <= 1.5, (
            f"Work column {index + 1} shifts between records."
        )


def check_horizontal_access(page, table):
    viewport = page.get_by_label("简历记录表格滚动区域", exact=True)
    overflow = viewport.evaluate("node => node.scrollWidth - node.clientWidth")
    if overflow <= 1:
        return
    viewport.press("ArrowRight")
    expect(viewport).to_be_focused()
    page.wait_for_function(
        "document.querySelector('.register-overflow').scrollLeft > 0"
    )
    bounds = viewport.evaluate(
        "node => { node.scrollLeft = node.scrollWidth; return node.getBoundingClientRect().toJSON(); }"
    )
    actions = table.locator('thead [data-column="actions"]').bounding_box()
    assert bounds["left"] <= actions["x"]
    assert actions["x"] + actions["width"] <= bounds["right"] + 1
    viewport.evaluate("node => { node.scrollLeft = 0; node.blur(); }")


def check_list_typography(page):
    def font(locator):
        return locator.first.evaluate(
            "node => parseFloat(getComputedStyle(node).fontSize)"
        )

    assert font(page.get_by_role("heading", name="简历管理", exact=True)) == 16
    assert font(page.locator(".register-table .record-name")) == 14
    assert font(page.locator(".register-table .summary-line")) == 12
    assert font(page.locator(".register-tabs button")) == 14
    assert (
        font(page.locator(".register-table thead th[data-column] .column-heading"))
        == 14
    )
    assert font(page.locator(".register-tabs button > span")) == 10
    heights = page.locator(".register-tabs button[data-status-value]").evaluate_all(
        "nodes => nodes.map(node => node.getBoundingClientRect().height)"
    )
    assert len(heights) == 7 and min(heights) >= 40, (
        "All seven status tabs must be at least 40px tall."
    )
    row_height = page.locator(".register-table tbody tr").first.bounding_box()["height"]
    assert row_height >= 68, "The list still uses the previous compact row height."


def check_default_headers(table):
    assert table_columns(table) == COLUMNS, (
        f"A fresh desktop list must display {len(COLUMNS)} columns in order."
    )
    expect(table.locator('[data-column="education"]')).to_have_count(0)
    captions = table.locator("thead th[data-column] .column-heading > span:last-child")
    expect(captions).to_have_text(list(COLUMN_LABELS))
    for index, label in enumerate(COLUMN_LABELS):
        caption = captions.nth(index)
        expect(caption).to_be_visible()
        assert caption.evaluate(
            "node => node.clientWidth > 0 && node.scrollWidth <= node.clientWidth"
        ), f"Default column heading {label} is truncated."


def check_intake_fields(element, row):
    candidate = element.locator('[data-column="candidate"]')
    expect(candidate.locator('[data-field="location"]')).to_have_count(0)
    work_duration = candidate.locator('[data-field="work-duration"]')
    months = row["workDurationMonths"]
    if months is None:
        expect(work_duration).to_have_text("工作年限 —")
    else:
        years, remainder = divmod(months, 12)
        label = " ".join(
            part
            for part in (
                f"{years} 年" if years or not remainder else "",
                f"{remainder} 个月" if remainder else "",
            )
            if part
        )
        expect(work_duration).to_have_text(label)
    assert work_duration.evaluate(
        "node => node.scrollWidth <= node.clientWidth + 1"
    ), "The work duration is truncated."
    city = re.sub(
        r"\s*[（(]\s*住址距工作地[^()（）]*[）)]\s*$"
        r"|\s+住址距工作地\s*[\d.]+\s*(?:km|公里|米)[）)]?\s*$",
        "",
        row["currentLocation"] or "",
        flags=re.IGNORECASE,
    ).strip()
    expect(element.locator('[data-column="location"]')).to_have_text(
        city or "—", use_inner_text=True
    )
    filename = candidate.locator('.summary-line + [data-field="file-name"]')
    if name := (row.get("fileName") or "").strip():
        expect(filename).to_be_visible()
        expect(filename).to_have_text(name, use_inner_text=True)
    else:
        expect(filename).to_have_count(0)
    issue = (row.get("issue") or "").strip()
    expect(element.locator('[data-column="issue"]')).to_have_text(
        issue or "—", use_inner_text=True
    )
    for column, value in (
        ("createdAt", row["createdAt"]),
        ("completedAt", row["parsedAt"]),
    ):
        cell = element.locator(f'[data-column="{column}"]')
        if value:
            time = cell.locator("time[datetime]")
            expect(time).to_have_attribute("datetime", value)
            local = datetime.fromisoformat(value).astimezone(ZoneInfo("Asia/Shanghai"))
            expect(time).to_have_text(
                local.strftime("%Y/%m/%d %H:%M:%S"), use_inner_text=True
            )
        else:
            expect(cell).to_have_text("—", use_inner_text=True)


def check_rows(table, listing, details):
    by_id = {item["id"]: item for item in details}
    gender_colors = {}
    for row in listing:
        rid = row["id"]
        element = row_by_id(table, rid)
        detail = by_id[rid]
        data = profile(detail)
        basic = data.get("basic") or {}
        assert row["name"] == basic.get("name")
        expect(element.locator(".record-name")).to_have_text(
            row["name"] or "姓名未记录"
        )
        assert element.evaluate(
            """row => Array.from(row.querySelectorAll('td *')).every(node => {
              if (!node.getClientRects().length || !Array.from(node.childNodes).some(
                child => child.nodeType === Node.TEXT_NODE && child.textContent.trim()
              )) return true;
              const bold = node.matches('.record-name:not(.missing-name), .known-degree');
              return getComputedStyle(node).fontWeight === (bold ? '650' : '400');
            })"""
        ), f"Record {rid}: only the recorded name and education level should use bold text."
        candidate = element.locator('[data-column="candidate"]')
        avatar_size = candidate.locator(".record-avatar").evaluate(
            "node => { const rect = node.getBoundingClientRect(); return [node.offsetWidth, node.offsetHeight, rect.width, rect.height]; }"
        )
        assert avatar_size[:2] == [50, 50] and all(
            abs(size - 50) < 0.1 for size in avatar_size[2:]
        ), f"Record {rid}: the list avatar must be 50×50 CSS pixels."
        for field in ("genderCode", "birthYear", "reportedAge", "currentLocation"):
            assert row.get(field) == basic.get(field), (
                f"Record {rid}: list differs from the current profile for {field}."
            )
        lines = candidate.locator(".summary-line")
        age = row["age"] if row["age"] is not None else row.get("reportedAge")
        expect(lines).to_have_count(2)
        expect(lines.nth(0).locator('[data-field="age"]')).to_have_text(
            f"{age}岁" if age is not None else "年龄 —"
        )
        if row["genderCode"] not in {1, 2}:
            expect(lines.nth(0).locator('[data-field="gender"]')).to_have_text(
                GENDERS.get(row["genderCode"], "未知")
            )
        expect(lines.nth(1).locator("[data-field]")).to_have_text(
            [
                EDUCATION_LEVELS.get(row["educationLevel"], "学历 —"),
                row["school"] or "院校 —",
            ]
        )
        if row["genderCode"] in {1, 2}:
            gender_colors[row["genderCode"]] = check_gender_symbol(
                candidate, GENDERS[row["genderCode"]]
            )
        if age is None and row["birthYear"]:
            expect(candidate.locator('[data-field="age"]')).to_have_attribute(
                "title", f"年龄未记录，{row['birthYear']} 年出生"
            )
        source = element.locator('[data-column="source"]')
        channel = source.locator(".record-source").inner_text()
        expect(source).to_have_text(channel, use_inner_text=True)
        if row["channelCode"] == 100:
            assert channel == "本地导入"
        check_work_history(
            element.locator('[data-column="work"]'), row, data.get("work") or []
        )
        check_status_and_actions(element, detail["status"])
        check_intake_fields(element, row)

    if set(gender_colors) == {1, 2}:
        assert len(set(gender_colors.values())) == 2, (
            "Male and female symbols must remain distinguishable."
        )


def check_columns(page, table):
    settings = page.get_by_role("button", name="列设置", exact=True)
    settings.press("Enter")
    expect(settings).to_have_attribute("aria-expanded", "true")
    expect(page.get_by_role("checkbox", name="显示解析时间", exact=True)).to_have_count(
        0
    )
    expect(page.get_by_role("checkbox", name="显示教育经历", exact=True)).to_have_count(
        0
    )
    expect(page.get_by_role("checkbox", name="显示解析耗时", exact=True)).to_have_count(
        0
    )
    expect(page.get_by_role("checkbox", name="显示文件类型", exact=True)).to_have_count(
        0
    )
    completed = page.get_by_role("checkbox", name="显示解析结束时间", exact=True)
    expect(completed).to_be_checked()
    completed.uncheck()
    assert table_columns(table) == tuple(key for key in COLUMNS if key != "completedAt")
    page.reload(wait_until="networkidle")
    assert "completedAt" not in table_columns(table), "Column visibility was lost."
    legacy_order = [key for key in COLUMNS if key not in {"issue", "status"}]
    legacy_order.insert(2, "status")
    page.evaluate(
        """order => localStorage.setItem('recruitment-table-resumes', JSON.stringify({
          order: [...order, 'fileExtension'],
          widths: { source: 120, fileExtension: 88 }, hidden: ['completedAt']
        }))""",
        legacy_order,
    )
    page.reload(wait_until="networkidle")
    legacy_order.insert(3, "issue")
    assert table_columns(table) == tuple(
        key for key in legacy_order if key != "completedAt"
    ), "The new explanation column did not follow the saved status column."
    expect(page.get_by_role("separator", name="调整来源列宽")).to_have_attribute(
        "aria-valuenow", "120"
    )
    settings.press("Enter")
    page.get_by_role("button", name="恢复默认", exact=True).click()
    check_default_headers(table)
    expect(completed).to_be_checked()
    settings.press("Enter")


def check_avatar_preview(page, table):
    avatar = table.locator(".record-avatar").first
    avatar.press("Enter")
    preview = page.locator(".avatar-preview-dialog")
    expect(preview).to_be_visible()
    expect(
        preview.get_by_role("button", name="关闭头像预览", exact=True)
    ).to_be_focused()
    page.keyboard.press("Escape")
    expect(preview).not_to_be_visible()
    expect(avatar).to_be_focused()


def check_detail(page, table, detail):
    rid = detail["id"]
    opener = row_by_id(table, rid).locator(".record-name")
    opener.press("Enter")
    drawer = page.get_by_role("dialog").last
    expect(drawer).to_be_visible()
    name = profile(detail)["basic"]["name"]
    expect(drawer).to_have_accessible_name("简历详情")
    summary = drawer.get_by_role("region", name="档案摘要", exact=True)
    expect(summary.locator(".dossier-name")).to_have_text(name)
    expect(drawer.locator("[data-profile-section]")).to_have_count(7)
    expect(drawer.get_by_role("button", name="人工处理", exact=True)).to_be_visible()
    expect(drawer.get_by_role("button", name="保存处理决定", exact=True)).to_have_count(
        0
    )
    page.keyboard.press("Escape")
    expect(drawer).not_to_be_visible()
    expect(opener).to_be_focused()
    assert "id" not in parse_qs(urlsplit(page.url).query), (
        f"Record {rid}: detail did not close cleanly."
    )


def check_review_link(page, table, rows):
    sample = next((item for item in rows if item["status"] == 5), None)
    if sample is None:
        return
    action = row_by_id(table, sample["id"]).get_by_role(
        "button", name="处理", exact=True
    )
    action.press("Enter")
    drawer = page.get_by_role("dialog").last
    expect(drawer).to_have_accessible_name("人工处理")
    heading = drawer.locator(".drawer-header").get_by_role(
        "heading", name="人工处理", exact=True
    )
    expect(heading).to_be_visible()
    assert heading.evaluate("node => node.offsetWidth > 1 && node.offsetHeight > 1")
    expect(drawer.get_by_role("heading", name="复核决定", exact=True)).to_be_visible()
    expect(
        drawer.get_by_role("button", name="保存处理决定", exact=True)
    ).to_be_visible()
    query = parse_qs(urlsplit(page.url).query)
    assert query.get("id") == [sample["id"]] and query.get("action") == ["review"], (
        "Review opened the wrong record or mode."
    )
    page.keyboard.press("Escape")
    expect(drawer).not_to_be_visible()
    expect(action).to_be_focused()


def check_quick_filter_layout(page):
    main = page.locator(".filter-main")
    query = main.get_by_label("搜索简历", exact=True)
    expect(query).to_be_visible()
    expect(query).to_have_attribute("placeholder", "姓名、手机号、任职公司、任职岗位")
    expect(main.get_by_role("combobox", name="来源", exact=True)).to_be_visible()
    expect(page.get_by_label("求职状态", exact=True)).to_have_count(0)
    metrics = main.evaluate(
        """main => ({
          contentWidth: main.clientWidth,
          centers: [...main.children].filter(node => node.getClientRects().length).map(node => {
            const rect = node.getBoundingClientRect();
            return rect.top + rect.height / 2;
          })
        })"""
    )
    assert max(metrics["centers"]) - min(metrics["centers"]) <= 3, (
        "Quick filters wrap on the desktop first viewport."
    )
    dates = page.get_by_role(
        "group", name="解析结束时间", exact=True, include_hidden=True
    )
    if metrics["contentWidth"] >= 1040:
        expect(dates).to_be_visible()
    else:
        expect(dates).to_be_hidden()
    advanced = page.get_by_role("button", name="高级筛选", exact=True)
    advanced.click()
    expect(page.get_by_label("求职状态", exact=True)).to_have_count(0)
    expect(page.locator(".filter-advanced > .form-field > span")).to_have_text(
        ["当前城市", "学历层次", "最低工作年限", "院校", "任职公司", "任职岗位"]
    )
    expect(dates.get_by_label("解析结束时间（起）", exact=True)).to_be_visible()
    expect(dates.get_by_label("解析结束时间（止）", exact=True)).to_be_visible()
    advanced.click()


def check_filters(page, table, details, initial_ids):
    examples = search_examples(details, initial_ids)
    reset = page.get_by_role("button", name="重置", exact=True)
    opener = page.get_by_role("button", name="高级筛选", exact=True)
    for key, label, term, expected in examples:
        opener.click()
        page.get_by_role("textbox", name=label, exact=True).fill(term)
        response = list_response(
            page,
            lambda: page.get_by_role("button", name="查询", exact=True).click(),
            param=(key, term),
        )
        ids = [item["id"] for item in response["list"]]
        assert expected in ids, (
            f"Filter {key} missed a record pending review outside the first page."
        )
        wait_rows(page, table, ids)
        assert parse_qs(urlsplit(page.url).query).get("id") is None
        list_response(page, reset.click, param=("pageNo", 1))
        wait_rows(page, table, initial_ids)
    target = next(
        (
            (item["id"], name)
            for item in details
            if item["id"] not in initial_ids and item["status"] == 5
            for name in profile_values(item, "basic", "name")
        ),
        None,
    )
    assert target, "Need a named record pending review outside the first page."
    expected, name = target
    query = page.get_by_role("textbox", name="搜索简历", exact=True)
    query.fill(name)
    response = list_response(page, lambda: query.press("Enter"), param=("q", name))
    ids = [item["id"] for item in response["list"]]
    assert expected in ids, "The name search missed a record outside the first page."
    wait_rows(page, table, ids)
    return [key for key, *_ in examples] + ["q"]


def save_screenshot(page, output, file_name, *, full_page=False):
    last_y = (
        page.locator(".register-pagination").evaluate(
            "element => element.getBoundingClientRect().bottom + scrollY"
        )
        if full_page
        else page.viewport_size["height"]
    )
    png = page.screenshot(
        path=output / file_name, animations="disabled", full_page=full_page
    )
    width, height = unpack(">II", png[16:24])
    assert width == 2 * page.viewport_size["width"] and height + 1 >= 2 * last_y, (
        "The screenshot crop omitted the bottom of the view."
    )


def exercise(browser, url, viewport, details, output):
    width, height = viewport
    session = browser.new_context(
        viewport={"width": width, "height": height},
        locale="zh-CN",
        timezone_id="Asia/Shanghai",
        reduced_motion="reduce",
        device_scale_factor=2 if output else 1,
    )
    violations = []

    def guard(route):
        request = route.request
        if (
            request.method == "GET"
            and urlsplit(request.url).netloc == urlsplit(url).netloc
        ):
            route.continue_()
        else:
            if request.method != "GET":
                violations.append(request.method)
            route.abort()

    session.route("**/*", guard)
    page = session.new_page()
    page.set_default_timeout(12000)
    errors = []
    page.on("pageerror", lambda error: errors.append(type(error).__name__))
    try:
        listing = list_response(
            page, lambda: page.goto(url + "/resumes", wait_until="networkidle")
        )
        table = page.get_by_role("table", name="简历记录", exact=True)
        wait_rows(page, table, [row["id"] for row in listing["list"]])
        check_default_headers(table)
        assert page.evaluate(
            "document.documentElement.scrollWidth <= innerWidth + 1"
        ), "The workbench page overflows horizontally."
        check_list_typography(page)
        if output:
            save_screenshot(page, output, "01-简历列表首屏.png")
        check_quick_filter_layout(page)
        size = page.get_by_role("combobox", name="每页条数", exact=True)
        response = (
            list_response(
                page, lambda: size.select_option("20"), param=("pageSize", 20)
            )
            if size.input_value() != "20"
            else listing
        )
        visible = response["list"]
        ids = [row["id"] for row in visible]
        wait_rows(page, table, ids)
        check_rows(table, visible, details)
        check_history_grid(table)
        check_horizontal_access(page, table)
        if output:
            page.evaluate("scrollTo(0, 0)")
            if page.locator(".register-overflow").evaluate(
                "element => element.scrollWidth <= element.clientWidth + 1"
            ):
                save_screenshot(page, output, "01-简历列表完整20份.png", full_page=True)
            else:
                raise AssertionError(
                    "All columns must fit in the acceptance screenshot."
                )
        check_avatar_preview(page, table)
        check_review_link(page, table, visible)
        check_columns(page, table)
        current = read(url, "?pageSize=" + size.input_value())
        current_ids = [row["id"] for row in current["list"]]
        wait_rows(page, table, current_ids)
        pending = next(
            (
                item
                for item in details
                if item["id"] in current_ids
                and item["status"] == 5
                and not item.get("confirmedAt")
                and (profile(item).get("basic") or {}).get("name")
            ),
            None,
        )
        assert pending, (
            "Need a named record pending review on the unfiltered first page."
        )
        check_detail(page, table, pending)
        first = list_response(
            page, lambda: size.select_option("5"), param=("pageSize", 5)
        )
        first_ids = [row["id"] for row in first["list"]]
        wait_rows(page, table, first_ids)
        filters = check_filters(page, table, details, first_ids)
        check_all_status_actions(page, url, visible)
        assert not violations, "The workbench attempted a non-GET request."
        assert not errors, "A page JavaScript error was raised."
        return len(visible), filters
    finally:
        session.close()


def main(args):
    url = args.url.rstrip("/")
    assert urlsplit(url).hostname in {"127.0.0.1", "localhost", "::1"}, (
        "Run this check only against a local workbench."
    )
    snapshot = read(url, "?pageSize=50")
    if args.expected_count is not None:
        assert snapshot["total"] == args.expected_count, (
            "Unexpected total resume count."
        )
    assert len(snapshot["list"]) >= 6, (
        "The workbench needs at least six parsed résumés."
    )
    with ThreadPoolExecutor(max_workers=6) as pool:
        details = list(
            pool.map(lambda row: read(url, "/" + row["id"]), snapshot["list"])
        )
    if args.screenshot_dir:
        args.screenshot_dir.mkdir(parents=True, exist_ok=True, mode=0o700)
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
                    output = (
                        args.screenshot_dir
                        if engine == "chromium" and size == (1440, 900)
                        else None
                    )
                    checked, filters = exercise(browser, url, size, details, output)
                    print(
                        f"{engine} {browser.version} {size[0]}×{size[1]} passed. Rows: {checked}. Filters: {', '.join(filters)}.",
                        flush=True,
                    )
            finally:
                browser.close()
    with ThreadPoolExecutor(max_workers=6) as pool:
        current = pool.map(lambda detail: read(url, "/" + detail["id"]), details)
        for before, after in zip(details, current, strict=True):
            assert profile_state(before) == profile_state(after), (
                f"Record {before['id']}: browsing changed the current profile or review state."
            )


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--url", default="http://127.0.0.1:15185")
    parser.add_argument("--browser", choices=ENGINES, action="append")
    parser.add_argument(
        "--chromium-channel",
        help="Use an installed Chromium channel, for example chrome.",
    )
    parser.add_argument("--expected-count", type=int)
    parser.add_argument("--screenshot-dir", type=Path)
    os.umask(0o077)
    try:
        main(parser.parse_args())
    except (AssertionError, Error, KeyError, OSError, ValueError) as error:
        frames = extract_tb(error.__traceback__)
        script = Path(__file__).resolve()
        for frame in frames:
            if Path(frame.filename).resolve() == script:
                print(f"{frame.name}: {frame.lineno}")
        # Playwright assertion snapshots include real résumé names and values.
        if (
            isinstance(error, AssertionError)
            and Path(frames[-1].filename).resolve() == script
        ):
            print(str(error) or type(error).__name__)
        else:
            print(type(error).__name__)
        raise SystemExit(1) from None
