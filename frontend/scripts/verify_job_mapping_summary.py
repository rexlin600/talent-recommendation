"""Check real job dictionary binding counts, header location, and pending review scope."""

import argparse
from urllib.parse import parse_qs, urlsplit

from playwright.sync_api import expect, sync_playwright


def run(browser, origin, job_id, width):
    page = browser.new_page(viewport={"width": width, "height": 1000})
    portrait_path = f"/v1/jobs/{job_id}/portrait"
    requests = []
    fail_once = True

    def intercept(route):
        nonlocal fail_once
        request = route.request
        url = urlsplit(request.url)
        if request.method != "GET" or url.netloc != urlsplit(origin).netloc:
            return route.abort()
        if url.path == portrait_path:
            requests.append(url.path)
            if fail_once:
                fail_once = False
                return route.fulfill(
                    status=503, json={"status": "error", "msg": "仅测试读取失败"}
                )
        route.continue_()

    real = page.request.get(origin + portrait_path)
    assert real.ok
    portrait = real.json()["data"]
    assert portrait
    distinct = {}
    for condition in portrait["conditions"]:
        if not condition["enabled"]:
            continue
        for leaf in condition["rule"]["terms"] if condition["rule"] else [condition]:
            if leaf["termId"] and leaf["catalog"]:
                distinct[leaf["termId"]] = bool(leaf["conceptRef"]) or distinct.get(
                    leaf["termId"], False
                )
    assert distinct
    count_text = f"已匹配 {sum(distinct.values())}/{len(distinct)}"

    page.route("**/*", intercept)
    page.goto(f"{origin}/jobs?id={job_id}")
    drawer = page.get_by_role("dialog")
    summary = drawer.locator(".job-detail-summary")
    summary.get_by_role("button", name="重新读取词条匹配").click()
    expect(summary.get_by_text(count_text, exact=True)).to_be_visible()
    expect(summary.get_by_text("用人单位", exact=True)).to_be_visible()
    assert (
        summary.get_by_text(count_text, exact=True).bounding_box()["y"]
        > summary.get_by_text("用人单位", exact=True).bounding_box()["y"]
    )
    link = summary.get_by_role("link", name="查看词条审核")
    expected = {
        "jobId": [job_id],
        "view": ["term"],
        "subjectType": ["job"],
        "status": ["pending"],
    }
    assert parse_qs(urlsplit(link.get_attribute("href")).query) == expected

    drawer.get_by_role("button", name="岗位画像", exact=True).click()
    expect(link).to_be_visible()
    expect(summary.get_by_text(count_text, exact=True)).to_be_visible()
    expect(drawer.get_by_role("link", name="查看词条审核", exact=True)).to_have_count(1)
    with page.expect_request(
        lambda request: urlsplit(request.url).path == portrait_path
    ):
        page.evaluate(
            """id => { const channel = new BroadcastChannel('job-portrait-updated');
            channel.postMessage(id); channel.close(); }""",
            job_id,
        )
    expect(summary.get_by_text(count_text, exact=True)).to_be_visible()
    assert page.evaluate("document.documentElement.scrollWidth <= innerWidth")
    assert len(requests) >= 3
    link.click()
    expect(page.get_by_role("heading", name="词条映射审核", exact=True)).to_be_visible()
    expect(page.get_by_text(f"当前定位到岗位 #{job_id}", exact=False)).to_be_visible()
    assert parse_qs(urlsplit(page.url).query) == expected
    page.close()
    print(
        f"{width}px: real bound/total {count_text}, scoped pending link, profile/portrait header, retry"
    )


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
        browser.close()
