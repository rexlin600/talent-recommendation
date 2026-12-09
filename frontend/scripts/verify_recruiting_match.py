"""Read-only browser acceptance over a real, isolated LOCAL recommendation service.

Prerequisites: a loopback frontend with its proxy pointing to a throwaway MySQL
database containing only synthetic data. Provide three distinct recruiting jobs
within the first page: one with a populated existing window, one not yet ready,
and one with a generated, empty window. The browser does not create windows or
submit feedback. The fixture company names must all start with --fixture-prefix.
Example: python verify_recruiting_match.py --url http://127.0.0.1:25183 \
  --matched 9 --pending 10 --empty 7 --fixture-prefix 示例企业 --screenshot view.png
"""

import argparse
import re
from pathlib import Path
from urllib.parse import urlsplit

from playwright.sync_api import expect, sync_playwright


def api(page, url, path):
    response = page.request.get(f"{url}/v1/recommendations/{path}")
    assert response.ok, f"Fixture API {path}: HTTP {response.status}"
    body = response.json()
    assert body["status"] == "ok", f"Fixture API {path} returned an error"
    return body["data"]


def fixture(page, args):
    ids = (args.matched, args.pending, args.empty)
    assert all(re.fullmatch(r"[1-9]\d{0,18}", i) for i in ids) and len(set(ids)) == 3
    data = api(page, args.url, "projects?pageNo=1&pageSize=20")
    assert data["list"] and data["total"] == len(data["list"]), (
        "Use a dedicated, small synthetic fixture"
    )
    assert all(
        (row["company"] or "").startswith(args.fixture_prefix) for row in data["list"]
    ), "Refusing to open or capture non-fixture companies"
    projects = {row["id"]: row for row in data["list"]}
    assert set(ids) <= projects.keys(), "Missing synthetic project"
    matched, pending, empty = [projects[key] for key in ids]
    assert matched["ready"] and not pending["ready"] and empty["ready"]
    windows = [
        api(page, args.url, f"windows/{job['latestWindowId']}")
        for job in (matched, empty)
    ]
    assert windows[0]["items"] and not windows[1]["items"]
    for window, project in zip(windows, (matched, empty)):
        assert window["jobId"] == project["id"] and not window["archived"]
    return matched, pending, empty, windows[0]


def geometry(left, right, *, narrow=False):
    lhs, rhs = left.bounding_box(), right.bounding_box()
    assert lhs and rhs, "Both panels must be rendered"
    if narrow:
        assert rhs["y"] >= lhs["y"] + lhs["height"] - 2, (
            "Panels should stack on narrow screens"
        )
        return
    assert rhs["x"] >= lhs["x"] + lhs["width"] - 1 and abs(lhs["y"] - rhs["y"]) <= 2
    share = lhs["width"] / (lhs["width"] + rhs["width"])
    assert 0.28 <= share <= 0.32, f"Unexpected desktop split: {share:.1%}"
    return share


def exercise(page, args):
    matched, pending, empty, window = fixture(page, args)
    url = f"{args.url}/recommendations"
    violations = []
    errors = []
    page.on("pageerror", lambda error: errors.append(str(error)))

    def local_only(route):
        req = route.request
        loc = urlsplit(req.url)
        if loc.scheme in {"http", "https"} and (
            loc.netloc != urlsplit(url).netloc or req.method != "GET"
        ):
            violations.append((req.method, loc.path))
            route.abort()
        else:
            route.continue_()

    page.route("**/*", local_only)
    page.goto(f"{url}?job={matched['id']}")
    ranked = page.get_by_role("list", name="按推荐顺序排列的人才")
    expect(ranked).to_be_visible()
    expect(ranked.get_by_role("listitem")).to_have_count(len(window["items"]))
    expect(ranked.get_by_label("硬性条件命中")).to_have_count(len(window["items"]))
    expect(ranked.get_by_label("优先条件及加分项命中")).to_have_count(len(window["items"]))
    preferred_filter = page.get_by_role("checkbox", name="命中优先条件")
    bonus_filter = page.get_by_role("checkbox", name="命中加分项")
    preferred_filter.check()
    preferred = [row for row in window["items"] if sum(row.get("preferredHits") or [])]
    expect(ranked.get_by_role("listitem")).to_have_count(len(preferred))
    bonus_filter.check()
    both = [row for row in preferred if sum(row.get("tagHits") or [])]
    expect(ranked.get_by_role("listitem")).to_have_count(len(both))
    bonus_filter.uncheck()
    preferred_filter.uncheck()
    expect(ranked.get_by_role("listitem")).to_have_count(len(window["items"]))
    left = page.get_by_role("region", name="招聘中的项目", exact=True)
    right = page.get_by_role("region", name="人才推荐", exact=True)
    share = geometry(left, right)
    assert page.evaluate("document.documentElement.scrollWidth <= innerWidth")
    if args.screenshot:
        page.screenshot(path=str(args.screenshot), animations="disabled")
    if window["items"][0]["requirements"]:
        ranked.locator("summary").first.click()
        expect(ranked.get_by_role("button", name="记录反馈").first).to_be_visible()

    def pick(job):
        left.locator(f'[data-project-id="{job["id"]}"]').click()

    pick(pending)
    expect(right).to_contain_text(pending["title"])
    expect(ranked).to_have_count(0)
    expect(right).to_contain_text("尚未就绪")
    expect(right.get_by_role("button", name="生成推荐", exact=True)).to_have_count(0)
    pick(empty)
    expect(right).to_contain_text(empty["title"])
    expect(right).to_contain_text("暂无通过")
    expect(ranked).to_have_count(0)
    page.goto(f"{url}?window={window['id']}&historical=true")
    archived = page.get_by_role("list", name="当时保留的窗口席位")
    expect(archived).to_be_visible()
    expect(right).to_contain_text(matched["title"])
    archived.locator("summary").first.click()
    expect(right.get_by_role("button", name="记录反馈")).to_have_count(0)
    page.reload()
    expect(archived).to_be_visible()
    page.set_viewport_size({"width": 390, "height": 844})
    geometry(left, right, narrow=True)
    assert page.evaluate("document.documentElement.scrollWidth <= innerWidth"), (
        "Narrow viewport overflow"
    )
    page.goto(f"{url}?job={pending['id']}&window={window['id']}")
    expect(right.get_by_role("alert")).to_contain_text("不一致")
    expect(ranked).to_have_count(0)
    assert not errors, errors
    assert not violations, violations
    print(
        f"PASS: desktop {share:.1%}/{1 - share:.1%}; {len(window['items'])} ranked people; "
        "project switch, no-portrait, zero eligible, historical reload/read-only, mixed-link isolation and mobile layout."
    )


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--url", required=True, help="Isolated loopback frontend origin; no default"
    )
    for arg in ("matched", "pending", "empty", "fixture-prefix"):
        parser.add_argument(f"--{arg}", required=True)
    parser.add_argument(
        "--screenshot", type=Path, help="Optional, synthetic environment only"
    )
    parser.add_argument("--browser-channel", default="chrome")
    args = parser.parse_args()
    loc = urlsplit(args.url)
    if (
        loc.scheme != "http"
        or loc.hostname not in {"127.0.0.1", "localhost", "::1"}
        or not loc.port
        or loc.port in {5173, 8000}
        or loc.username
        or loc.password
        or loc.path not in {"", "/"}
        or loc.query
        or loc.fragment
        or not args.fixture_prefix.strip()
    ):
        parser.error(
            "Use an explicitly isolated HTTP loopback port and nonempty fixture prefix"
        )
    args.url = args.url.rstrip("/")
    with sync_playwright() as p:
        browser = p.chromium.launch(channel=args.browser_channel)
        try:
            page = browser.new_page(
                viewport={"width": 1500, "height": 980},
                locale="zh-CN",
                reduced_motion="reduce",
            )
            exercise(page, args)
        finally:
            browser.close()


if __name__ == "__main__":
    main()
