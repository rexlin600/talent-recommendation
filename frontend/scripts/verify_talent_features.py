"""Read-only acceptance for published talent features and the chapter directory.

Run against a local workspace with published portraits that include the new features.
Use --api-only to check the public data before starting browser acceptance.
"""

import argparse
import re
from collections import Counter
from copy import deepcopy
from urllib.parse import urlsplit

from playwright.sync_api import expect, sync_playwright
from verify_talent_portrait import (
    body_fits,
    browser_errors,
    envelope,
    mock_profile,
    response_data,
    tab,
)

GROUPS = {
    "education",
    "industry",
    "role",
    "skill",
    "language",
    "management",
    "experience",
}


def verify_published(request):
    resumes = {}
    profiles = []
    bases = Counter()
    page = 1
    while True:
        directory = response_data(request, f"/v1/talents?pageSize=100&pageNo={page}")
        for row in directory["list"]:
            if row["profileState"] != 2:
                continue
            portrait = response_data(request, f"/v1/talents/{row['id']}/profile")
            groups = portrait["featureGroups"]
            assert len(groups) == 7 and {g["key"] for g in groups} == GROUPS
            all_items = []
            for group in groups:
                for item in group["items"]:
                    assert (
                        item["groupKey"] == group["key"]
                        and item["label"]
                        and item["value"]
                    )
                    assert item["basis"] and item["evidence"]
                    assert all(
                        f["key"] and f["label"] and f["value"] for f in item["fields"]
                    )
                    assert all(
                        ref["catalog"] and ref["reference"] and ref["label"]
                        for ref in item["catalogRefs"]
                    )
                    for ref in item["evidence"]:
                        source = ref["resumeId"]
                        if source not in resumes:
                            resumes[source] = response_data(
                                request, f"/v1/resumes/{source}"
                            )
                        resume = resumes[source]
                        assert resume["talentId"] == portrait["talentId"]
                        assert ref["revision"] == resume["revision"]
                        assert ref["snippet"].strip() and ref["recordId"]
                    bases[item["basis"]] += 1
                    all_items.append(item)
            # Every advertised fact must also be present in its own structured section.
            assert all(item in all_items for item in portrait["featuredFeatures"])
            profiles.append(portrait)
        if page * 100 >= directory["total"]:
            break
        page += 1
    assert profiles and bases, "No new published facts in this workspace"
    print(
        f"{len(profiles)} available portraits, {len(resumes)} source resumes, {sum(bases.values())} published features verified"
    )
    return profiles


def open_profile(page, portrait):
    page.goto(f"/talents?id={portrait['talentId']}", wait_until="networkidle")
    drawer = page.get_by_role("dialog")
    expect(drawer.get_by_role("navigation", name="人才画像目录")).to_be_visible()
    return drawer


def verify_navigation(drawer, page, width):
    nav = drawer.get_by_role("navigation", name="人才画像目录")
    buttons = nav.locator("button[data-target]")
    keys = buttons.evaluate_all("bs => bs.map(b => b.dataset.target)")
    assert keys[0] == "overview" and "job-fit" in keys
    sections = drawer.locator("[data-portrait-section]")
    assert sections.evaluate_all("es => es.map(e => e.dataset.portraitSection)") == keys
    box = nav.bounding_box()
    first = sections.first.bounding_box()
    assert box and first
    if width >= 1024:
        assert first["x"] + first["width"] <= box["x"] + 2
    for key in keys:
        button = nav.locator(f'button[data-target="{key}"]')
        button.press("Enter")
        expect(button).to_have_attribute("aria-current", "location")
        expect(nav.locator('[aria-current="location"]')).to_have_count(1)
        heading = (
            drawer.locator(f'[data-portrait-section="{key}"]')
            .get_by_role("heading")
            .first
        )
        expect(heading).to_be_focused()
        assert heading.evaluate("""h => {
          const r=h.getBoundingClientRect(), s=h.closest('.drawer-body').getBoundingClientRect();
          return r.top >= s.top-1 && r.bottom <= s.bottom+1;
        }""")
        if width < 600:
            assert button.evaluate("""b => {
              const r=b.getBoundingClientRect(), n=b.closest('nav').getBoundingClientRect();
              return r.left >= n.left-1 && r.right <= n.right+1;
            }""")
    assert body_fits(page)


def sample_for(profiles, basis, predicate=lambda i: True):
    for portrait in profiles:
        for group in portrait["featureGroups"]:
            for item in group["items"]:
                if (
                    item["basis"] == basis
                    and not item["historical"]
                    and predicate(item)
                ):
                    return portrait, item
    raise AssertionError(f"Published samples require a matching {basis} fact")


def qs_100(item):
    return any(f["key"] == "qsRank" for f in item["fields"])


def normalized(value):
    return re.sub(r"\s+", "", value).casefold()


def verify_real_facts(page, profiles):
    cases = [
        ("education", "school_directory", qs_100, ("QS",)),
        (
            "education",
            "school_directory",
            lambda i: "211" in i["value"] and "985" not in i["value"],
            ("211",),
        ),
        (
            "industry",
            "project_context",
            lambda i: i["label"] == "化妆品",
            ("化妆品", "项目"),
        ),
        (
            "skill",
            "skill_declared",
            lambda i: i["label"].casefold() == "excel" and "熟练" in i["value"],
            ("Excel", "熟练"),
        ),
        (
            "language",
            "language_record",
            lambda i: "二级甲等" in i["value"],
            ("普通话", "二级甲等"),
        ),
        (
            "language",
            "exam_certificate",
            lambda i: "英语专业四级" in i["label"],
            ("TEM-4",),
        ),
        ("management", "people_management", lambda i: True, ()),
    ]
    for facet, basis, matches, tokens in cases:
        portrait, item = sample_for(profiles, basis, matches)
        drawer = open_profile(page, portrait)
        supported_roles = {
            field["value"]
            for group in portrait["featureGroups"]
            for fact in group["items"]
            if fact["basis"] == "role_record" and not fact["historical"]
            for field in fact["fields"]
            if field["key"] == "rawRole"
        }
        directions = drawer.locator(
            "[data-role-directions] .direction-name"
        ).all_text_contents()
        assert len(directions) <= 3 and set(directions) <= supported_roles
        more = drawer.get_by_role("button", name=re.compile(r"展开其余 \d+ 项特征"))
        if more.count():
            more.click()
        expect(
            drawer.locator(
                "blockquote, details.source-record, .feature-evidence, .fact-list"
            )
        ).to_have_count(0)
        chips = drawer.locator(f'[data-facet="{facet}"]')
        texts = [normalized(t) for t in chips.all_text_contents()]
        assert texts and len(set(texts)) == len(texts), (
            f"Duplicate or missing {facet} chip"
        )
        merged = " ".join(texts)
        if facet == "education" and qs_100(item):
            tokens = (
                *tokens,
                *(
                    f["value"]
                    for f in item["fields"]
                    if f["key"] in {"qsEdition", "qsRank"}
                ),
            )
        assert all(normalized(s) in merged for s in tokens), (
            f"Missing published {basis} chip qualifier"
        )
        if facet == "education" and not qs_100(item):
            assert not any(x in merged for x in ("qs100", "qs世界前100", "985"))
        if facet == "skill":
            assert sum("excel" in t for t in texts) == 1
        if facet == "management":
            assert not re.search(r"管理\d+人|带领\d+人", merged)


def verify_single_source(page, profiles):
    portrait, skill = sample_for(
        profiles,
        "skill_declared",
        lambda i: i["label"].lower() == "excel" and "熟练" in i["value"],
    )
    fixture = deepcopy(portrait)
    group = next(g for g in fixture["featureGroups"] if g["key"] == "skill")
    skill = next(i for i in group["items"] if i["label"] == skill["label"])
    first = {**skill["evidence"][0], "snippet": "浏览器核对同一行原文甲"}
    second = {**first, "snippet": "浏览器核对同一行原文乙"}
    skill["evidence"] = [first, second]
    group["items"].append({**deepcopy(skill), "label": skill["label"].swapcase()})
    industry_group = next(g for g in fixture["featureGroups"] if g["key"] == "industry")
    employer = {
        **skill,
        "groupKey": "industry",
        "basis": "employer_distinction",
        "label": "验收上市企业",
        "value": "《财富》中国企业榜单",
        "catalogRefs": [
            {"catalog": "company", "reference": "92011", "label": "验收上市企业"}
        ],
        "evidence": [
            {
                **first,
                "sourceType": "resume_work_experience",
                "recordId": "92011",
                "snippet": "于验收上市企业任职",
            }
        ],
        "fields": [
            {"key": key, "label": label, "value": v}
            for key, label, v in (
                ("company", "任职企业", "验收上市企业"),
                ("listing", "具名榜单", "《财富》中国企业榜单"),
                ("listingYear", "年份", "2024"),
                ("listingRank", "企业排名", "28"),
                ("listingSource", "榜单来源", "https://www.fortunechina.com/fixture"),
            )
        ],
    }
    industry_group["items"] = [
        employer,
        {
            **employer,
            "label": "过往企业",
            "historical": True,
            "catalogRefs": [
                {"catalog": "company", "reference": "92012", "label": "过往企业"}
            ],
            "evidence": [
                {
                    **first,
                    "sourceType": "resume_work_experience",
                    "recordId": "92012",
                    "snippet": "于过往企业任职",
                }
            ],
            "fields": [
                {**f, "value": "过往企业"} if f["key"] == "company" else f
                for f in employer["fields"]
            ],
        },
    ]
    education = next(g for g in fixture["featureGroups"] if g["key"] == "education")
    education["items"] = [
        {
            **skill,
            "groupKey": "education",
            "basis": "education_record",
            "label": "验收院校独立学院",
            "value": "本科",
            "fields": [],
            "catalogRefs": [],
            "evidence": [
                {
                    **first,
                    "sourceType": "resume_education",
                    "recordId": "92013",
                    "snippet": "毕业于验收院校独立学院",
                }
            ],
        }
    ]
    fixture.update(featuredFeatures=[], dimensions=[], strengths=[], risks=[])
    page.route(
        f"**/v1/talents/{portrait['talentId']}/profile", mock_profile(fixture), times=1
    )
    drawer = open_profile(page, fixture)
    expect(drawer.locator("blockquote, .source-record")).to_have_count(0)
    company = drawer.locator('[data-facet="employer"]')
    expect(company).to_have_count(1)
    for field in ("验收上市企业", "2024", "《财富》中国企业榜单", "28"):
        expect(company).to_contain_text(field)
    expect(drawer.locator('[data-facet="education"]')).to_have_count(0)
    assert (
        sum(
            c.lower().count("excel")
            for c in drawer.locator('[data-facet="skill"]').all_text_contents()
        )
        == 1
    )
    tab(drawer, "来源与证据").click()
    search = drawer.get_by_role("searchbox", name="查找来源与证据")
    search.fill("浏览器核对同一行")
    records = drawer.locator("details.source-record")
    expect(records).to_have_count(1)
    record = records.first
    record.locator("summary").press("Enter")
    for snippet in (first["snippet"], second["snippet"]):
        expect(record.get_by_text(snippet, exact=True)).to_have_count(1)
    expect(
        record.locator(
            f'a[href="/resumes?id={first["resumeId"]}&fromTalent={portrait["talentId"]}"]'
        ).first
    ).to_be_visible()
    categories = drawer.get_by_label("筛选证据类别")
    search.fill("验收上市企业")
    expect(records).to_have_count(1)
    record.locator("summary").press("Enter")
    expect(record.get_by_role("link", name=re.compile("财富"))).to_have_attribute(
        "href", "https://www.fortunechina.com/fixture"
    )
    search.fill("过往企业")
    categories.select_option("historical")
    expect(records).to_have_count(1)
    categories.select_option("education")
    expect(records).to_have_count(0)
    search.fill("验收院校独立学院")
    expect(records).to_have_count(1)


def verify_job_fit(page, profiles):
    portrait, _ = sample_for(
        profiles,
        "skill_declared",
        lambda i: i["label"].lower() == "excel" and "熟练" in i["value"],
    )
    drawer = open_profile(page, portrait)
    panel = drawer.locator("[data-job-fit]")
    trigger = panel.get_by_role("button", name="对照岗位要求")
    trigger.press("Enter")
    title = panel.get_by_label("岗位名称")
    expect(title).to_be_focused()
    submit = panel.get_by_role("button", name="开始对照")
    expect(submit).to_be_disabled()
    title.fill("表格与沟通岗位")
    required = panel.get_by_label("必要条件")
    required.fill("熟练Excel\n精通Excel\n熟练Excel")
    panel.get_by_label("优先条件").fill("Excel 或 SQL")
    submit.click()
    result = panel.locator("[data-fit-result]")
    expect(result.get_by_role("heading")).to_be_focused()
    for state, text, priority in (
        ("supported", "熟练Excel", "必要"),
        ("gap", "精通Excel", "必要"),
        ("unknown", "Excel 或 SQL", "优先"),
    ):
        row = result.locator(f'[data-fit-state="{state}"]')
        expect(row).to_have_count(1)
        expect(row).to_contain_text(text)
        expect(row).to_contain_text(priority)
    expect(required).not_to_be_visible()
    panel.get_by_role("button", name="修改岗位要求").click()
    expect(required).to_have_value("熟练Excel\n精通Excel\n熟练Excel")
    expect(result).to_have_count(0)
    required.fill("普通话二级甲等")
    expect(result).to_have_count(0)
    catalog = panel.get_by_role("button", name="招聘中岗位")
    catalog.click()
    options_url = f"**/v1/talents/{portrait['talentId']}/profile/job-options*"
    options = response_data(
        page.request, f"/v1/talents/{portrait['talentId']}/profile/job-options"
    )
    if not options:
        expect(
            panel.get_by_text("当前没有已确认的招聘中岗位。", exact=False)
        ).to_be_visible()
    else:
        expect(panel.get_by_label("选择岗位")).to_be_visible()

    # Simulate a confirmed job locally. No job is created or compared in the real database.
    option = {
        "id": "92001",
        "title": "隔离验收岗位",
        "version": 7,
        "company": "验收企业",
    }
    page.route(options_url, mock_profile([option]))
    panel.get_by_label("查找招聘中岗位").fill("隔离验收")
    panel.get_by_label("选择岗位").select_option(option["id"])
    url = f"**/v1/talents/{portrait['talentId']}/profile/job-comparison"
    payloads = []

    def comparison(route):
        payloads.append(route.request.post_data_json)
        mock_profile(
            {
                "title": option["title"],
                "jobVersion": 7,
                "profileVersion": portrait["profileVersion"],
                "results": [
                    {
                        "requirement": "熟练Excel",
                        "required": True,
                        "state": "supported",
                        "observation": "简历披露 Excel 熟练",
                    }
                ],
            }
        )(route)

    page.route(url, comparison, times=1)
    submit.click()
    expect(result).to_contain_text("第 7 版")
    expect(result.locator('[data-fit-state="supported"]')).to_contain_text("必要")
    assert payloads == [
        {
            "kind": "catalog",
            "jobId": "92001",
            "jobVersion": 7,
            "expectedProfileVersion": portrait["profileVersion"],
        }
    ]
    panel.get_by_role("button", name="修改岗位要求").click()
    page.route(
        url, lambda route: envelope(route, 409, "岗位版本已更新", 40901), times=1
    )
    submit.click()
    expect(panel.get_by_role("alert")).to_contain_text("岗位版本已更新")
    expect(result).to_have_count(0)
    expect(submit).to_be_disabled()
    page.unroute(options_url)
    panel.get_by_role("button", name="收起岗位对照").click()
    expect(trigger).to_be_focused()
    assert body_fits(page)


def verify_empty_and_legacy(page, profiles):
    empty = next(
        (p for p in profiles if not any(g["items"] for g in p["featureGroups"])), None
    )
    if empty:
        drawer = open_profile(page, empty)
        expect(drawer.locator("[data-facet], .direction-name")).to_have_count(0)
    portrait, _ = sample_for(profiles, "skill_practice")
    legacy = {
        k: v
        for k, v in portrait.items()
        if k not in {"featureGroups", "featuredFeatures"}
    }
    page.route(
        f"**/v1/talents/{portrait['talentId']}/profile", mock_profile(legacy), times=1
    )
    drawer = open_profile(page, portrait)
    expect(drawer.locator("blockquote")).to_have_count(0)
    tab(drawer, "来源与证据").click()
    expect(drawer.locator("details.source-record").first).to_be_visible()


def verify_examples(page):
    requests = []
    page.on("request", lambda req: requests.append(urlsplit(req.url).path))
    page.goto("/talents?view=examples", wait_until="networkidle")
    page.get_by_role("button", name="详情", exact=True).first.click()
    drawer = page.get_by_role("dialog")
    expect(drawer.get_by_role("button", name="完整档案", exact=True)).to_be_visible()
    drawer.get_by_role("button", name="人才画像", exact=True).click()
    expect(drawer.get_by_role("heading", name="汇总技能")).to_be_visible()
    assert not any(path.startswith("/v1/talents") for path in requests)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--url", default="http://localhost:5173")
    parser.add_argument("--channel", default="chrome")
    parser.add_argument("--api-only", action="store_true")
    args = parser.parse_args()
    if urlsplit(args.url).hostname not in {"localhost", "127.0.0.1", "::1"}:
        parser.error("Use a local workspace")
    with sync_playwright() as driver:
        request = driver.request.new_context(base_url=args.url)
        profiles = verify_published(request)
        request.dispose()
        if args.api_only:
            return
        browser = driver.chromium.launch(channel=args.channel)
        try:
            for width, height in ((1440, 900), (390, 844)):
                page = browser.new_page(
                    base_url=args.url, viewport={"width": width, "height": height}
                )
                errors = browser_errors(page)
                try:
                    portrait = max(profiles, key=lambda p: len(p["featuredFeatures"]))
                    drawer = open_profile(page, portrait)
                    verify_navigation(drawer, page, width)
                    verify_real_facts(page, profiles)
                    verify_single_source(page, profiles)
                    verify_empty_and_legacy(page, profiles)
                    verify_job_fit(page, profiles)
                    verify_examples(page)
                    assert not errors, f"{len(errors)} uncaught browser errors"
                    print(f"{width} × {height} passed")
                finally:
                    page.close()
        finally:
            browser.close()


if __name__ == "__main__":
    main()
