"""Verify in-page résumé editing with a local real read and an intercepted synthetic write."""

import argparse
from urllib.parse import urlsplit

from playwright.sync_api import expect, sync_playwright


def exercise(page, url, resume_id):
    origin = urlsplit(url).netloc
    detail_path = f"/v1/resumes/{resume_id}"
    write = []
    result = page.request.get(url + detail_path)
    assert result.ok
    payload = result.json()
    fixture = payload["data"]
    fixture["profile"] = {
        "basic": {"name": "合成核验档案"},
        "contacts": [{"contactType": 1, "value": "13800138042"}],
        "work": [{"companyName": "合成公司", "positionTitle": "质检员", "teamSize": 3}],
        "evaluation": {"summary": "未修改的自我评价"},
    }

    def intercept(route):
        request = route.request
        address = urlsplit(request.url)
        if address.netloc != origin:
            return route.abort()
        if request.method == "GET" and address.path == detail_path:
            return route.fulfill(json=payload)
        if request.method == "PUT" and address.path == detail_path + "/profile":
            candidate = request.post_data_json
            assert candidate["expectedRevision"] == fixture["revision"]
            write.append(candidate)
            if len(write) == 1:
                assert candidate["profile"]["evaluation"]["summary"] == "未修改的自我评价"
                fixture["revision"] += 1
                fixture["profile"]["evaluation"]["summary"] = "并发更新的自我评价"
                return route.fulfill(status=409, json={"status": "error", "msg": "档案已更新"})
            assert candidate["profile"]["evaluation"]["summary"] == "并发更新的自我评价"
            return route.fulfill(
                json={
                    "status": "ok",
                    "data": {**fixture, "revision": fixture["revision"] + 1, "profile": candidate["profile"]},
                },
            )
        if request.method != "GET":
            return route.abort()
        return route.continue_()

    page.route("**/*", intercept)
    page.goto(f"{url}/resumes?id={resume_id}")
    dialog = page.get_by_role("dialog", name="简历详情")
    work = dialog.get_by_role("region", name="工作经历", exact=True)
    expect(work).to_be_visible()
    expect(dialog.get_by_text("13800138042", exact=True)).to_have_count(0)
    expect(dialog.get_by_text("查看本节全部字段", exact=True)).to_have_count(0)
    expect(work.get_by_text("团队规模", exact=True)).to_be_visible()
    expect(work.get_by_text("标准岗位编码", exact=True)).to_have_count(0)
    expect(work.locator('[data-field-key="teamSize"] dd')).to_have_text("3")
    expect(work.locator('[data-field-key="employmentType"] dd')).to_have_text("未填写")
    expect(work.locator('[data-field-key="positionConceptCode"] dd')).to_have_count(0)
    work.get_by_role("button", name="编辑工作经历").click()
    expect(dialog.get_by_role("region", name="教育经历", exact=True)).to_be_visible()
    expect(dialog.get_by_role("button", name="简历原文", exact=True)).to_be_disabled()
    work.get_by_label("团队规模", exact=True).fill("4")
    work.get_by_role("button", name="取消", exact=True).click()
    assert not write
    work.get_by_role("button", name="编辑工作经历").click()
    expect(work.get_by_label("团队规模", exact=True)).to_have_value("3")
    work.get_by_label("团队规模", exact=True).fill("7")
    work.get_by_label("处理说明", exact=True).fill("合成验收：核对团队规模")
    work.get_by_role("button", name="保存修订", exact=True).click()
    expect(work.get_by_text("简历已更新", exact=True)).to_be_visible()
    work.get_by_role("button", name="读取最新档案").click()
    work.get_by_role("button", name="保留当前输入并继续").click()
    expect(work.get_by_label("团队规模", exact=True)).to_have_value("7")
    work.get_by_role("button", name="保存修订", exact=True).click()
    expect(dialog.get_by_text("简历资料已保存。")).to_be_visible()
    assert write[1]["profile"]["work"][0]["teamSize"] == 7
    assert not page.evaluate(
        "Array.from(document.querySelectorAll('.record-drawer')).some(x => x.getBoundingClientRect().right > innerWidth)"
    )


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--url", default="http://127.0.0.1:5173")
    parser.add_argument("--resume-id", required=True)
    args = parser.parse_args()
    assert urlsplit(args.url).hostname in ("127.0.0.1", "localhost")
    with sync_playwright() as api:
        browser = api.chromium.launch(channel="chrome")
        for width in (1360, 390):
            page = browser.new_page(viewport={"width": width, "height": 900})
            exercise(page, args.url.rstrip("/"), args.resume_id)
            page.close()
        browser.close()
    print("PASS résumé chapter inline editing, field coverage, cancel, revision conflict and mock save at desktop/mobile widths")
