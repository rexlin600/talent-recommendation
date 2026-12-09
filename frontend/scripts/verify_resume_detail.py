"""Check the résumé reading view against a local workbench without writing records.

Run with uv run --with playwright python frontend/scripts/verify_resume_detail.py.
The candidate and raw values are held in memory and omitted from results.
"""

import argparse
import os
import re
import sys
from copy import deepcopy
from datetime import date
from pathlib import Path
from traceback import extract_tb
from urllib.parse import parse_qs, urlencode, urlsplit

from playwright.sync_api import Error, expect, sync_playwright
from verify_workbench_desktop import DESKTOP_SIZES

CHAPTERS = (
    "基本信息",
    "求职意向",
    "教育经历",
    "工作经历",
    "项目经历",
    "证书与技能",
    "自我评价",
)
DICTIONARY = "字典映射"
EXAMPLE = "合成回归档案"
LINK_TITLE = "合成回归链接"
CREDENTIALS = (
    "合成回归证书",
    "合成回归技能",
    "合成回归工具",
    "合成回归语言",
    "合成回归奖项",
)
CREDENTIAL_GROUPS = (
    ("skills", "专业技能"),
    ("certificates", "证书 / 成果"),
    ("tools", "工具"),
    ("languages", "语言"),
    ("awards", "奖项"),
)
INTENT_FIELDS = (
    ("expectedCity", "期望城市"),
    ("salaryText", "期望薪资"),
    ("noticePeriodDays", "到岗时间"),
    ("expectedIndustry", "期望行业"),
    ("expectedTitle", "期望岗位"),
)
EXPERIENCES = (
    ("education", "教育经历"),
    ("work", "工作经历"),
    ("projects", "项目经历"),
)
SIZES = (*DESKTOP_SIZES, (1024, 576))
CONTACT_TYPES = ((1, "手机"), (3, "微信"), (2, "邮箱"))
MAPPING_REVIEW_LABEL = re.compile(r"^查看词条审核$")
HIDDEN_INTENT_MAPPING = re.compile(r"intents\.(\d+)\.expectedFunction")


def nav_button(directory, title):
    return directory.get_by_role(
        "button", name=re.compile(r"^" + re.escape(title) + r"(?:\s|\d|$)")
    )


def open_chapter(dialog, directory, title):
    button = nav_button(directory, title)
    button.press("Enter")
    expect(button).to_have_attribute("aria-current", "location")
    heading = dialog.get_by_role("heading", name=title, exact=True)
    expect(heading).to_be_in_viewport()
    expect(heading).to_be_focused()
    container = heading.locator("xpath=ancestor::section[1]")
    assert container.count() == 1, f"{title} must be a section."
    return container


def check_directory(dialog):
    directory = dialog.get_by_role("navigation", name=re.compile("档案.*目录"))
    directory.wait_for()
    chapter_group = directory.get_by_role("group", name="档案章节", exact=True)
    expect(chapter_group.get_by_role("button")).to_have_count(len(CHAPTERS))
    buttons = chapter_group.get_by_role("button").all_text_contents()
    titles = tuple(
        title
        for text in buttons
        for title in CHAPTERS
        if text.strip().startswith(title)
    )
    assert titles == CHAPTERS, "The seven chapters must keep the demo's order."
    expect(nav_button(directory, DICTIONARY)).to_have_count(0)
    expect(nav_button(chapter_group, DICTIONARY)).to_have_count(0)
    expect(directory.get_by_role("checkbox", name=re.compile("显示空"))).to_have_count(
        0
    )
    headings = dialog.locator("[data-profile-section] h3").all_text_contents()
    assert tuple(text.strip() for text in headings) == CHAPTERS, (
        "Only seven headings belong to the résumé chapters."
    )
    return directory


def mapped_occurrences(page, url, resume_id):
    query = urlencode(
        {
            "resumeId": resume_id,
            "status": "all",
            "pageSize": 100,
        }
    )
    response = page.request.get(f"{url}/v1/knowledge/mappings/occurrences?{query}")
    assert response.ok, "Expected current mapping occurrences."
    data = response.json()["data"]
    return [item for item in data["list"] if item["original"].strip()]


def verify_mapping_entry(dialog, resume_id, occurrences):
    assert not dialog.locator('[data-reader-section="dictionary"]').count()
    expect(dialog.locator("[data-mapping-status]")).to_have_count(0)
    expect(dialog.get_by_text("未匹配", exact=True)).to_have_count(0)
    if not occurrences:
        return
    summary = dialog.get_by_role("link", name=MAPPING_REVIEW_LABEL)
    expect(summary).to_be_visible()
    query = parse_qs(urlsplit(summary.get_attribute("href")).query)
    assert query["resumeId"] == [resume_id] and query["status"] == ["pending"]
    for item in occurrences:
        if item.get("talentId"):
            continue
        source_field = item["sourceField"]
        value = dialog.locator(f'[data-resume-field="{source_field}"]')
        expect(value).to_have_count(0 if HIDDEN_INTENT_MAPPING.fullmatch(source_field) else 1)
        expect(dialog.locator(f'[data-resume-field="{item["path"]}"]')).to_have_count(0)


def source_occurrence(page, url, resume_id, occurrences):
    for occurrence in occurrences:
        task = occurrence["parseTaskId"]
        if occurrence.get("talentId") or not task or not occurrence["sourceField"]:
            continue
        path = f"/v1/resumes/{resume_id}/parse-tasks/{task}/evidence"
        response = page.request.get(url + path)
        if response.ok and any(
            item["field"] == occurrence["sourceField"]
            for item in response.json()["data"]["evidence"]
        ):
            return occurrence
    return None


def verify_mapping_deep_link(page, url, resume_id, occurrences):
    occurrence = source_occurrence(page, url, resume_id, occurrences)
    if not occurrence:
        return
    task = occurrence["parseTaskId"]
    query = {
        "id": resume_id,
        "mappingField": occurrence["sourceField"],
        "mappingTask": task,
    }
    expect_source(
        page, resume_id, task, lambda: page.goto(f"{url}/resumes?{urlencode(query)}")
    )
    dialog = page.get_by_role("dialog").last
    proof = dialog.locator(
        f'[data-resume-evidence-field="{occurrence["sourceField"]}"]'
    )
    expect(proof.first).to_be_focused()
    assert has_target_fill(proof.first), "The exact evidence target lost its indicator."
    expect(dialog.locator("[data-resume-evidence-field]")).to_have_count(proof.count())

    wrong = "900000000"
    query["mappingTask"] = wrong
    fetched = []

    def evidence_request(request):
        if urlsplit(request.url).path.endswith(("/evidence", "/source")):
            fetched.append(urlsplit(request.url).path)

    page.on("request", evidence_request)
    page.goto(f"{url}/resumes?{urlencode(query)}")
    original = dialog.locator(f'[data-resume-field="{occurrence["sourceField"]}"]')
    intent = HIDDEN_INTENT_MAPPING.fullmatch(occurrence["sourceField"])
    target = (
        dialog.locator(f'[data-intent-index="{int(intent[1]) + 1}"]')
        if intent else original
    )
    expect(target).to_be_focused()
    has_indicator = has_focus_ring if intent else has_target_fill
    assert has_indicator(target), "The target in the archive lost its indicator."
    expect(
        dialog.get_by_role("status").filter(has_text="无法核对指定解析任务")
    ).to_be_visible()
    expect(dialog.get_by_role("table", name="字段原文映射")).to_have_count(0)
    assert not fetched, "A mismatched deep-link task must not read any evidence."
    page.remove_listener("request", evidence_request)


def verify_independent_mapping_entry(page, url, resume_id):
    mapping_pattern = "**/v1/knowledge/mappings/occurrences?*"
    fetch_count = 0
    def unavailable(route):
        nonlocal fetch_count
        fetch_count += 1
        route.fulfill(status=503, json={"status": "error", "errorMsg": "暂不可用"})

    page.route(mapping_pattern, unavailable)
    page.goto(f"{url}/resumes?id={resume_id}", wait_until="networkidle")
    dialog = page.get_by_role("dialog").last
    expect(dialog.get_by_role("group", name="档案章节", exact=True)).to_be_visible()
    expect(dialog.get_by_role("link", name=MAPPING_REVIEW_LABEL)).to_be_visible()
    assert fetch_count == 0, "The archive should not fetch mapping status just to display its fields."
    page.unroute(mapping_pattern)


def fake_profile(envelope):
    payload = deepcopy(envelope)
    detail = payload["data"]
    detail.update(
        name=EXAMPLE, status=5, confirmedAt=None, fileName=None, fileAvailable=False
    )
    detail["dictionaryLabels"] = {
        "regionPath": {"320106": "江苏省/南京市/鼓楼区"},
        "ethnicity": {"HA": "汉族"},
    }
    detail["profile"]["basic"].update(
        name=EXAMPLE,
        birthYear=1990,
        birthMonth=None,
        birthDay=None,
        reportedAge=None,
        ethnicity="汉族",
        ethnicityCode="HA",
        ethnicityRaw="汉",
        nativePlace="广东广州",
        politicalStatus="群众",
        currentLocation="鼓楼区",
        currentLocationRaw="南京-鼓楼区",
        currentCityCode="320106",
    )
    detail["profile"].setdefault("contacts", []).append(
        {"contactType": 1, "value": "13900000000"}
    )
    detail["profile"]["intents"] = [
        {
            "expectedCity": "鼓楼区",
            "expectedCityRaw": "[南京-鼓楼区]",
            "expectedCityCode": "320106",
            "expectedFunction": "合成期望职能",
            "isPrimary": True,
            "salaryText": "15000–20000 元/月",
            "salaryMin": "15000",
            "salaryMax": "20000",
            "salaryCurrency": "CNY",
            "salaryPeriod": 1,
            "salaryMonths": 13,
            "noticePeriodDays": 14,
            "availableOn": "2027-01-15",
            "expectedJobType": 1,
            "expectedIndustry": "合成信息服务",
            "workArrangement": "合成不可显示工作安排",
            "preferenceNote": "合成不可显示偏好",
            "reportedOn": "2039-12-29",
        }
    ]
    detail["profile"]["intents"].extend(
        (
            {"isPrimary": False},
            {
                "expectedTitle": "合成非主要意向",
                "expectedCityRaw": "地区待核对",
                "isPrimary": False,
                "salaryText": "面议",
                "salaryMin": "18000",
                "salaryPeriod": 1,
                "noticePeriodDays": 0,
            },
            {
                "expectedTitle": "合成上限歧义意向",
                "salaryText": "15000元起",
                "salaryMax": "15000",
            },
            {
                "expectedTitle": "合成超长职位" * 12,
                "expectedCity": "合成超长城市" * 12,
                "expectedIndustry": "合成超长期望行业" * 12,
                "salaryText": "合成超长薪资说明" * 12,
            },
        )
    )
    detail["profile"]["education"] = [
        {
            "schoolName": "合成较早院校",
            "educationLevel": 5,
            "startDate": "2010-09-01",
            "startPrecision": 2,
            "endDate": "2014-06-01",
            "endPrecision": 2,
        },
        {
            "startDate": "2017-09-01",
            "startPrecision": 2,
            "endDate": "2020-06-01",
            "endPrecision": 2,
        },
        {
            "schoolName": "合成最近披露院校",
            "majorName": "合成最近专业",
            "startDate": "2022-09-01",
            "startPrecision": 2,
            "endDate": "2025-06-01",
            "endPrecision": 2,
        },
    ]
    detail["profile"]["work"].append(
        {
            "companyName": "合成时间校验公司",
            "startDate": "2019-03-01",
            "startPrecision": 2,
            "isOngoing": True,
            "departmentName": "合成独有部门",
        }
    )
    detail["profile"]["projects"] = [
        {
            "projectName": "合成项目",
            "startDate": "2021-01-01",
            "startPrecision": 2,
            "projectContent": "合成项目的独有正文",
        },
        {"projectName": "合成无日期项目", "projectContent": "另一条独有的项目内容"},
    ]
    detail["profile"]["links"] = [
        {"linkType": 3, "title": LINK_TITLE, "url": "https://example.invalid/qa"}
    ]
    detail["profile"]["certificates"] = [
        {
            "certificateName": CREDENTIALS[0],
            "issuerName": "合成验收颁发机构",
            "issuedOn": "2019-10-01",
            "validUntil": "2030-09-30",
        },
        {"certificateName": "合成第二证书"},
    ]
    detail["profile"]["skills"] = [
        {
            "skillType": 1,
            "skillName": CREDENTIALS[1],
            "proficiencyCode": 3,
            "conceptCode": "QA_MATCHED_SKILL",
        },
        {"skillType": 2, "skillName": CREDENTIALS[2]},
    ]
    detail["profile"]["languages"] = [
        {
            "languageName": CREDENTIALS[3],
            "abilityName": "读写能力",
            "proficiencyCode": 3,
            "proficiencyText": "熟练",
        },
        {
            "languageName": CREDENTIALS[3],
            "abilityName": "听说能力",
            "proficiencyCode": 0,
            "proficiencyText": "良好",
        },
        {"languageName": "日语", "proficiencyText": "JLPT N2"},
        {"languageName": "法语", "abilityName": "口语", "proficiencyText": "口语考试 450"},
    ]
    detail["profile"]["awards"] = [
        {"awardName": CREDENTIALS[4] * 24, "validUntil": "2031-11-01"},
        {"awardName": "合成另一奖项", "awardedOn": "2020-02-02"},
    ]
    return payload


def experience_section(dialog, key):
    return dialog.locator(f'[data-profile-section="{key}"]')


def intent_value(row, field):
    return row.locator(f'[data-field-key="{field}"] .resume-field-value')


def check_intent_presentation(row):
    primary = row.locator(".talent-intent-primary")
    secondary = row.locator(".talent-intent-secondary")
    for group, fields in ((primary, INTENT_FIELDS[:3]), (secondary, INTENT_FIELDS[3:])):
        expect(group.locator("dt")).to_have_text([label for _, label in fields])
        cells = group.locator("[data-field-key]")
        assert cells.evaluate_all(
            "cells => cells.map(cell => cell.dataset.fieldKey)"
        ) == [key for key, _ in fields]
        assert not has_target_fill(group), "Intent groups should have a transparent background."
        assert cells.evaluate_all("""cells => cells.every(cell => {
            const label = cell.querySelector("dt");
            const value = cell.querySelector("dd");
            const labelBox = label.getBoundingClientRect();
            const valueBox = value.getBoundingClientRect();
            return labelBox.right <= valueBox.left + 1
                && labelBox.bottom > valueBox.top && valueBox.bottom > labelBox.top
                && labelBox.width > 0 && valueBox.width > 0
                && parseFloat(getComputedStyle(label).fontSize) < parseFloat(getComputedStyle(value).fontSize);
        })"""), "Every intent field should have a smaller label to the left of its value."
        assert cells.evaluate_all("""cells => {
            const list = cells[0].closest(".talent-intents");
            const width = parseFloat(getComputedStyle(list).inlineSize);
            const columns = width > 540 ? cells.length : width > 350 ? 2 : 1;
            const boxes = cells.map(cell => cell.getBoundingClientRect());
            return boxes.slice(1).every((box, index) => {
                const previous = boxes[index];
                if ((index + 1) % columns === 0) return previous.bottom <= box.top + 1;
                return Math.abs(previous.top - box.top) <= 1 && previous.right <= box.left + 1;
            });
        }"""), "Intent pairs should flow left to right and wrap between pairs on narrow panels."
    primary_box, secondary_box = primary.bounding_box(), secondary.bounding_box()
    assert primary_box and secondary_box
    assert primary_box["y"] + primary_box["height"] <= secondary_box["y"] + 1
    assert not has_target_fill(row), "Intent rows should have a transparent background."


def check_intent_list(section, version):
    excluded = set(version.get("applicationHeaderIntentIndexes") or [])
    records = [
        (index, record)
        for index, record in enumerate(version["profile"].get("intents") or [], start=1)
        if index - 1 not in excluded
    ]
    intents = section.get_by_role("list", name="求职意向列表", exact=True)
    rows = intents.locator("li[data-intent-index]")
    expect(section.get_by_text("查看补充信息", exact=True)).to_have_count(0)
    expect(section.get_by_text("安排与偏好", exact=True)).to_have_count(0)
    if not records:
        expect(intents).to_have_count(0)
        expect(section.get_by_text("当前档案无记录", exact=True)).to_be_visible()
        return rows

    expect(rows).to_have_count(len(records))
    assert intents.evaluate("node => node.scrollWidth <= node.clientWidth + 1")
    for index, (row, (source_index, item)) in enumerate(
        zip(rows.all(), records, strict=True), start=1
    ):
        expect(row).to_have_attribute("data-intent-index", str(source_index))
        expect(row.locator(".talent-intent-number")).to_have_text(str(index))
        check_intent_presentation(row)
        for field, _ in INTENT_FIELDS:
            cell = row.locator(f'[data-field-key="{field}"]')
            value = intent_value(row, field)
            expected = item.get(field)
            if field == "expectedCity":
                region = region_path(version, item.get("expectedCityCode"))
                expected = region or item.get("expectedCityRaw") or expected
            if field == "noticePeriodDays":
                available = item.get("availableOn")
                notice = (
                    None if expected is None else "随时" if expected == 0 else f"{expected} 天"
                )
                combined = " · ".join(filter(None, (notice, available)))
                expect(cell.locator("dd")).to_have_text(combined or "—")
                if available:
                    expect(cell.locator('[data-resume-field$=".availableOn"]')).to_have_text(available)
                continue
            if not value.count():
                assert not expected, f"Intent {index} lost {field}."
                expect(cell.locator("dd")).to_have_text(re.compile(r"^[-—]$"))
                continue
            if expected and field != "salaryText":
                expect(value).to_have_text(expected.strip())
            elif expected:
                expect(value).to_contain_text(expected.strip())
            raw = value.text_content()
            if value.get_attribute("data-resume-unmatched") is not None:
                expect(value).to_have_attribute("title", re.compile("未匹配"))
            elif (original := item.get("expectedCityRaw") if field == "expectedCity" else None) and original != raw:
                expect(value).to_have_attribute(
                    "title", f"简历原词 {original}"
                )
    return rows


def check_experiences(dialog, version):
    for key, title in EXPERIENCES:
        section = experience_section(dialog, key)
        rows = section.locator(".resume-experience-row")
        assert rows.count(), f"{title} lacks its reading layout."
        for row in rows.all():
            date = row.locator(".resume-experience-period")
            body = row.locator(".resume-experience-content")
            expect(date).to_be_visible()
            expect(body).to_be_visible()
            left, right, full = (
                date.bounding_box(),
                body.bounding_box(),
                row.bounding_box(),
            )
            assert left["x"] + left["width"] <= right["x"] + 1
            assert abs(left["y"] - right["y"]) <= 3
            assert full["height"] >= 51.5, f"{title} row is shorter than three lines."
        if not version["profile"].get(key):
            expect(rows).to_have_count(1)
            expect(rows.first.locator(".resume-experience-content")).to_contain_text(
                "当前档案无记录"
            )


def check_credentials(dialog):
    section = dialog.locator('[data-profile-section="credentials"]')
    groups = section.locator("[data-profile-subsection]")
    assert groups.evaluate_all(
        "nodes => nodes.map(node => node.dataset.profileSubsection)"
    ) == [key for key, _ in CREDENTIAL_GROUPS]
    for key, title in CREDENTIAL_GROUPS:
        group = section.locator(f'[data-profile-subsection="{key}"]')
        expect(group.get_by_role("heading", name=title, exact=True)).to_be_visible()
        expect(group.locator(".read-record")).to_have_count(0)
        for empty in group.locator(".subsection-empty").all():
            expect(empty).to_have_class(re.compile(r"\bcredential-empty\b"))
    return section


def has_focus_ring(locator):
    return locator.evaluate(
        "node => { const css = getComputedStyle(node); return css.outlineStyle !== 'none' && parseFloat(css.outlineWidth) > 0; }"
    )


def has_target_fill(locator):
    return locator.evaluate(
        "node => !['transparent', 'rgba(0, 0, 0, 0)'].includes(getComputedStyle(node).backgroundColor)"
    )


def check_focus_modes(page, dialog, directory):
    section = experience_section(dialog, "work")
    plain = section.locator(".resume-experience-content .resume-field-value").first
    if plain.count():
        plain.hover()
        assert not has_focus_ring(plain), "Plain hover displayed a focus ring."
        plain.click()
        assert not has_focus_ring(plain), "Plain mouse click displayed a focus ring."
        assert not plain.evaluate("node => node === document.activeElement"), (
            "Clicking a static field gave it focus."
        )
    nav_button(directory, CHAPTERS[0]).focus()
    browser_name = page.context.browser.browser_type.name
    # WebKit on macOS uses Option+Tab to include buttons in sequential navigation.
    tab_key = (
        "Alt+Tab" if sys.platform == "darwin" and browser_name == "webkit" else "Tab"
    )
    page.keyboard.press(tab_key)
    next_chapter = nav_button(directory, CHAPTERS[1])
    expect(next_chapter).to_be_focused()
    assert has_focus_ring(next_chapter), "Keyboard navigation lost its focus indicator."


def check_left_labels(dialog):
    expect(dialog.get_by_text("查看字段明细", exact=True)).to_have_count(0)
    expect(
        dialog.locator(
            '[data-profile-section] [data-field-key="startPrecision"], [data-profile-section] [data-field-key="endPrecision"]'
        )
    ).to_have_count(0)
    fields = dialog.locator(
        "[data-profile-section] dt:not(.sr-only, .talent-intents dt)"
    ).evaluate_all(
        """labels=>labels.flatMap(label=>{
          const value=label.nextElementSibling;
          if (!value || value.tagName!=='DD' || !label.getClientRects().length) return [];
          const a=label.getBoundingClientRect(), b=value.getBoundingClientRect()
          return [{right:a.right,left:b.left,vertical:Math.abs(a.top-b.top)}]
        })"""
    )
    assert fields and all(
        field["right"] <= field["left"] + 1 and field["vertical"] <= 5
        for field in fields
    ), "Archive field labels must remain to the left of the values."


def check_work_years(summary, value):
    label = summary.locator('[data-summary-row="name"] .dossier-work-years')
    expect(label).to_be_visible()
    expect(label).to_have_text(f"工作年限 {value}")


def region_path(version, code):
    return (version.get("dictionaryLabels") or {}).get("regionPath", {}).get(code)


def check_summary(summary, version):
    pairs = {
        "demographics": ["性别", "年龄", "出生年月"],
        "origin": ["民族", "籍贯", "政治面貌", "所在地"],
        "education": ["学历", "院校"],
        "contacts": ["手机", "微信", "邮箱"],
    }
    rows = summary.locator("[data-summary-row]")
    assert rows.evaluate_all("nodes=>nodes.map(node=>node.dataset.summaryRow)") == [
        "name",
        *pairs,
    ]
    avatar = summary.locator(".dossier-portrait").bounding_box()
    assert avatar and avatar["width"] == avatar["height"] == 100
    for kind, labels in pairs.items():
        row = summary.locator(f'[data-summary-row="{kind}"]')
        expect(row.locator("dt")).to_have_text(labels)
        assert row.locator("dt").evaluate_all(
            """nodes=>nodes.every(label=>label.getBoundingClientRect().right<=
                label.nextElementSibling.getBoundingClientRect().left+1)"""
        ), f"{kind} field labels should be left of their values."
    positions = rows.evaluate_all(
        """rows => Object.fromEntries(rows.map(row => {
            const kind = row.dataset.summaryRow;
            const selector = kind === 'name' ? '.dossier-name, .record-status' : 'dt';
            const fields = Array.from(row.querySelectorAll(selector), field => {
                const { left, top, bottom } = field.getBoundingClientRect();
                return { left, top, bottom };
            });
            return [kind, fields];
        }))"""
    )
    columns = [field["left"] for field in positions["origin"]]
    assert all(left < right for left, right in zip(columns, columns[1:])), (
        "The four origin fields should run from left to right."
    )
    previous_row_bottom = float("-inf")
    for kind, fields in positions.items():
        assert len(fields) == (2 if kind == "name" else len(pairs[kind]))
        top = min(field["top"] for field in fields)
        assert top >= previous_row_bottom - 1, f"{kind} should start on its own row."
        assert all(field["top"] - top <= 5 for field in fields), (
            f"{kind} fields should share one row."
        )
        aligned_fields = fields[:1] if kind == "name" else fields
        assert all(
            abs(field["left"] - columns[index]) <= 1
            for index, field in enumerate(aligned_fields)
        ), f"{kind} fields should align with the shared grid columns."
        previous_row_bottom = max(field["bottom"] for field in fields)
    profile = version["profile"]
    basic = profile.get("basic") or {}
    total = basic.get("totalWorkMonths")
    if total is not None:
        years, months = divmod(total, 12)
        duration = f"{years} 年" if years or not months else ""
        if months:
            duration = f"{duration} {months} 个月".strip()
    else:
        today = date.today()
        current_month = today.year * 12 + today.month
        start_year = basic.get("workStartYear")
        start_month = (
            start_year * 12 + (basic.get("workStartMonth") or 1)
            if start_year is not None and start_year >= 1900
            else None
        )
        if start_month is None or start_month > current_month:
            dates = (
                date.fromisoformat(work["startDate"])
                for work in profile.get("work") or []
                if work.get("startDate")
            )
            start_month = min(
                (start.year * 12 + start.month for start in dates if date(1900, 1, 1) <= start <= today),
                default=None,
            )
        duration = "-" if start_month is None else f"{(current_month - start_month) // 12} 年"
    check_work_years(summary, duration)
    portrait = summary.locator('[data-summary-row="name"]').get_by_role(
        "link", name="查看人才画像", exact=True
    )
    if talent_id := version.get("talentId"):
        expect(portrait).to_be_visible()
        expect(portrait.locator("xpath=preceding-sibling::*[1]")).to_have_text(
            f"工作年限 {duration}"
        )
        expect(summary.locator('a[href^="/talents?"]')).to_have_count(1)
        target = urlsplit(portrait.get_attribute("href"))
        assert target.path == "/talents"
        assert parse_qs(target.query) == {"id": [talent_id]}
    else:
        expect(portrait).to_have_count(0)
    year, month = basic.get("birthYear"), basic.get("birthMonth")
    birth = f"{year}.{month:02}" if year and month else str(year or "-")
    expect(summary.locator('[data-summary-row="demographics"] dd').nth(2)).to_have_text(
        birth
    )
    facts = summary.locator('[data-summary-row="origin"] dd')
    for index, key in enumerate(("ethnicity", "nativePlace", "politicalStatus")):
        value = (basic.get(key) or "").strip()
        if not value and key == "ethnicity":
            value = (basic.get("ethnicityRaw") or "").strip()
        fact = facts.nth(index)
        expect(fact).to_have_text(value or "-")
        if value:
            path = "basic.ethnicity" if key == "ethnicity" else f"basic.0.{key}"
            expect(fact).to_have_attribute("data-resume-field", path)
    location = region_path(version, basic.get("currentCityCode")) or re.sub(
        r"\s*[（(]住址距工作地\s*[\d.]+\s*(?:km|公里|米)[）)]\s*$",
        "",
        basic.get("currentLocationRaw") or basic.get("currentLocation") or "",
        flags=re.IGNORECASE,
    ).strip()
    expect(facts.nth(3)).to_have_text(location or "-")


def check_unmatched_text(field, unmatched):
    expect(field).to_have_count(1)
    selector = "[data-resume-unmatched]"
    highlight = field.and_(field.page.locator(selector)).or_(field.locator(selector))
    expect(highlight).to_have_count(1 if unmatched else 0)
    if unmatched:
        expect(highlight).to_be_visible()
        expect(highlight).to_have_text(field.inner_text())
        expect(highlight).to_have_css("color", "rgb(141, 75, 20)")
        expect(highlight).to_have_attribute("title", re.compile("未匹配"))
        expect(highlight).to_have_attribute("aria-description", "未匹配")
    expect(field.get_by_role("img", name="未匹配", exact=True)).to_have_count(0)


def contact_entry(summary, index):
    return summary.locator(
        f'.contact-entry[data-resume-field="contacts.{index}.value"]'
    )


def check_contact_summary(summary, version, *, exercise=False):
    contacts = version["profile"].get("contacts", [])
    group = summary.get_by_role("group", name="联系方式", exact=True)
    for kind, label in CONTACT_TYPES:
        cell = group.locator(f'[data-contact-type="{kind}"]')
        entries = [
            i for i, contact in enumerate(contacts) if contact["contactType"] == kind
        ]
        if not entries:
            expect(cell.locator("dd")).to_have_text("-")
            expect(cell.get_by_role("button")).to_have_count(0)
        for index in entries:
            entry = contact_entry(summary, index)
            button = entry.get_by_role("button", name=re.compile("^显示" + label))
            expect(button).to_be_visible()
            masked = entry.locator(".contact-value")
            value = contacts[index]["value"]
            expect(masked).not_to_have_text(value)
            assert "*" in masked.text_content(), (
                "Existing contacts should show a masked value."
            )
            if exercise:
                button.press("Enter")
                expect(masked).to_have_text(value)
                for other, contact in enumerate(contacts):
                    if other != index:
                        expect(
                            contact_entry(summary, other).locator(".contact-value")
                        ).not_to_have_text(contact["value"])
                entry.get_by_role("button", name=re.compile("^隐藏" + label)).press(
                    "Enter"
                )
                expect(button).to_be_visible()
                expect(masked).not_to_have_text(value)


def reveal_one_summary_contact(summary):
    buttons = summary.get_by_role("button", name=re.compile("^显示(?:手机|微信|邮箱)"))
    if buttons.count():
        buttons.first.press("Enter")
        expect(
            summary.get_by_role("button", name=re.compile("^隐藏(?:手机|微信|邮箱)"))
        ).to_have_count(1)


def contains_contact(text, contact):
    value = contact["value"]
    if contact["contactType"] == 1:

        def digits_and_other_chars(data):
            return re.sub(r"[\s+()（）-]", "", data)

        return digits_and_other_chars(value) in digits_and_other_chars(text)
    return value in text


def evidence_eye(dialog, *, revealed=False):
    action = "隐藏" if revealed else "显示"
    return dialog.get_by_role("button", name=f"{action}证据中的联系方式", exact=True)


def expect_source(page, resume_id, task_id, action, *, masked=True):
    endpoint = f"/v1/resumes/{resume_id}/parse-tasks/{task_id}/source"

    def matches(response):
        url = urlsplit(response.url)
        query = parse_qs(url.query)
        return (
            url.path == endpoint
            and response.request.method == "GET"
            and (query.get("maskContacts") == ["true"]) == masked
        )

    with page.expect_response(matches) as request:
        action()
    assert request.value.ok, "The requested source response failed."
    return request.value.json()["data"]


def contact_proofs(dialog, source, contacts, *, revealed=False):
    supported = 0
    for index, contact in enumerate(contacts):
        field = f"contacts.{index}.value"
        matching = [
            e
            for e in source["evidence"]
            if e["field"] == field and e["quote"] is not None
        ]
        if not matching:
            continue
        supported += 1
        rows = dialog.locator(f'[data-resume-evidence-field="{field}"]')
        expect(rows.first).to_be_visible()
        snippets = []
        archive = []
        for row in rows.all():
            pieces = row.get_by_role("cell")
            snippets.append(pieces.nth(0).text_content())
            archive.append(pieces.nth(2).text_content())
        assert all(proof["quote"] in snippets for proof in matching), (
            "Displayed evidence differs from the selected source."
        )
        if revealed:
            assert any(contains_contact(snippet, contact) for snippet in snippets)
            assert contact["value"] in archive, "Current archive contact is incomplete."
        else:
            assert all(
                not contains_contact(text, contact) for text in [*snippets, *archive]
            ), "A private contact was revealed in the default evidence view."
    return supported


def check_source_default(dialog, source, version):
    expect(evidence_eye(dialog)).to_be_visible()
    contacts = version["profile"].get("contacts", [])
    assert contact_proofs(dialog, source, contacts) > 0
    check_contact_summary(
        dialog.get_by_role("region", name="档案摘要", exact=True), version
    )


def check_source_view(page, dialog, url, resume_id, version, output=None):
    task = version.get("profileParseTaskId")
    if not task:
        return
    activate = dialog.get_by_role("button", name="字段证据", exact=True)
    unmasked_requests = []

    def record_unmasked_request(request):
        address = urlsplit(request.url)
        if address.path.endswith(f"/parse-tasks/{task}/source") and parse_qs(
            address.query
        ).get("maskContacts") != ["true"]:
            unmasked_requests.append(request)

    page.on("request", record_unmasked_request)
    source = expect_source(page, resume_id, task, activate.click)
    expect(
        dialog.get_by_role("heading", name="字段与原文证据", exact=True)
    ).to_be_visible()
    basic_heading = dialog.get_by_role("heading", name="基本信息", exact=True)
    expect(basic_heading).to_be_visible()
    basic = basic_heading.locator("xpath=ancestor::section[1]")
    summary = basic.get_by_role("region", name="档案摘要", exact=True)
    check_summary(summary, version)
    check_origin(basic, summary, version)
    for title in ("简历原件", "解析任务"):
        expect(dialog.get_by_role("heading", name=title, exact=True)).to_have_count(0)
    expect(dialog.get_by_text("展开原文", exact=True)).to_have_count(0)
    expect(dialog.get_by_role("combobox", name="解析尝试", exact=True)).to_have_count(0)
    if version.get("fileAvailable"):
        dialog.get_by_role("button", name="简历原文", exact=True).click()
        expect(dialog.get_by_role("heading", name="简历原文", exact=True)).to_be_visible()
        with page.expect_download() as original:
            dialog.get_by_role("button", name="下载原件", exact=True).click()
        expected_filename = version.get("fileName") or f"简历-{resume_id}"
        assert original.value.suggested_filename == expected_filename
        assert original.value.path().stat().st_size > 0
        assert page.context.pages == [page], "Downloading the original opened a new tab."
        activate.click()
        expect(dialog.get_by_role("heading", name="字段与原文证据", exact=True)).to_be_visible()
    contacts = version["profile"].get("contacts", [])
    if not contacts:
        page.remove_listener("request", record_unmasked_request)
        return
    assert source["contactsMaskedInEvidence"]
    check_source_default(dialog, source, version)
    if output:
        candidate = dialog.get_by_role("group", name="字段证据分类").get_by_role(
            "button", name="基本信息", exact=True
        )
        if candidate.is_visible():
            candidate.click()
        capture_panel(page, dialog, output / "03-字段证据-默认隐藏.png")
    assert not unmasked_requests, "Source was fetched before the eye was clicked."
    page.remove_listener("request", record_unmasked_request)

    full = expect_source(page, resume_id, task, evidence_eye(dialog).click, masked=False)
    expect(evidence_eye(dialog, revealed=True)).to_be_visible()
    assert contact_proofs(dialog, full, contacts, revealed=True) == len(contacts)
    evidence_eye(dialog, revealed=True).click()
    check_source_default(dialog, source, version)

    evidence_eye(dialog).click()
    expect(evidence_eye(dialog, revealed=True)).to_be_visible()
    dialog.get_by_role("button", name="简历详情", exact=True).click()
    check_contact_summary(
        dialog.get_by_role("region", name="档案摘要", exact=True), version
    )
    activate.click()
    check_source_default(dialog, source, version)

    redacted = page.request.get(
        f"{url}/v1/resumes/{resume_id}/parse-tasks/{task}/evidence"
    )
    assert redacted.ok
    assert all(
        not contains_contact(redacted.json()["data"]["redactedText"] or "", contact)
        for contact in contacts
    ), "Legacy evidence exposed contact values."


def capture_panel(page, dialog, path):
    size = page.viewport_size
    body = dialog.locator(".drawer-body")
    try:
        for _ in range(4):
            excess = body.evaluate("element=>element.scrollHeight-element.clientHeight")
            if excess <= 1:
                break
            height = page.viewport_size["height"] + excess + 24
            assert height < 8150, "The drawer is too tall for a complete 2x capture."
            page.set_viewport_size({"width": size["width"], "height": height})
        assert body.evaluate("element=>element.scrollHeight<=element.clientHeight+1")
        body.evaluate("element=>element.scrollTop=0")
        dialog.screenshot(path=path, animations="disabled")
    finally:
        page.set_viewport_size(size)


def check_reading_toolbar(dialog, record):
    expect(dialog).to_have_accessible_name("简历详情")
    header = dialog.locator(".drawer-header")
    expect(header.get_by_role("heading", name="简历详情", exact=True)).to_be_visible()
    expect(header.locator(".version-indicator, .type-subtitle")).to_have_count(0)
    expect(header.get_by_role("button", name="全屏查看", exact=True)).to_be_visible()
    expect(header.get_by_role("button", name="关闭面板", exact=True)).to_be_visible()
    expect(header.get_by_role("button")).to_have_count(2)
    expect(header.get_by_role("link", name="查看人才画像", exact=True)).to_have_count(0)
    expect(dialog.get_by_role("heading", name="人才归属", exact=True)).to_have_count(0)
    assert header.evaluate(
        """node => {
          const controls = node.querySelector('.drawer-controls');
          const edge = node.getBoundingClientRect().right - parseFloat(getComputedStyle(node).paddingRight);
          return Math.abs(edge - controls.getBoundingClientRect().right) <= 2;
        }"""
    ), "Reading actions should remain aligned to the upper right."
    expect(dialog.locator(".drawer-footer")).to_have_count(0)
    status = record["status"]
    actions = dialog.locator(".drawer-tabs").get_by_role("group", name="档案操作")
    expect(actions).to_have_count(int(status != 6))
    if status != 6:
        active = status in (1, 2)
        confirmed = bool(record.get("confirmedAt"))
        if active:
            primary = "取消解析"
        elif status == 5 and not confirmed:
            primary = "人工处理"
        else:
            primary = "修订档案"
        expect(actions.get_by_role("button", name=primary, exact=True)).to_be_visible()
        expect(actions.get_by_role("button")).to_have_count(2)
        more = actions.get_by_role("button", name="更多操作", exact=True)
        expect(more).to_have_attribute("aria-expanded", "false")
        more.press("Enter")
        expect(more).to_have_attribute("aria-expanded", "true")
        for label, visible in (
            ("重新解析", not active),
            ("更改归属", confirmed and not active),
            ("人工处理", not active),
            ("修订档案", True),
            ("登记身份比对许可", status != 2 and not record.get("identityMatchAllowed")),
            ("撤回身份比对许可", bool(record.get("identityMatchAllowed"))),
        ):
            expect(dialog.get_by_role("button", name=label, exact=True)).to_have_count(
                int(visible)
            )
        more.press("Escape")
        expect(more).to_have_attribute("aria-expanded", "false")
        expect(more).to_be_focused()
        assert actions.evaluate(
            """node => {
              const bar = node.parentElement;
              const edge = bar.getBoundingClientRect().right - parseFloat(getComputedStyle(bar).paddingRight);
              return Math.abs(edge - node.getBoundingClientRect().right) <= 2;
            }"""
        ), "Archive actions should align to the right of the tabs."


def check_origin(dialog, summary, record, *, with_mapping=False, with_download=False):
    origin = dialog.get_by_role("group", name="简历来源", exact=True)
    expect(origin).to_have_count(1)
    expect(origin).to_be_visible()
    expect(origin.locator('[data-origin-field="file"]')).to_contain_text(
        record.get("fileName") or "—"
    )
    available = bool(record.get("fileAvailable"))
    expect(origin.get_by_role("button", name="下载原件", exact=True)).to_have_count(
        int(available and with_download)
    )
    preview = origin.get_by_role("link", name="预览", exact=True).or_(
        origin.get_by_role("button", name="预览", exact=True)
    )
    expect(preview).to_have_count(int(available and not with_download))
    if record.get("channelCode") == 100:
        expect(origin.locator('[data-origin-field="channel"]')).to_contain_text(
            "本地导入"
        )
    summary_box, origin_box = summary.bounding_box(), origin.bounding_box()
    assert -1 <= origin_box["y"] - (summary_box["y"] + summary_box["height"]) <= 32
    assert origin.evaluate(
        """node => {
          const line = node.parentElement;
          const edge = line.getBoundingClientRect().right - parseFloat(getComputedStyle(line).paddingRight);
          return Math.abs(edge - node.getBoundingClientRect().right) <= 2;
        }"""
    ), "Origin should align to the right edge of the summary line."
    if with_mapping:
        link = dialog.get_by_role("link", name=MAPPING_REVIEW_LABEL)
        expect(link).to_be_visible()
        link_box = link.bounding_box()
        assert link_box["x"] + link_box["width"] <= origin_box["x"] + 2
        assert (
            abs(
                (link_box["y"] + link_box["height"] / 2)
                - (origin_box["y"] + origin_box["height"] / 2)
            )
            <= 3
        )


def check_operation_history(dialog, record):
    expect(dialog.get_by_role("button", name="版本记录", exact=True)).to_have_count(0)
    dialog.get_by_role("button", name="处理日志", exact=True).click()
    for action in {entry["action"] for entry in record["history"]}:
        expect(dialog.get_by_text(action, exact=True).first).to_be_visible()


def check_real_profile(page, url, record, output=None):
    resume_id = record["id"]
    with page.expect_response(
        lambda response: (
            urlsplit(response.url).path == "/v1/resumes"
            and response.request.method == "GET"
        )
    ) as listing:
        page.goto(url + "/resumes", wait_until="networkidle")
    assert listing.value.ok, f"Expected the résumé list. HTTP {listing.value.status}."
    visible_ids = {row["id"] for row in listing.value.json()["data"]["list"]}
    row = page.locator(f'tbody tr:has(input[aria-label="选择 {resume_id}"])')
    opener = row.locator(".record-name")
    opened_from_list = resume_id in visible_ids
    if opened_from_list:
        expect(opener).to_be_visible()
        opener.focus()
        opener.press("Enter")
    else:
        page.goto(f"{url}/resumes?id={resume_id}")
    dialog = page.get_by_role("dialog").last
    directory = check_directory(dialog)
    check_reading_toolbar(dialog, record)
    assert page.evaluate("document.documentElement.scrollWidth <= innerWidth + 1")

    basic = open_chapter(dialog, directory, CHAPTERS[0])
    summary = basic.get_by_role("region", name="档案摘要", exact=True)
    expect(summary).to_be_visible()
    if name := (record["profile"].get("basic") or {}).get("name"):
        assert summary.locator(".dossier-name").inner_text() == name, (
            "The summary must use the current profile."
        )
    check_summary(summary, record)
    check_contact_summary(summary, record, exercise=True)
    occurrences = mapped_occurrences(page, url, resume_id)
    check_origin(dialog, summary, record, with_mapping=bool(occurrences))
    if output:
        page.evaluate("document.activeElement?.blur()")
        basic.screenshot(
            path=output / "05-基本信息-简历来源.png", animations="disabled"
        )
    for title in CHAPTERS[1:]:
        section = open_chapter(dialog, directory, title)
        if title == CHAPTERS[1]:
            check_intent_list(section, record)
            if output:
                page.evaluate("document.activeElement?.blur()")
                section.screenshot(
                    path=output / f"04-求职意向-真实简历{resume_id}.png",
                    animations="disabled",
                )
    check_experiences(dialog, record)
    credentials = check_credentials(dialog)
    assert credentials.locator(".resume-credential-pill").count() > 0
    check_focus_modes(page, dialog, directory)
    check_left_labels(dialog)
    assert (
        dialog.locator("[data-profile-section] h3").first.evaluate(
            "node=>parseFloat(getComputedStyle(node).fontSize)"
        )
        == 14
    )
    verify_mapping_entry(dialog, resume_id, occurrences)
    if output:
        page.evaluate("document.activeElement?.blur()")
        dialog.locator(".drawer-body").evaluate("element=>element.scrollTop=0")
        dialog.screenshot(
            path=output / "02-结构化档案-默认隐藏.png", animations="disabled"
        )
        capture_panel(page, dialog, output / "02-结构化档案长图-默认隐藏.png")
    reveal_one_summary_contact(summary)
    check_source_view(page, dialog, url, resume_id, record, output)
    check_operation_history(dialog, record)
    page.keyboard.press("Escape")
    dialog.wait_for(state="hidden")
    if opened_from_list:
        expect(opener).to_be_focused()
    verify_mapping_deep_link(page, url, resume_id, occurrences)


def check_synthetic_profile(page, url, endpoint, envelope):
    data = fake_profile(envelope)
    detail = data["data"]
    current_year = date.today().year
    calculated = current_year - 1990
    reported = calculated - 3
    birthday = {"birthYear": 1990, "birthMonth": 1, "birthDay": 1}
    detail["profile"]["basic"].update(
        **birthday, reportedAge=reported, workStartYear=current_year - 4,
        workStartMonth=5, totalWorkMonths=39,
    )
    detail.update(**birthday, age=calculated, reportedAge=reported)

    def mock_get(route):
        if route.request.method == "GET":
            route.fulfill(json=data)
        else:
            route.fallback()

    page.route(endpoint, mock_get)
    page.goto(f"{url}/resumes?id={data['data']['id']}")
    dialog = page.get_by_role("dialog").last
    directory = check_directory(dialog)
    basic = open_chapter(dialog, directory, CHAPTERS[0])
    summary = basic.get_by_role("region", name="档案摘要", exact=True)
    assert summary.locator(".dossier-name").inner_text() == EXAMPLE, (
        "The summary must use the current fields."
    )
    check_summary(summary, detail)
    expect(summary.locator('[data-summary-row="education"]')).to_have_count(0)
    for path in ("basic.ethnicity", "basic.currentLocation", "basic.0.nativePlace"):
        check_unmatched_text(summary.locator(f'[data-resume-field="{path}"]'), False)
    expect(basic.locator("[data-profile-subsection]")).to_have_count(0)
    expect(basic.get_by_text("出生日期（日）", exact=True)).to_have_count(0)
    check_contact_summary(summary, detail, exercise=True)
    check_origin(dialog, summary, data["data"])
    expect(summary.get_by_text(re.compile(rf"^{calculated}\s*岁$"))).to_be_visible()
    city_section = open_chapter(dialog, directory, CHAPTERS[1])
    intents = check_intent_list(city_section, detail)
    for text in ("合成不可显示工作安排", "合成不可显示偏好", "2039-12-29"):
        expect(city_section).not_to_contain_text(text)
    for index, unmatched in ((0, False), (2, True)):
        check_unmatched_text(intent_value(intents.nth(index), "expectedCity"), unmatched)
    check_unmatched_text(intents.nth(1).locator('[data-field-key="expectedCity"]'), False)
    expect(
        city_section.locator(
            '[data-field-key="salaryMin"],[data-field-key="salaryMax"]'
        )
    ).to_have_count(0)
    expect(city_section.locator('[data-field-key="isPrimary"]')).to_have_count(0)
    same_salary = intent_value(intents.nth(0), "salaryText")
    expect(same_salary).to_contain_text("13")
    rendered_range = same_salary.inner_text()
    for bound in ("15000", "20000"):
        assert len(re.findall(rf"(?<!\d){bound}(?!\d)", rendered_range)) == 1, (
            "Equivalent disclosed and structured salary ranges must appear once."
        )
    negotiated_salary = intent_value(intents.nth(2), "salaryText")
    expect(negotiated_salary).to_have_count(1)
    expect(negotiated_salary).to_contain_text("面议")
    expect(negotiated_salary).to_contain_text(re.compile(r"≥\s*18,?000"))
    expect(negotiated_salary).to_contain_text(re.compile(r"按月|[/／]\s*月"))
    ambiguous_salary = intent_value(intents.nth(3), "salaryText")
    expect(ambiguous_salary).to_have_count(1)
    expect(ambiguous_salary).to_contain_text("15000元起")
    expect(ambiguous_salary).to_contain_text(re.compile(r"≤\s*15,?000"))
    for field in ("expectedTitle", "expectedCity", "salaryText", "expectedIndustry"):
        long_value = intent_value(intents.nth(4), field)
        assert long_value.evaluate("""element => {
            const range = document.createRange();
            range.selectNodeContents(element);
            return new Set([...range.getClientRects()].map(rect => Math.round(rect.top))).size > 1;
        }"""), f"Long {field} should wrap onto multiple visible lines."
    check_experiences(dialog, detail)
    education = open_chapter(dialog, directory, CHAPTERS[2])
    time_only = education.locator(".resume-experience-row").filter(
        has_text=re.compile(r"2017[.-]09")
    )
    expect(time_only.locator(".resume-experience-content")).to_contain_text(
        "暂无已提取内容"
    )
    work = open_chapter(dialog, directory, CHAPTERS[3])
    synthetic = work.locator(".resume-experience-row").filter(
        has_text="合成时间校验公司"
    )
    period = synthetic.locator(".resume-experience-period")
    expect(period).to_have_count(1)
    expect(period).to_contain_text("2019-03")
    expect(period).to_contain_text("至今")
    expect(synthetic.get_by_text("合成独有部门", exact=True)).to_be_visible()
    check_unmatched_text(synthetic.locator('[data-resume-field$=".companyName"]'), True)
    check_unmatched_text(synthetic.locator('[data-resume-field$=".departmentName"]'), False)
    projects = open_chapter(dialog, directory, CHAPTERS[4])
    expect(projects.locator(".resume-experience-content").first).to_contain_text(
        "合成项目的独有正文"
    )
    project = projects.locator(".resume-experience-row").filter(
        has_text="合成无日期项目"
    )
    expect(project.locator(".resume-experience-period")).to_contain_text("时间未提取")
    open_chapter(dialog, directory, CHAPTERS[5])
    credentials = check_credentials(dialog)
    for key, marker in zip(
        ("certificates", "skills", "tools", "languages", "awards"),
        CREDENTIALS,
        strict=True,
    ):
        part = credentials.locator(f'[data-profile-subsection="{key}"]')
        pill = part.locator(".resume-credential-pill").filter(has_text=marker)
        expect(pill).to_have_count(2 if key == "languages" else 1)
        assert (
            pill.first.evaluate("node => parseFloat(getComputedStyle(node).borderRadius)")
            >= 8
        )
    certificates = credentials.locator('[data-profile-subsection="certificates"]')
    expect(certificates.locator(".resume-credential-pill")).to_have_count(2)
    expect(certificates.get_by_text("2030-09-30", exact=True)).to_be_visible()
    expect(certificates.get_by_text("合成验收颁发机构", exact=True)).to_have_count(0)
    skills = credentials.locator('[data-profile-subsection="skills"]')
    expect(skills.get_by_text("熟练", exact=True)).to_be_visible()
    check_unmatched_text(skills.locator('[data-resume-field="skills.0.skillName"]'), False)
    tools = credentials.locator('[data-profile-subsection="tools"]')
    expect(tools.get_by_text("未知", exact=True)).to_be_visible()
    check_unmatched_text(tools.locator('[data-resume-field="skills.1.skillName"]'), True)
    languages = credentials.locator('[data-profile-subsection="languages"]').get_by_role("listitem")
    expect(languages.nth(0).locator(".credential-title")).to_have_text(CREDENTIALS[3] + "·读写能力")
    expect(languages.nth(0).get_by_text("熟练", exact=True)).to_be_visible()
    expect(languages.nth(1).get_by_text("良好", exact=True)).to_be_visible()
    expect(languages.nth(2).get_by_text("未知", exact=True)).to_be_visible()
    expect(languages.nth(3).get_by_text("未知", exact=True)).to_be_visible()
    awards = credentials.locator('[data-profile-subsection="awards"]').get_by_role("listitem")
    expect(awards).to_have_count(2)
    expect(awards.first.get_by_text("2031-11-01", exact=True)).to_be_visible()
    assert awards.first.evaluate("node => node.scrollWidth <= node.clientWidth + 1")
    expect(awards.last.get_by_text("未知", exact=True)).to_be_visible()

    query = urlencode({"id": detail["id"], "mappingField": "intents.0.expectedFunction"})
    page.goto(f"{url}/resumes?{query}")
    intent = dialog.locator('[data-intent-index="1"]')
    expect(intent).to_be_focused()
    assert has_focus_ring(intent), "The intent row lost its mapping indicator."
    expect(dialog.get_by_text("合成期望职能", exact=True)).to_have_count(0)

    detail["profile"].update(intents=[], evaluation={"summary": " \n "})
    detail["profile"]["basic"].update(
        totalWorkMonths=0,
        ethnicity=None,
        ethnicityCode=None,
        ethnicityRaw="民族原词待核对",
        currentLocation=None,
        currentLocationRaw="广州市番禺大石",
        currentCityCode=None,
    )
    page.goto(f"{url}/resumes?id={detail['id']}", wait_until="networkidle")
    check_work_years(summary, "0 年")
    for key, value in (("ethnicity", "民族原词待核对"), ("currentLocation", "广州市番禺大石")):
        field = summary.locator(f'[data-resume-field="basic.{key}"]')
        expect(field).to_have_text(value)
        check_unmatched_text(field, True)
    check_intent_list(dialog.locator('[data-profile-section="intents"]'), detail)
    for key in ("intents", "evaluation"):
        body = dialog.locator(f'[data-profile-section="{key}"] > p')
        expect(body).to_have_text("当前档案无记录")
        expect(body).to_be_visible()
        assert body.evaluate(
            "node => node.getBoundingClientRect().height + 0.1 >= 3 * parseFloat(getComputedStyle(node).lineHeight)"
        ), f"Empty {key} body is shorter than three lines."

    detail.update(
        name=None, profile=None, profileParseTaskId=None, confirmedAt=None, talentId=None
    )
    page.goto(f"{url}/resumes?id={data['data']['id']}")
    check_work_years(summary, "-")
    check_origin(dialog, summary, data["data"])
    expect(summary.locator("[data-resume-unmatched]")).to_have_count(0)
    expect(summary.get_by_role("link", name="查看人才画像", exact=True)).to_have_count(0)
    check_reading_toolbar(dialog, data["data"])
    page.unroute(endpoint)


def exercise(browser, url, resume_id, size, output=None):
    width, height = size
    context = browser.new_context(
        locale="zh-CN",
        reduced_motion="reduce",
        viewport={"width": width, "height": height},
        device_scale_factor=2 if output else 1,
    )
    blocked = []
    errors = []

    def only_read(route):
        if route.request.method != "GET":
            blocked.append(route.request.method)
            route.abort()
        else:
            route.continue_()

    context.route(
        re.compile(r"/v1/(?:resumes|knowledge/mappings)(?:[/?]|$)"), only_read
    )
    page = context.new_page()
    page.on("pageerror", lambda error: errors.append(type(error).__name__))
    endpoint = f"{url}/v1/resumes/{resume_id}"
    try:
        response = context.request.get(endpoint)
        assert response.ok, f"Expected a local résumé. HTTP {response.status}."
        envelope = response.json()
        record = envelope["data"]
        assert record["profile"], "Expected a current résumé profile."
        check_real_profile(page, url, record, output)
        if size == (1440, 900):
            verify_independent_mapping_entry(page, url, resume_id)
        check_synthetic_profile(page, url, endpoint, envelope)
        assert not errors and not blocked, (
            "Unexpected browser exceptions or write requests."
        )
    finally:
        context.close()


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--url", default="http://127.0.0.1:15185")
    parser.add_argument("--resume-id", default="13")
    parser.add_argument(
        "--browser", choices=("chromium", "firefox", "webkit"), action="append"
    )
    parser.add_argument("--chromium-channel")
    parser.add_argument("--screenshot-dir", type=Path)
    args = parser.parse_args()
    if urlsplit(args.url).hostname not in {"localhost", "127.0.0.1", "::1"}:
        parser.error("This verification uses a local preview only.")
    if not re.fullmatch(r"[1-9][0-9]{0,18}", args.resume_id):
        parser.error("Specify the numeric ID of a résumé with an archive.")
    if args.screenshot_dir:
        os.umask(0o077)
        args.screenshot_dir.mkdir(parents=True, exist_ok=True, mode=0o700)
    with sync_playwright() as playwright:
        for name in args.browser or ("chromium", "firefox", "webkit"):
            options = (
                {"channel": args.chromium_channel}
                if name == "chromium" and args.chromium_channel
                else {}
            )
            browser = getattr(playwright, name).launch(**options)
            try:
                for size in SIZES:
                    try:
                        output = (
                            args.screenshot_dir
                            if name == "chromium" and size == (1440, 900)
                            else None
                        )
                        exercise(
                            browser, args.url.rstrip("/"), args.resume_id, size, output
                        )
                    except (AssertionError, Error) as failure:
                        frame = next(
                            frame
                            for frame in reversed(extract_tb(failure.__traceback__))
                            if Path(frame.filename).resolve()
                            == Path(__file__).resolve()
                        )
                        raise SystemExit(
                            f"{name} {size[0]}×{size[1]} failed in {frame.name} at line {frame.lineno}."
                        ) from None
                    print(f"{name} {size[0]}×{size[1]} passed", flush=True)
            finally:
                browser.close()
