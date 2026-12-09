"""Read live job fields without mutation; simulate in-place save/collision in Chrome."""

import argparse
from copy import deepcopy
from urllib.parse import urlsplit

from playwright.sync_api import expect, sync_playwright


def run(browser, base, job_id, width):
    page = browser.new_page(viewport={"width": width, "height": 960})
    expected_path = f"/v1/jobs/{job_id}"
    errors, requests = [], []
    current = None
    mode = "readonly"

    def intercept(route):
        nonlocal current
        request = route.request
        location = urlsplit(request.url)
        if location.netloc != urlsplit(base).netloc:
            return route.abort()
        if request.method == "GET" and location.path == expected_path:
            if current is None:
                original = route.fetch()
                assert original.ok, original.status
                current = original.json()
                return route.fulfill(response=original)
            return route.fulfill(json=current)
        if request.method == "GET":
            return route.continue_()
        if request.method != "PUT" or location.path != f"{expected_path}/facts":
            return route.abort()
        assert mode in ("success", "conflict", "round"), "unexpected archive mutation"
        body = request.post_data_json
        requests.append(body)
        if mode == "round":
            assert body["profile"] == {}
            assert set(body["details"]) == {"interview", "contacts"}
            assert body["details"]["interview"][0]["roundNo"] == 4
            contact = body["details"]["contacts"][0]
            assert contact["interviewRoundNo"] == 4
            assert contact["contactId"] == "555"
            assert "phone" not in contact and "wechat" not in contact
        else:
            assert set(body["profile"]) == {"salaryNotes"}, body.keys()
            assert body["details"] == {}
        assert body["editToken"] == current["data"]["job"]["editToken"]
        if mode == "conflict":
            return route.fulfill(
                status=409,
                json={"status": "error", "msg": "岗位已更新，请刷新后重试。"},
            )
        updated = deepcopy(current)
        updated["data"]["job"]["editToken"] += 1
        updated["data"]["job"]["archiveConfirmed"] = False
        updated["data"]["profile"].update(body["profile"])
        updated["data"]["details"].update(body["details"])
        current = updated
        return route.fulfill(json=current)

    page.on("pageerror", lambda error: errors.append(str(error)))
    page.route("**/*", intercept)
    page.goto(f"{base}/jobs?id={job_id}")
    drawer = page.get_by_role("dialog", name="岗位详情")
    expect(drawer.get_by_role("button", name="岗位详情", exact=True)).to_be_visible()
    expect(
        drawer.locator(".job-profile-panel").get_by_text("未填写", exact=True).first
    ).to_be_visible()
    for button in (
        "编辑岗位基本信息",
        "编辑档案确认与有效期",
        "编辑排班与休息",
        "编辑具体地址",
        "编辑面试轮次",
        "编辑招聘联系人",
    ):
        expect(drawer.get_by_role("button", name=button, exact=True)).to_be_visible()
    visible_values = drawer.locator('[data-job-edit-block="compensation:薪资范围"]')
    visible_values.get_by_role("button", name="编辑薪资范围", exact=True).click()
    expect(drawer.get_by_role("heading", name="岗位详情", exact=True)).to_be_visible()
    input_field = visible_values.get_by_label("薪资补充说明", exact=True)
    expect(input_field).to_be_visible()
    input_field.fill("仅合成浏览器测试，取消不改岗位")
    visible_values.get_by_role("button", name="取消", exact=True).click()
    assert requests == []
    expect(
        visible_values.get_by_role("button", name="编辑薪资范围", exact=True)
    ).to_be_focused()
    expect(
        visible_values.get_by_text("仅合成浏览器测试，取消不改岗位", exact=True)
    ).to_have_count(0)

    mode = "conflict"
    visible_values.get_by_role("button", name="编辑薪资范围", exact=True).click()
    input_field.fill("仅模拟版本冲突")
    visible_values.get_by_role("button", name="保存此处", exact=True).click()
    expect(visible_values.get_by_role("alert")).to_contain_text("岗位已更新")
    expect(input_field).to_have_value("仅模拟版本冲突")
    visible_values.get_by_role("button", name="取消", exact=True).click()

    mode = "success"
    visible_values.get_by_role("button", name="编辑薪资范围", exact=True).click()
    input_field.fill("仅合成保存，不写真实数据")
    visible_values.get_by_role("button", name="保存此处", exact=True).click()
    expect(
        visible_values.get_by_text("仅合成保存，不写真实数据", exact=True)
    ).to_be_visible()
    expect(
        drawer.get_by_role("status").get_by_text("已保存岗位信息。", exact=True)
    ).to_be_visible()
    assert len(requests) == 2

    # Only this intercepted browser response carries the artificial episode.
    current["data"]["details"].update(
        {
            "interview": [{"roundNo": 3, "mode": 3, "interviewerRole": "合成面试官"}],
            "contacts": [
                {
                    "contactId": "555",
                    "sortOrder": 1,
                    "interviewRoundNo": 3,
                    "name": "合成联络人",
                    "hasPhone": True,
                    "hasWechat": False,
                }
            ],
        }
    )
    page.reload()
    mode = "round"
    round_block = drawer.locator('[data-job-edit-block="interviews:面试轮次"]')
    round_block.get_by_role("button", name="编辑面试轮次", exact=True).click()
    round_block.get_by_role("spinbutton", name="面试轮次").fill("4")
    round_block.get_by_role("button", name="保存此处", exact=True).click()
    expect(round_block.get_by_text("第 4 轮", exact=True).first).to_be_visible()
    expect(round_block.get_by_text("合成联络人", exact=True)).to_be_visible()
    assert len(requests) == 3
    assert not errors, errors
    assert page.evaluate("document.documentElement.scrollWidth <= innerWidth")
    page.close()


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--url", required=True)
    parser.add_argument("--job-id", required=True)
    args = parser.parse_args()
    base = args.url.rstrip("/")
    assert urlsplit(base).hostname in ("127.0.0.1", "localhost", "::1")
    assert args.job_id.isdigit()
    with sync_playwright() as playwright:
        browser = playwright.chromium.launch(channel="chrome")
        for width in (1440, 390):
            run(browser, base, args.job_id, width)
            print(
                f"{width}px: local reading, interception only, inline save/cancel and conflict"
            )
        browser.close()
