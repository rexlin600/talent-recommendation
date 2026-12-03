"""Exercise the resume workbench against an isolated running Web and XXL-JOB stack.

Run from the repository root with:
    uv run --with playwright python frontend/scripts/verify_resume_workspace.py

The workflow creates only synthetic records. Screenshots and downloads are stored
in a temporary directory by default.
"""

import argparse
import re
from html import unescape
from pathlib import Path
from tempfile import mkdtemp
from urllib.parse import parse_qs, urlsplit
from uuid import uuid4
from zipfile import ZipFile

from playwright.sync_api import expect, sync_playwright

VIEWPORTS = ((1440, 900), (1024, 768), (390, 844))
API = "/v1/resumes"


def is_api(path, method, response):
    return (
        urlsplit(response.url).path == API + path and response.request.method == method
    )


def capture(page, output, name):
    page.screenshot(path=output / f"{name}.png", animations="disabled")


def dialog(page):
    return page.get_by_role("dialog").last


def no_page_overflow(page):
    dimensions = page.evaluate(
        "() => ({ viewport: window.innerWidth, content: document.documentElement.scrollWidth })"
    )
    assert dimensions["content"] <= dimensions["viewport"] + 1, dimensions


def evidence_fixture(marker):
    person = f"自动化测试候选人{marker}"
    name = f"resume-browser-{marker}.txt"
    phone = f"139{int(marker, 16):08}"
    body = (
        f"姓名：{person}\n手机号：{phone}\n所在公司：合成技术公司\n职位：测试工程师\n"
    )
    return person, name, body.encode(), phone


def search_for(page, query):
    search = page.get_by_role("textbox", name="搜索简历", exact=True)
    search.fill(query)
    search.press("Enter")
    return search


def request_data(context, base_url, path):
    response = context.request.get(base_url + API + path)
    assert response.ok, response.status
    return response.json()["data"]


def choose_button(scope, name):
    return scope.get_by_role("button", name=re.compile(name)).first


def edit_name(page, new_name, reason):
    drawer = dialog(page)
    revise = drawer.get_by_role("button", name="修订档案", exact=True)
    if not revise.is_visible():
        drawer.get_by_role("button", name="更多操作", exact=True).click()
    revise.click()
    name = drawer.get_by_label("姓名", exact=True)
    name.fill(new_name)
    drawer.get_by_role("textbox", name="处理说明", exact=True).fill(reason)
    return name


def save_profile(page, resume_id, expected_status):
    with page.expect_response(
        lambda response: is_api(f"/{resume_id}/profile", "PUT", response)
    ) as saved:
        dialog(page).get_by_role("button", name="保存修订", exact=True).click()
    assert saved.value.status == expected_status, saved.value.status
    return saved.value.json()["data"]


def export_and_verify(page, output, kind, resume_id, candidate, original):
    dialog(page).get_by_role(
        "radio", name=re.compile(r"Excel|XLSX" if kind == "xlsx" else r"原件压缩包|ZIP")
    ).check()
    with page.expect_response(
        lambda response: is_api("/exports", "POST", response)
    ) as submitted:
        choose_button(dialog(page), r"^(?:提交导出|确认导出|开始导出)$").click()
    assert submitted.value.status == 202, submitted.value.status
    assert submitted.value.request.post_data_json == {
        "kind": kind,
        "resumeIds": [resume_id],
    }
    receipt_id = submitted.value.json()["data"]["id"]
    title = "档案 Excel（XLSX）" if kind == "xlsx" else "原件压缩包（ZIP）"
    records = (
        dialog(page)
        .get_by_role("listitem")
        .filter(has=page.get_by_text(f"{title} · #{receipt_id}", exact=True))
    )
    download = records.get_by_role("button", name="下载", exact=True)
    expect(download).to_be_visible(timeout=45000)
    capture(page, output, f"desktop-export-{kind}")
    with page.expect_download() as downloaded:
        download.click()
    path = output / f"confirmed.{kind}"
    downloaded.value.save_as(path)
    if kind == "xlsx":
        assert_workbook(path, candidate)
    else:
        with ZipFile(path) as bundle:
            assert len(bundle.namelist()) == 1
            assert bundle.read(bundle.namelist()[0]) == original
    page.keyboard.press("Escape")
    expect(dialog(page)).not_to_be_visible()


def assert_workbook(path, candidate):
    with ZipFile(path) as archive:
        data = b"".join(
            archive.read(name)
            for name in archive.namelist()
            if name.startswith("xl/worksheets/") or name == "xl/sharedStrings.xml"
        )
    text = unescape(data.decode())
    assert candidate in text, (
        "The downloaded workbook is missing the confirmed candidate."
    )


def exercise(browser, base_url, output):
    errors = []
    console_errors = []
    unexpected_http = []
    context = browser.new_context(
        viewport={"width": 1440, "height": 900}, locale="zh-CN", accept_downloads=True
    )

    def instrument(page):
        page.set_default_timeout(12000)
        page.on("pageerror", lambda error: errors.append(str(error)))
        page.on(
            "console",
            lambda message: (
                console_errors.append(message.text) if message.type == "error" else None
            ),
        )

        def record_failed_response(response):
            path = urlsplit(response.url).path
            expected = (
                path == API + "/batches"
                and response.status == 503
                or re.fullmatch(r"/v1/resumes/\d+/profile", path)
                and response.status == 409
            )
            if response.status >= 400 and not expected:
                unexpected_http.append((response.request.method, path, response.status))

        page.on("response", record_failed_response)

    context.on("page", instrument)
    page = context.new_page()
    page.goto(base_url, wait_until="networkidle")
    expect(page.get_by_role("heading", name="简历管理", exact=True)).to_be_visible()
    capture(page, output, "desktop-list")
    no_page_overflow(page)

    # Route and selectors below follow the workbench's accessible controls.
    person, filename, body, phone = evidence_fixture(uuid4().hex[:6])
    intake = page.get_by_role("button", name="接入简历", exact=True)
    intake.focus()
    page.keyboard.press("Enter")
    expect(dialog(page)).to_be_visible()
    page.keyboard.press("Escape")
    expect(dialog(page)).not_to_be_visible()
    expect(intake).to_be_focused()
    intake.click()
    uploader = dialog(page)
    uploader.locator("input[type=file]").set_input_files(
        [
            {"name": filename, "mimeType": "text/plain", "buffer": body},
            {"name": "empty-test.txt", "mimeType": "text/plain", "buffer": b""},
        ],
    )
    expect(uploader.get_by_text(re.compile("文件为空"))).to_be_visible()
    uploader.get_by_role("button", name="移除 empty-test.txt", exact=True).click()
    submit = uploader.get_by_role("button", name=re.compile(r"接入\s*1\s*份简历"))
    expect(uploader.get_by_role("checkbox", name=re.compile("处理授权"))).to_have_count(0)
    capture(page, output, "desktop-upload")
    first_attempt = []

    def lose_first_response(route):
        accepted = route.fetch()
        assert accepted.status == 202
        first_attempt.append(accepted.json()["data"])
        route.fulfill(
            status=503,
            json={
                "status": "error",
                "msg": "连接中断，请重试本次接入。",
                "data": {"retryable": True},
                "errorCode": 10000008,
            },
        )

    page.route("**/v1/resumes/batches", lose_first_response, times=1)
    submit.click()
    expect(uploader.get_by_role("alert")).to_contain_text("重试")
    expect(uploader.get_by_text(re.compile(re.escape(filename)))).to_be_visible()
    with page.expect_response(
        lambda response: is_api("/batches", "POST", response), timeout=20000
    ) as uploaded:
        submit.click()
    assert uploaded.value.status == 202, uploaded.value.status
    batch = uploaded.value.json()["data"]
    assert batch["acceptedCount"] == 1 and batch["rejectedCount"] == 0
    assert batch["id"] == first_attempt[0]["id"] and batch["items"][0]["replayed"]
    resume_id = batch["items"][0]["resumeId"]
    opened_batch = dialog(page)
    expect(opened_batch.get_by_text(filename, exact=True)).to_be_visible()
    capture(page, output, "desktop-batch")
    choose_button(opened_batch, r"查看简历").click()
    detail = dialog(page)
    expect(detail.get_by_text("待复核", exact=True).first).to_be_visible(timeout=45000)
    capture(page, output, "desktop-detail")
    revise = detail.get_by_role("button", name="修订档案", exact=True)
    review = detail.get_by_role("button", name="人工处理", exact=True)
    more = detail.get_by_role("button", name="更多操作", exact=True)
    detail.get_by_role("button", name="原文与证据", exact=True).click()
    basic = detail.get_by_role("heading", name="基本信息", exact=True).locator(
        "xpath=ancestor::section[1]"
    )
    expect(basic.get_by_role("region", name="档案摘要", exact=True)).to_be_visible()
    origin = basic.get_by_role("group", name="简历来源", exact=True)
    expect(origin.get_by_text(filename, exact=True)).to_be_visible()
    expect(origin.get_by_role("link", name="预览", exact=True)).to_have_count(0)
    expect(origin.get_by_role("button", name="预览", exact=True)).to_have_count(0)
    for title in ("简历原件", "解析任务"):
        expect(detail.get_by_role("heading", name=title, exact=True)).to_have_count(0)
    expect(detail.get_by_text("展开原文", exact=True)).to_have_count(0)
    expect(revise).not_to_be_visible()
    expect(review).to_be_visible()
    expect(more).to_be_visible()
    proof = detail.locator('[data-resume-evidence-field="contacts.0.value"]').first
    expect(proof.get_by_role("cell").nth(0)).not_to_contain_text(phone)
    expect(proof.get_by_role("cell").nth(2)).not_to_contain_text(phone)
    detail.get_by_role("button", name="显示证据中的联系方式", exact=True).click()
    expect(proof.get_by_role("cell").nth(0)).to_contain_text(phone)
    expect(proof.get_by_role("cell").nth(2)).to_have_text(phone)
    with page.expect_download() as download:
        origin.get_by_role("button", name="下载原件", exact=True).click()
    assert download.value.suggested_filename == filename
    assert download.value.path().read_bytes() == body

    logs = detail.get_by_role("button", name="处理日志", exact=True)
    logs.click()
    expect(logs).to_have_attribute("aria-pressed", "true")
    expect(revise).not_to_be_visible()
    expect(review).to_be_visible()
    expect(more).to_be_visible()
    detail.get_by_role("button", name="结构化档案", exact=True).click()
    expect(revise).not_to_be_visible()
    expect(review).to_be_visible()

    confirmed_name = person + "复核"
    edit_name(page, confirmed_name, "端到端修订")
    edited = save_profile(page, resume_id, 200)
    assert edited["profile"]["basic"]["name"] == confirmed_name
    assert edited["status"] == 5 and not edited["confirmedAt"]
    review.click()
    detail.get_by_role("combobox", name=re.compile(r"^处理决定")).select_option(
        "create"
    )
    detail.get_by_role("textbox", name="处理说明", exact=True).fill("端到端人工复核")
    capture(page, output, "desktop-confirm")
    with page.expect_response(
        lambda response: is_api(f"/{resume_id}/confirm", "POST", response)
    ) as confirmation:
        detail.get_by_role("button", name="保存处理决定", exact=True).click()
    assert confirmation.value.status == 200, confirmation.value.status
    confirmed = confirmation.value.json()["data"]
    assert (
        confirmed["status"] == 3 and confirmed["talentId"] and confirmed["confirmedAt"]
    )
    assert confirmed["profile"]["basic"]["name"] == confirmed_name

    location = page.url
    competing_context = browser.new_context(
        viewport={"width": 1440, "height": 900},
        locale="zh-CN",
    )
    competing_context.on("page", instrument)
    competing = competing_context.new_page()
    competing.goto(location, wait_until="networkidle")
    expect(dialog(competing)).to_be_visible()
    latest_name = person + "冲突后提交"
    ahead = edit_name(page, person + "先提交", "端到端先提交")
    stale = edit_name(competing, latest_name, "端到端冲突后提交")
    expect(ahead).to_have_value(person + "先提交")
    ahead_result = save_profile(page, resume_id, 200)
    assert ahead_result["profile"]["basic"]["name"] == person + "先提交"
    save_profile(competing, resume_id, 409)
    expect(dialog(competing).get_by_role("alert").first).to_be_visible()
    expect(stale).to_have_value(latest_name)
    capture(competing, output, "desktop-revision-conflict")
    choose_button(dialog(competing), r"^读取最新档案$").click()
    dialog(competing).get_by_text("查看当前输入与最新档案的差异", exact=True).click()
    differences = dialog(competing).get_by_role(
        "table", name="档案变更差异", exact=True
    )
    expect(differences).to_contain_text(person + "先提交")
    expect(differences).to_contain_text(latest_name)
    choose_button(dialog(competing), r"^保留当前输入并继续$").click()
    expect(stale).to_have_value(latest_name)
    resolved = save_profile(competing, resume_id, 200)
    assert resolved["profile"]["basic"]["name"] == latest_name
    assert resolved["revision"] > ahead_result["revision"] > confirmed["revision"]
    competing_context.close()
    latest = request_data(context, base_url, f"/{resume_id}")
    assert latest["profile"]["basic"]["name"] == latest_name
    assert latest["status"] == 3 and latest["talentId"] == confirmed["talentId"]
    assert latest["confirmedAt"] == confirmed["confirmedAt"]
    assert latest["profileParseTaskId"] == confirmed["profileParseTaskId"]

    page.reload(wait_until="networkidle")
    detail.get_by_role("button", name="处理日志", exact=True).click()
    history = detail.get_by_role("table", name="操作记录", exact=True)
    for reason in ("端到端人工复核", "端到端先提交", "端到端冲突后提交"):
        expect(history.get_by_text(reason, exact=True)).to_be_visible()
    capture(page, output, "desktop-operation-log")
    page.keyboard.press("Escape")
    expect(dialog(page)).not_to_be_visible()
    with page.expect_response(
        lambda response: (
            is_api("", "GET", response)
            and parse_qs(urlsplit(response.url).query).get("q") == [phone]
        )
    ) as searched:
        search_for(page, phone)
    assert searched.value.status == 200, searched.value.status
    assert [item["id"] for item in searched.value.json()["data"]["list"]] == [resume_id]
    row = page.get_by_role("row").filter(has_text=latest_name)
    expect(row).to_be_visible(timeout=15000)
    assert phone not in page.url
    browser_storage = page.evaluate(
        "() => JSON.stringify([localStorage, sessionStorage])"
    )
    assert phone not in browser_storage
    for kind in ("xlsx", "zip"):
        row.get_by_role("checkbox").check()
        choose_button(page, r"^导出(?:所选|简历)?$").click()
        export_and_verify(page, output, kind, resume_id, latest_name, body)

    search_for(page, "端到端空列表" + uuid4().hex[:6])
    expect(page.get_by_text("没有符合条件的简历", exact=True)).to_be_visible()
    for name in ("人才管理", "职位管理", "简历管理"):
        page.get_by_role("link", name=name, exact=True).click()
        expect(page.get_by_role("heading", name=name, exact=True)).to_be_visible()

    for width, height in VIEWPORTS[1:]:
        responsive = context.new_page()
        responsive.set_viewport_size({"width": width, "height": height})
        responsive.goto(base_url, wait_until="networkidle")
        expect(
            responsive.get_by_role("heading", name="简历管理", exact=True)
        ).to_be_visible()
        no_page_overflow(responsive)
        capture(responsive, output, f"{width}-list")
        search_for(responsive, latest_name)
        responsive.get_by_role("button", name=latest_name, exact=True).click()
        expect(dialog(responsive)).to_be_visible()
        expect(
            dialog(responsive).get_by_role("button", name="处理日志", exact=True)
        ).to_be_visible()
        no_page_overflow(responsive)
        capture(responsive, output, f"{width}-detail")
        responsive.keyboard.press("Escape")
        expect(dialog(responsive)).not_to_be_visible()
        responsive.close()

    assert not errors, errors
    allowed_status_errors = re.compile(r"Failed to load resource.*(?:409|503)")
    unexpected_console = [
        error for error in console_errors if not allowed_status_errors.search(error)
    ]
    assert not unexpected_console, unexpected_console
    assert not unexpected_http, unexpected_http
    assert all(phone not in message for message in console_errors)
    context.close()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--url", default="http://127.0.0.1:15173")
    parser.add_argument("--output", type=Path)
    parser.add_argument("--channel", default="chrome")
    parser.add_argument("--executable", type=Path)
    args = parser.parse_args()
    if urlsplit(args.url).hostname not in {"127.0.0.1", "::1", "localhost"}:
        parser.error("Use a local isolated test stack.")
    output = (args.output or Path(mkdtemp(prefix="resume-workbench-"))).resolve()
    output.mkdir(parents=True, exist_ok=True)
    print(f"Screenshots and downloads: {output}", flush=True)
    with sync_playwright() as playwright:
        launch = (
            {"executable_path": args.executable}
            if args.executable
            else {"channel": args.channel}
        )
        browser = playwright.chromium.launch(headless=True, **launch)
        try:
            exercise(browser, args.url, output)
        finally:
            browser.close()


if __name__ == "__main__":
    main()
