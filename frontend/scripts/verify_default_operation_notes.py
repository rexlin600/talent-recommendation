"""Read local workbench records; intercept retry and rebuild without real writes."""

import argparse
from urllib.parse import urlsplit

from playwright.sync_api import expect, sync_playwright


def exercise(browser, origin, resume_id, talent_id, width):
    page = browser.new_page(viewport={"width": width, "height": 940})
    resume_path = f"/v1/resumes/{resume_id}"
    portrait_path = f"/v1/talents/{talent_id}/profile"
    resume = page.request.get(origin + resume_path).json()["data"]
    portrait = page.request.get(origin + portrait_path).json()["data"]
    recorded = []

    def intercept(route):
        request = route.request
        address = urlsplit(request.url)
        if address.netloc != urlsplit(origin).netloc:
            return route.abort()
        if request.method == "GET":
            return route.continue_()
        if request.method != "POST":
            return route.abort()
        if address.path == f"{resume_path}/parse-tasks":
            assert request.post_data_json == {
                "reason": "重新解析",
                "expectedRevision": resume["revision"],
            }
            recorded.append("retry")
            return route.fulfill(status=202, json={"status": "ok", "data": resume})
        if address.path == f"{portrait_path}/rebuild":
            assert request.post_data_json == {
                "reason": "重新生成",
                "expectedTalentVersion": portrait["talentVersion"],
                "expectedProfileVersion": portrait["profileVersion"],
            }
            recorded.append("rebuild")
            return route.fulfill(status=200, json={"status": "ok", "data": portrait})
        return route.abort()

    page.route("**/*", intercept)
    page.goto(f"{origin}/resumes?id={resume_id}")
    resume_drawer = page.get_by_role("dialog")
    resume_drawer.get_by_role("button", name="更多操作", exact=True).click()
    resume_drawer.get_by_role("button", name="重新解析", exact=True).click()
    expect(resume_drawer.get_by_label("处理说明", exact=True)).to_have_count(0)
    resume_drawer.get_by_role("button", name="提交重新解析", exact=True).click()
    expect(resume_drawer.get_by_text("解析任务已提交。", exact=True)).to_be_visible()
    assert recorded == ["retry"]
    page.goto(f"{origin}/talents?id={talent_id}")
    talent_drawer = page.get_by_role("dialog", name="人才档案")
    talent_drawer.get_by_role("button", name="重新生成画像", exact=True).click()
    expect(talent_drawer.get_by_label("重建原因", exact=True)).to_have_count(0)
    talent_drawer.get_by_role("button", name="确认重新生成", exact=True).click()
    expect(talent_drawer.get_by_text("重建请求已登记。", exact=True)).to_be_visible()
    assert recorded == ["retry", "rebuild"]
    page.close()
    print(f"Default operation notes: {width}px, both requests intercepted")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--url", default="http://127.0.0.1:5173")
    parser.add_argument("--resume-id", required=True)
    parser.add_argument("--talent-id", required=True)
    args = parser.parse_args()
    assert urlsplit(args.url).hostname in {"127.0.0.1", "localhost"}
    assert args.resume_id.isdecimal() and args.talent_id.isdecimal()
    with sync_playwright() as pw:
        browser = pw.chromium.launch(channel="chrome")
        for width in (1360, 390):
            exercise(browser, args.url.rstrip("/"), args.resume_id, args.talent_id, width)
        browser.close()
