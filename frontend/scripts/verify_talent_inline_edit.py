"""Local browser checks: real talent reads; all writes intercepted or aborted."""

import argparse
from urllib.parse import urlsplit

from playwright.sync_api import expect, sync_playwright


def exercise(browser, origin, talent_id, width):
    page = browser.new_page(viewport={"width": width, "height": 940})
    root = f"/v1/talents/{talent_id}"
    response = page.request.get(origin + root)
    assert response.ok
    detail = response.json()["data"]
    resume_id = detail["primaryResumeId"]
    assert detail["state"] == 1 and resume_id
    writes = []
    errors = []
    page.on("pageerror", lambda error: errors.append(str(error)))

    def intercept(route):
        request = route.request
        path = urlsplit(request.url).path
        if request.method == "GET":
            return route.continue_()
        if path == root and request.method == "PATCH":
            updates = request.post_data_json
            assert updates["expectedVersion"] == detail["version"]
            assert updates["jobSearchStatus"] == 2
            writes.append("conflict")
            return route.fulfill(
                status=409, json={"status": "error", "msg": "档案已变更", "errorMsg": "档案已变更"}
            )
        if path == f"{root}/primary-resume/{resume_id}/profile" and request.method == "PUT":
            updates = request.post_data_json
            assert updates["expectedTalentVersion"] == detail["version"]
            assert updates["profile"]["basic"]["name"] == "仅浏览器验收用"
            assert updates["reason"] == "核对资料"
            result = page.request.get(f"{origin}/v1/resumes/{resume_id}")
            assert result.ok
            payload = result.json()
            assert updates["expectedRevision"] == payload["data"]["revision"]
            payload["data"]["profile"] = updates["profile"]
            payload["data"]["revision"] += 1
            writes.append("saved")
            return route.fulfill(json=payload)
        return route.abort()

    page.route("**/*", intercept)
    page.goto(f"{origin}/talents?id={talent_id}")
    dialog = page.get_by_role("dialog", name="人才档案")
    basic = dialog.get_by_role("button", name="编辑基本信息", exact=True)
    expect(basic).to_be_visible()
    basic.click()
    editor = dialog.locator(".talent-source-editor")
    expect(editor).to_be_visible()
    expect(dialog.get_by_role("heading", name="教育经历", exact=True)).to_be_visible()
    editor.get_by_role("button", name="取消", exact=True).click()
    expect(editor).to_have_count(0)
    assert not writes

    management = dialog.get_by_role("region", name="人才管理字段")
    management.get_by_role("button", name="编辑求职状态").click()
    management.get_by_label("求职状态", exact=True).select_option("2")
    management.get_by_label("修改说明").fill("核对求职状态")
    management.get_by_role("button", name="保存", exact=True).click()
    expect(management.get_by_role("button", name="放弃本次修改并刷新")).to_be_visible()
    management.get_by_role("button", name="放弃本次修改并刷新").click()
    assert writes == ["conflict"]

    dialog.get_by_role("button", name="档案字段", exact=True).click()
    expect(dialog.get_by_role("heading", name="工作经历", exact=True)).to_be_visible()
    dialog.get_by_role("button", name="编辑基本信息", exact=True).click()
    editor.get_by_label("姓名", exact=True).fill("仅浏览器验收用")
    editor.get_by_label("修改说明").fill("核对资料")
    editor.get_by_role("button", name="保存修改", exact=True).click()
    expect(dialog.get_by_text("主简历已保存。画像按新修订更新。")).to_be_visible()
    assert writes == ["conflict", "saved"]
    assert page.evaluate("document.documentElement.scrollWidth <= innerWidth")
    assert not errors, errors
    page.close()
    print(f"Talent inline primary source and metadata: {width}px, no live writes")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--url", default="http://127.0.0.1:5173")
    parser.add_argument("--talent-id", required=True)
    args = parser.parse_args()
    origin = args.url.rstrip("/")
    assert urlsplit(origin).hostname in ("127.0.0.1", "localhost") and args.talent_id.isdecimal()
    with sync_playwright() as playwright:
        browser = playwright.chromium.launch(channel="chrome")
        for width in (1360, 390):
            exercise(browser, origin, args.talent_id, width)
        browser.close()
