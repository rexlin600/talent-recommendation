"""Read-only Chrome smoke for the shared job portrait using a local job fixture."""

import argparse
import re
from urllib.parse import parse_qs, urlsplit

from playwright.sync_api import Locator, Page, Route, expect, sync_playwright

STAGES = ["硬性条件", "优先条件", "加分项"]


def open_portrait(page: Page, base: str, args: argparse.Namespace) -> Locator:
    page.goto(f"{base}/jobs?id={args.job_id}")
    drawer = page.get_by_role("dialog")
    expect(drawer.get_by_role("heading", name=args.title, exact=True)).to_be_visible()
    expect(drawer.get_by_role("button", name="岗位详情", exact=True)).to_have_attribute(
        "aria-pressed", "true"
    )
    expect(drawer.get_by_role("heading", name="岗位与职能", exact=True)).to_be_visible()
    expect(drawer.locator(".job-portrait, q, blockquote")).to_have_count(0)
    drawer.get_by_role("button", name="岗位画像", exact=True).click()
    return drawer.locator(".job-portrait")


def check_conditions(
    page: Page, portrait: Locator, args: argparse.Namespace, width: int
) -> Locator:
    expect(portrait.get_by_role("heading", name="岗位画像", exact=True)).to_be_visible()
    expect(portrait.locator(".portrait-stage h4")).to_have_text(STAGES)
    expect(portrait.locator(".portrait-policy-summary li")).to_have_text(
        [re.compile(rf"^{label} \d+$") for label in STAGES]
    )
    expect(portrait.get_by_text("岗位供给", exact=True)).to_have_count(0)
    expect(portrait.get_by_text(re.compile("不计分|仅备注|不参与匹配"))).to_have_count(
        0
    )
    expect(
        portrait.locator(
            '[data-kind="work_mode"],[data-kind="work_city"],[data-kind="salary"]'
        )
    ).to_have_count(0)
    expect(
        portrait.get_by_role("button", name=re.compile(r"转为条件|确认转入"))
    ).to_have_count(0)
    hard = portrait.locator('[data-stage="hard"]')
    expect(hard.get_by_text("无法自动确认时不推荐").first).to_be_visible()
    education = hard.locator('[data-kind="education"]').first
    expect(education.locator(".condition-kind")).to_have_text("学历")
    expect(education).to_contain_text(args.education)
    major = hard.locator('[data-kind="major"]').first
    expect(major.locator(".condition-kind")).to_have_text("专业")
    expect(major).to_contain_text(args.major)
    preferred_majors = portrait.locator('[data-stage="preferred"] [data-kind="major"]')
    expect(preferred_majors).to_have_count(1)
    assert preferred_majors.locator(".condition-entry").count() > 1
    if width >= 1000:
        chips = preferred_majors.locator(".condition-entry")
        tops = [chip.bounding_box()["y"] for chip in chips.all()]
        assert max(tops) - min(tops) < 2, tops
    expect(
        portrait.get_by_text(re.compile("查看条件证据|核实说明与证据"))
    ).to_have_count(0)
    expect(portrait.locator("q,blockquote,.condition-evidence")).to_have_count(0)
    assert page.evaluate("document.documentElement.scrollWidth <= innerWidth")
    expect(portrait.get_by_role("button", name="校准", exact=True)).to_have_count(0)
    expect(
        portrait.get_by_role(
            "button", name=re.compile(r"配置行业条件|配置岗位／职能条件")
        )
    ).to_have_count(0)
    expect(
        portrait.get_by_role("link", name="查看本岗位待审词条", exact=True)
    ).to_have_count(0)
    return education


def check_editor_controls(
    page: Page,
    portrait: Locator,
    education: Locator,
    expected_education: str,
    width: int,
) -> None:
    hard = portrait.locator('[data-stage="hard"]')
    edit_education = education.get_by_role("button", name=re.compile(r"^编辑 学历"))
    edit_education.click()
    editor = education.locator("form.portrait-editor")
    expect(editor.get_by_label("最低学历")).to_be_focused()
    expect(editor.get_by_label("条件层级")).to_have_value("hard")
    expect(editor.get_by_label("优先级")).to_be_visible()
    expect(editor.get_by_label("启用此条件")).to_have_count(0)
    if width >= 1000:
        controls = [
            editor.get_by_label("最低学历"),
            editor.get_by_label("条件层级"),
            editor.get_by_label("优先级"),
            editor.get_by_role("button", name="保存", exact=True),
        ]
        boxes = [control.bounding_box() for control in controls]
        bottoms = [box["y"] + box["height"] for box in boxes]
        assert max(bottoms) - min(bottoms) < 4, bottoms
        assert controls[0].bounding_box()["width"] < 256
        assert editor.bounding_box()["width"] <= 512
    expect(education.locator(".condition-main")).to_have_count(0)
    assert page.evaluate("document.documentElement.scrollWidth <= innerWidth")
    editor.get_by_role("button", name="取消", exact=True).click()
    expect(edit_education).to_be_focused()
    expect(education).to_contain_text(expected_education)
    # Test validation without forwarding any write.
    work_years = hard.locator('[data-kind="work_years"]').first
    work_years.get_by_role("button", name=re.compile(r"^编辑")).click()
    editor = work_years.locator("form.portrait-editor")
    editor.get_by_label("下限", exact=True).fill("5")
    editor.get_by_label("上限", exact=True).fill("3")
    editor.get_by_role("button", name="保存", exact=True).click()
    expect(editor.get_by_role("alert")).to_have_text("下限不能高于上限。")
    editor.get_by_label("下限", exact=True).press("Escape")
    expect(editor).to_have_count(0)
    add = portrait.get_by_role("button", name="新增条件", exact=True)
    add.click()
    editor = portrait.locator("form.portrait-editor")
    expect(editor).to_be_visible()
    editor.get_by_text("更多设置", exact=True).click()
    editor.get_by_role("button", name="改为条件组", exact=True).click()
    expect(editor.get_by_label("组合方式")).to_have_value("all")
    expect(editor.get_by_text("子条件", exact=False).first).to_be_visible()
    editor.get_by_role("button", name="取消", exact=True).click()
    expect(add).to_be_focused()
    delete_education = education.get_by_role(
        "button", name=re.compile(r"^删除 学历 (?!接受自考学历)")
    )
    delete_education.click()
    confirm = education.get_by_role("group", name=re.compile(r"^确认删除"))
    expect(confirm.get_by_role("button", name="取消", exact=True)).to_be_focused()
    expect(confirm).to_contain_text("此项不再是推荐门槛")
    confirm.get_by_role("button", name="取消", exact=True).click()
    expect(delete_education).to_be_focused()
    expect(education).to_contain_text(expected_education)
    locked_stage = hard.locator('[data-kind="candidate_stage"]').first
    expect(
        locked_stage.get_by_role("button", name=re.compile(r"^(编辑|转为条件)"))
    ).to_have_count(0)


def check_evidence_link(page: Page, base: str, args: argparse.Namespace) -> None:
    drawer = page.get_by_role("dialog")
    drawer.get_by_role("button", name="字段证据", exact=True).click()
    expect(drawer.get_by_role("heading", name="字段与原文证据")).to_be_visible()
    expect(drawer.get_by_role("heading", name="岗位画像依据")).to_be_visible()
    expect(drawer.locator(".job-proof-list q").first).to_be_attached()
    drawer.get_by_role("button", name="岗位原文", exact=True).click()
    expect(drawer.get_by_role("region", name="岗位原文")).to_be_visible()
    page.goto(f"{base}/jobs?id={args.job_id}&requirement={args.requirement_id}")
    expect(drawer.get_by_role("button", name="岗位画像", exact=True)).to_have_attribute(
        "aria-pressed", "true"
    )
    expect(
        drawer.locator(f'[data-requirement-id="{args.requirement_id}"]')
    ).to_be_focused()


def add_display_fixtures(
    conditions: list[dict], education_row: dict
) -> tuple[str, str]:
    """Add UI-only cases and return the two labels that should stay hidden."""
    # Show an enabled source allowance in the UI fixture; do not restore a
    # disabled legacy row or change the real database.
    note = {
        **education_row,
        "id": "999999",
        "kind": "education_mode",
        "label": "接受自考学历",
        "tier": "tag",
        "educationAllowance": True,
        "use": "review",
        "useGate": False,
        "useRank": False,
        "useRecall": False,
        "canConvert": False,
    }
    conditions.append(note)
    inactive_project = next(
        row
        for row in conditions
        if row["kind"] == "project"
        and row["tier"] == "preferred"
        and row["use"] == "review"
    )
    recall_only = {
        **inactive_project,
        "id": "999998",
        "kind": "skill",
        "label": "仅召回示例工具",
        "tier": "tag",
        "use": "recall",
        "useGate": False,
        "useRank": False,
        "useRecall": True,
    }
    conditions.append(recall_only)
    return inactive_project["label"], recall_only["label"]


def check_conflict_retry(education: Locator, changed_priority: int) -> None:
    education.get_by_role("button", name=re.compile(r"^编辑 学历")).click()
    editor = education.locator("form.portrait-editor")
    editor.get_by_label("优先级").select_option(str(changed_priority))
    editor.get_by_role("button", name="保存", exact=True).click()
    expect(editor.get_by_role("alert")).to_have_text(
        "岗位画像已更新，请重新读取后再保存。"
    )
    expect(editor.get_by_label("优先级")).to_have_value(str(changed_priority))
    editor.get_by_role("button", name="取消", exact=True).click()
    education.get_by_role("button", name=re.compile(r"^编辑 学历")).click()
    editor.get_by_label("优先级").select_option(str(changed_priority))
    editor.get_by_role("button", name="保存", exact=True).click()
    expect(editor).to_have_count(0)


def check_simulated_edits(
    page: Page,
    base: str,
    job_id: str,
    portrait: Locator,
    education: Locator,
    requests: list[tuple[str, str]],
) -> None:
    # Exercise one rejected save and one successful save at the browser boundary.
    # Neither PUT is forwarded to the actual service.
    portrait_path = f"/v1/jobs/{job_id}/portrait"
    sample = page.request.get(base + portrait_path).json()
    token = sample["data"]["changeToken"]
    education_row = next(
        row for row in sample["data"]["conditions"] if row["kind"] == "education"
    )
    baseline_hard_count = portrait.locator(
        ".portrait-policy-summary [data-policy=hard] strong"
    ).inner_text()
    hidden_labels = add_display_fixtures(sample["data"]["conditions"], education_row)
    changed_priority = 3 if education_row["priority"] != 3 else 1
    puts = []
    deletes = []
    delete_path = portrait_path + "/conditions/" + education_row["id"]

    def simulated_update(route: Route) -> None:
        method = route.request.method
        if method == "GET":
            route.fulfill(json=sample)
            return
        assert method == "PUT", method
        puts.append(route.request.post_data_json)
        if len(puts) == 1:
            route.fulfill(
                status=409,
                json={"status": "error", "msg": "岗位画像已更新，请重新读取后再保存。"},
            )
        elif len(puts) == 2:
            education_row["priority"] = changed_priority
            sample["data"]["changeToken"] = "1" * 32
            route.fulfill(json=sample)
        else:
            raise AssertionError(f"Unexpected portrait write: {len(puts)}")

    def simulated_delete(route: Route) -> None:
        assert route.request.method == "DELETE"
        deletes.append(parse_qs(urlsplit(route.request.url).query))
        education_row["enabled"] = False
        sample["data"]["changeToken"] = "3" * 32
        route.fulfill(json=sample)

    page.route(base + portrait_path, simulated_update)
    page.route(re.compile(re.escape(base + delete_path) + r"\?"), simulated_delete)
    check_conflict_retry(education, changed_priority)
    expect(portrait.get_by_text("岗位画像已生效。", exact=True)).to_be_visible()
    assert len(puts) == 2
    for body in puts:
        assert body["expectedChangeToken"] == token
        assert body["condition"]["conditionId"] == education_row["id"]
        assert body["condition"]["priority"] == changed_priority
        assert body["condition"]["label"] == education_row["label"]
        assert body["condition"]["minValue"] == education_row["minValue"]
    expect(education).to_contain_text("（接受自考学历）")
    expect(
        portrait.locator(".portrait-policy-summary [data-policy=hard] strong")
    ).to_have_text(baseline_hard_count)
    for label in hidden_labels:
        expect(portrait.get_by_text(label, exact=True)).to_have_count(0)
    education.get_by_role(
        "button", name=re.compile(r"^删除 学历 (?!接受自考学历)")
    ).click()
    confirm = education.get_by_role("group", name=re.compile(r"^确认删除"))
    confirm.get_by_role("button", name="确认删除", exact=True).click()
    expect(education).to_have_count(0)
    expect(portrait.get_by_text("（接受自考学历）", exact=True)).to_have_count(0)
    expect(
        portrait.get_by_text("条件已删除，历史记录已保留。", exact=True)
    ).to_be_visible()
    assert deletes == [{"expectedChangeToken": ["1" * 32]}]
    live = page.request.get(base + portrait_path).json()["data"]
    assert live["changeToken"] == token
    assert any(
        row["id"] == education_row["id"] and row["enabled"]
        for row in live["conditions"]
    )
    assert all(
        method == "GET"
        or (method, path) in {("PUT", portrait_path), ("DELETE", delete_path)}
        for method, path in requests
    ), requests


def exercise(page: Page, base: str, args: argparse.Namespace, width: int) -> None:
    errors: list[str] = []
    requests: list[tuple[str, str]] = []
    server = urlsplit(base).netloc

    def allow_local_reads(route: Route) -> None:
        if (
            urlsplit(route.request.url).netloc == server
            and route.request.method == "GET"
        ):
            route.continue_()
        else:
            route.abort()

    # Register the fallback first. The simulated edit routes take precedence and
    # fulfill their own responses, so a save can never reach the real service.
    page.route("**/*", allow_local_reads)
    page.on("pageerror", lambda error: errors.append(str(error)))
    page.on(
        "request", lambda req: requests.append((req.method, urlsplit(req.url).path))
    )
    portrait = open_portrait(page, base, args)
    education = check_conditions(page, portrait, args, width)
    check_editor_controls(page, portrait, education, args.education, width)
    check_evidence_link(page, base, args)
    assert all(method == "GET" for method, _ in requests), requests
    check_simulated_edits(page, base, args.job_id, portrait, education, requests)
    assert not errors, errors


def main() -> None:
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

    with sync_playwright() as playwright:
        browser = playwright.chromium.launch(channel="chrome")
        try:
            for width in (1440, 390):
                page = browser.new_page(
                    locale="zh-CN",
                    viewport={"width": width, "height": 1050},
                    reduced_motion="reduce",
                )
                try:
                    exercise(page, base, args, width)
                    print(
                        f"Chrome {width}px: compact rows, validation, conflict, only applied conditions, "
                        "inline education allowance, edit and delete; no real mutations"
                    )
                finally:
                    page.close()
        finally:
            browser.close()


if __name__ == "__main__":
    main()
