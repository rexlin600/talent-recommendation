"""Read-only acceptance for published talent features and the chapter directory.

Run against a local workspace with published portraits that include the new features.
Use --api-only to check the public data before starting browser acceptance.
"""

import argparse
import re
from collections import Counter
from urllib.parse import urlsplit

from playwright.sync_api import expect, sync_playwright
from verify_talent_portrait import (
    body_fits,
    browser_errors,
    mock_profile,
    response_data,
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
CHAPTERS = {
    "overview": "画像概览",
    "education": "教育背景",
    "career": "行业与岗位",
    "skill": "技能与方法",
    "language": "语言与资质",
    "experience": "管理与经历",
    "intent": "求职意向",
    "findings": "待核实与来源",
    "coverage": "七维证据覆盖",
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


def verify_navigation(drawer, page, width):
    nav = drawer.get_by_role("navigation", name="人才画像目录", exact=True)
    expect(nav).to_be_visible()
    buttons = nav.locator("button[data-target]")
    assert buttons.evaluate_all(
        "buttons => buttons.map(b => b.dataset.target)"
    ) == list(CHAPTERS)
    box = nav.bounding_box()
    first = drawer.locator('[data-portrait-section="overview"]').bounding_box()
    assert box and first
    if width >= 1024:
        assert first["x"] + first["width"] <= box["x"] + 2, (
            "Desktop chapters need the right-side directory"
        )
    for key, label in CHAPTERS.items():
        button = nav.locator(f'button[data-target="{key}"]')
        button.focus()
        button.press("Enter")
        expect(button).to_have_attribute("aria-current", "location")
        expect(nav.locator('[aria-current="location"]')).to_have_count(1)
        if width < 600:
            assert button.evaluate("""b => {
                const r = b.getBoundingClientRect(), n = b.closest('nav').getBoundingClientRect();
                return r.left >= n.left - 1 && r.right <= n.right + 1;
            }"""), "Active narrow-screen chapter is outside the scrollable directory"
        chapter = drawer.locator(f'[data-portrait-section="{key}"]')
        heading = chapter.get_by_role("heading", name=label, exact=True).first
        expect(heading).to_be_focused()
        assert heading.evaluate("""h => {
            const r = h.getBoundingClientRect(), b = h.closest('.drawer-body').getBoundingClientRect();
            return r.top >= b.top - 1 && r.bottom <= b.bottom + 1
        }"""), "Directory selected an off-screen heading"
    scroll = drawer.locator(".drawer-body")
    scroll.evaluate("e => e.scrollTop = 0")
    expect(nav.locator('button[data-target="overview"]')).to_have_attribute(
        "aria-current", "location"
    )
    scroll.evaluate("e => e.scrollTop = e.scrollHeight")
    expect(nav.locator('button[data-target="coverage"]')).to_have_attribute(
        "aria-current", "location"
    )
    assert body_fits(page)


def open_profile(page, portrait):
    page.goto(f"/talents?id={portrait['talentId']}", wait_until="networkidle")
    drawer = page.get_by_role("dialog")
    expect(drawer.get_by_role("navigation", name="人才画像目录")).to_be_visible()
    return drawer


def verify_real_facts(page, profiles):
    cases = {
        "985 attribute": (
            "education",
            "school_directory",
            lambda i: "985" in i["value"],
        ),
        "industry": ("career", "project_context", lambda i: bool(i["catalogRefs"])),
        "language grade": (
            "language",
            "language_record",
            lambda i: "二级甲等" in i["value"],
        ),
        "English exam": (
            "language",
            "exam_certificate",
            lambda i: "英语四级" in i["label"] or "CET-4" in i["label"],
        ),
        "management": ("experience", "people_management", lambda i: True),
        "disclosed skill": (
            "skill",
            "skill_declared",
            lambda i: i["label"].casefold() == "excel" and "熟练" in i["value"],
        ),
        "unknown skill grade": (
            "skill",
            "skill_declared",
            lambda i: not any(f["key"] == "level" for f in i["fields"]),
        ),
    }
    for name, (chapter, basis, accepts) in cases.items():
        match = next(
            (
                (p, i)
                for p in profiles
                for g in p["featureGroups"]
                for i in g["items"]
                if i["basis"] == basis and accepts(i)
            ),
            None,
        )
        assert match is not None, f"Missing local sample for {name}"
        portrait, item = match
        drawer = open_profile(page, portrait)
        drawer.get_by_role("navigation", name="人才画像目录").locator(
            f'button[data-target="{chapter}"]'
        ).click()
        group = drawer.locator(
            f'[data-portrait-section="{chapter}"] [data-group="{item["groupKey"]}"]'
        )
        more = group.get_by_role("button", name=re.compile(r"查看全部 \d+ 项"))
        if more.count():
            more.click()
        entries = group.locator("article").filter(
            has=page.locator(".fact-identity strong").filter(
                has_text=re.compile("^" + re.escape(item["label"]))
            )
        )
        entry = next(
            (
                article
                for article in entries.all()
                if item["value"] in article.inner_text()
            ),
            None,
        )
        assert entry is not None, f"Published {name} was missing from its chapter"
        proof = entry.locator("details.feature-evidence")
        proof.locator("summary").press("Enter")
        expect(proof.get_by_role("blockquote").first).to_have_text(
            item["evidence"][0]["snippet"]
        )
        if item["catalogRefs"]:
            expect(proof.get_by_role("list", name="知识库依据")).to_contain_text(
                item["catalogRefs"][0]["label"]
            )
        expect(
            proof.get_by_role(
                "link", name=f"简历 #{item['evidence'][0]['resumeId']}"
            ).first
        ).to_be_visible()


def verify_sample_states(page, portrait):
    path = f"/v1/talents/{portrait['talentId']}/profile"
    groups = {g["key"]: {**g, "items": []} for g in portrait["featureGroups"]}

    def fact(key, basis, label, value, table, fields=(), refs=()):
        ref = {
            "resumeId": portrait["primaryResumeId"],
            "revision": 1,
            "sourceType": table,
            "recordId": "9001",
            "snippet": f"浏览器合成样例，{label}：{value}。",
        }
        item = {
            "groupKey": key,
            "basis": basis,
            "label": label,
            "value": value,
            "historical": False,
            "fields": list(fields),
            "catalogRefs": list(refs),
            "evidence": [ref],
        }
        groups[key]["items"].append(item)
        return item

    field = {"key": "level", "label": "披露的熟练度", "value": "熟练"}
    skill = fact(
        "skill", "skill_declared", "Excel", "熟练", "resume_skill", fields=[field]
    )
    school = fact(
        "education",
        "school_directory",
        "测试院校甲",
        "985 工程",
        "resume_education",
        refs=[{"catalog": "school", "reference": "SYNTHETIC", "label": "测试院校甲"}],
    )
    fact(
        "education",
        "education_record",
        "测试院校甲独立学院",
        "本科",
        "resume_education",
    )
    fact("language", "exam_certificate", "CET-4", "大学英语四级", "resume_certificate")
    fact(
        "management",
        "team_context",
        "项目团队",
        "项目团队共有 12 人",
        "resume_project_experience",
    )
    fixture = {
        **portrait,
        "featureGroups": list(groups.values()),
        "featuredFeatures": [school, skill],
        "strengths": [],
        "risks": [],
        "summaryText": None,
    }
    page.route("**" + path, mock_profile(fixture), times=1)
    drawer = open_profile(page, portrait)
    for chapter, words in (
        ("education", ("985 工程", "测试院校甲独立学院")),
        ("skill", ("Excel", "熟练")),
        ("language", ("CET-4",)),
        ("experience", ("项目团队共有 12 人",)),
    ):
        region = drawer.locator(f'[data-portrait-section="{chapter}"]')
        for word in words:
            expect(region).to_contain_text(word)
    management = drawer.locator('[data-portrait-section="experience"]')
    ordinary_school = drawer.locator('[data-group="education"] article').filter(
        has=page.get_by_text("测试院校甲独立学院", exact=True)
    )
    expect(ordinary_school).not_to_contain_text("985")
    assert (
        "直属下属" not in management.inner_text()
        and "管理 12 人" not in management.inner_text()
    )
    evidence = drawer.locator('[data-portrait-section="skill"] details').first
    evidence.locator("summary").press("Enter")
    expect(evidence).to_contain_text(skill["evidence"][0]["snippet"])
    expect(
        evidence.get_by_role("link", name=f"简历 #{portrait['primaryResumeId']}").first
    ).to_be_visible()

    legacy = {
        k: v
        for k, v in portrait.items()
        if k not in {"featuredFeatures", "featureGroups"}
    }
    page.route("**" + path, mock_profile(legacy), times=1)
    fallback = open_profile(page, portrait)
    expect(fallback.get_by_role("heading", name="七维证据覆盖").first).to_be_visible()
    expect(fallback.get_by_text("测试院校甲独立学院", exact=True)).to_have_count(0)
    original = next(d["items"][0] for d in portrait["dimensions"] if d["items"])
    expect(
        fallback.locator(".legacy-record").filter(has_text=original["label"]).first
    ).to_be_visible()


def verify_empty_profile(page, profiles):
    empty = next(
        (p for p in profiles if not any(g["items"] for g in p["featureGroups"])), None
    )
    if empty is None:
        return
    drawer = open_profile(page, empty)
    expect(drawer.locator("[data-topic]")).to_have_count(0)
    expect(drawer.locator("[data-group] .feature-row")).to_have_count(0)
    expect(drawer.locator('[data-portrait-section="education"]')).to_contain_text(
        "暂无"
    )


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
                    verify_empty_profile(page, profiles)
                    verify_sample_states(page, portrait)
                    verify_examples(page)
                    assert not errors, f"{len(errors)} uncaught browser errors"
                    print(f"{width} × {height} passed")
                finally:
                    page.close()
        finally:
            browser.close()


if __name__ == "__main__":
    main()
