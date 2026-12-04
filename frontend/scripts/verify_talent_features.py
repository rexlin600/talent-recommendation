"""Read-only acceptance for published talent features and portrait chapters.

Run against a local workspace with published portraits that include the new features.
Use --api-only to check the public data before starting browser acceptance.
"""

import argparse
from collections import Counter
from copy import deepcopy
from urllib.parse import parse_qs, urlsplit

from playwright.sync_api import expect, sync_playwright
from verify_talent_portrait import (
    body_fits,
    browser_errors,
    expect_portrait_chapters,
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
    expect_portrait_chapters(drawer, portrait)
    return drawer


def verify_career_records(page, portrait):
    data = deepcopy(portrait)
    rid = data["primaryResumeId"]

    def item(source, label, record, fields, *, historical=False):
        proof = {
            "resumeId": rid,
            "recordId": str(record),
            "revision": 1,
            "sourceType": source,
            "snippet": "内部证据占位符",
        }
        return {
            "label": label,
            "detail": "",
            "historical": historical,
            "evidence": [proof],
            "fields": [
                {"key": key, "label": key, "value": value}
                for key, value in fields.items()
            ],
        }

    def dimension(key, rows):
        return {
            "key": key,
            "label": key,
            "score": 2,
            "basis": "浏览器验收",
            "items": rows,
        }

    work = item(
        "resume_work_experience",
        "交付工程师",
        1,
        {
            "company_name": "合成交付企业",
            "position_title": "交付工程师",
            "role_name": "班组长",
            "responsibilities": "核对每日交付清单。",
            "work_content": "编制交付报告。",
            "work_achievements": "交付时间缩短两天。",
            "period": "2024-03 — 至今",
        },
    )
    old_work = item(
        "resume_work_experience",
        "历史单位",
        2,
        {
            "company_name": "历史单位",
            "period": "2020 — 至今",
        },
        historical=True,
    )
    project = item(
        "resume_project_experience",
        "合成迁移项目",
        3,
        {
            "project_name": "合成迁移项目",
            "role_name": "迁移负责人",
            "company_name": "合成客户企业",
            "parent_company_name": "合成交付企业",
            "period": "2023-01-08 — 2023-07",
            "responsibilities": "协调迁移期间排期。",
            "project_content": "迁移交易报表。",
            "project_achievements": "验收通过。",
        },
    )
    education = item(
        "resume_education",
        "合成院校",
        4,
        {
            "school_name": "合成院校",
            "major_name": "计算机科学与技术",
            "degree_name": "工学学士",
            "period": "2016 — 2020",
            "coursework": "数据工程",
            "activity_description": "组织编程活动。",
        },
    )
    skill = item("resume_skill", "Python", 5, {"skill_name": "Python", "kind": "技能"})
    skill["disclosedLevelText"] = "熟练"
    certificate = item(
        "resume_certificate", "CET-4", 6,
        {"certificate_name": "CET-4", "kind": "证书", "valid_until": "2030-12-31"},
    )
    driver_license = {
        "family": "driver_license", "licenseClasses": ["C1"], "name": "机动车驾驶证",
        "validityStatus": "unknown", "possessionStatus": "reported", "verificationStatus": "unverified",
        "source": {**certificate["evidence"][0], "sourceType": "resume_self_evaluation"},
    }
    data["occupationalFacts"] = {
        "experiences": [], "industryDurations": [], "jobIntentOptions": [],
        "credentials": [
            {
                "family": "other", "licenseClasses": [], "name": "CET-4",
                "validUntil": "2030-12-31", "validityStatus": "valid",
                "possessionStatus": "reported", "verificationStatus": "unverified",
                "source": certificate["evidence"][0],
            },
            driver_license,
            {**driver_license, "source": {**driver_license["source"], "sourceType": "resume_work_experience"}},
        ],
    }
    data["dimensions"] = [
        dimension("experience", [old_work, work, project]),
        dimension("education", [education]),
        dimension("skill_method", [skill]),
        dimension("credential_language", [certificate]),
    ]
    titles = ["工作优势 " + str(index + 1) for index in range(7)]
    data["strengths"] = [
        {
            "code": "SUMMARY_STRENGTH",
            "title": title,
            "detail": "独立改进交付流程。",
            "evidence": work["evidence"],
        }
        for title in titles
    ]
    school_attributes = [
        {"kind": "school_level", "label": "本科"},
        {"kind": "school_985", "label": "985"},
        {"kind": "qs_rank", "label": "QS50", "detail": "2027 年 · 第 13 名"},
    ]
    education["attributes"] = school_attributes
    data["educationSummary"] = {
        "school": "合成院校", "major": "计算机科学与技术", "attributes": school_attributes,
    }
    full_time = {"kind": "employment_type", "label": "全职"}
    work["attributes"] = [full_time]
    data["latestEmploymentAttributes"] = [full_time]
    data["avgTenureMonths"] = 11.9
    data["jobChangeCount"] = 4
    data["tags"] = [
        {
            "tagType": 2,
            "category": "岗位",
            "name": "交付负责人",
            "evidence": work["evidence"],
        },
        {
            "tagType": 20,
            "category": "岗位实践",
            "name": "配置联调",
            "evidence": work["evidence"],
        },
        {
            "tagType": 17,
            "category": "用工形式",
            "name": "全职",
            "conceptCode": None,
            "evidence": work["evidence"],
            "attributes": [full_time],
        },
        {
            "tagType": 8,
            "category": "院校",
            "name": "合成院校",
            "conceptCode": None,
            "evidence": education["evidence"],
        },
        {
            "tagType": 10,
            "category": "企业",
            "name": "合成交付企业",
            "conceptCode": None,
            "evidence": work["evidence"],
        }
    ]
    data["featureGroups"] = []
    data["featuredFeatures"] = []
    page.route(f"**/v1/talents/{data['talentId']}/profile", mock_profile(data), times=1)
    drawer = open_profile(page, data)
    for kind, cases in (
        (
            "work",
            [
                "合成交付企业",
                "2024-03 — 至今",
                "2020 起（当时在职）",
                "交付工程师",
                "班组长",
                "核对每日交付清单。",
                "编制交付报告。",
                "交付时间缩短两天。",
            ],
        ),
        (
            "project",
            [
                "合成迁移项目",
                "迁移负责人",
                "合成客户企业",
                "合成交付企业",
                "2023-01-08 — 2023-07",
                "协调迁移期间排期。",
                "迁移交易报表。",
                "验收通过。",
            ],
        ),
        (
            "education",
            [
                "合成院校",
                "2016 — 2020",
                "计算机科学与技术",
                "工学学士",
                "数据工程",
                "组织编程活动。",
            ],
        ),
    ):
        history = drawer.locator(f'[data-experience-kind="{kind}"]')
        for text in cases:
            expect(history.get_by_text(text, exact=True)).to_be_visible()
    strengths = drawer.get_by_role("region", name="个人优势", exact=True)
    bullets = strengths.get_by_role("list")
    items = bullets.get_by_role("listitem")
    expect(items).to_have_text(titles[:5])
    assert bullets.evaluate("node => getComputedStyle(node).listStyleType") == "disc"
    expand = strengths.get_by_role("button", name="展开其余 2 条优势", exact=True)
    expect(expand).to_have_attribute("aria-expanded", "false")
    expand.click()
    expect(items).to_have_text(titles)
    collapse = strengths.get_by_role("button", name="收起其他优势", exact=True)
    expect(collapse).to_have_attribute("aria-expanded", "true")
    collapse.click()
    expect(items).to_have_text(titles[:5])
    expect(drawer.get_by_text("独立改进交付流程。", exact=True)).to_have_count(0)
    qualifications = drawer.get_by_role("region", name="技能与资质", exact=True)
    expect(qualifications.get_by_role("heading", level=4)).to_have_text(["专业技能", "证书 / 成果", "工具", "语言", "奖项"])
    pills = qualifications.locator(".credential-pill")
    expect(pills).to_have_count(3)
    expect(pills.locator(".credential-title")).to_have_text(["Python", "CET-4", "机动车驾驶证·准驾 C1"])
    expect(pills.locator(".credential-separator")).to_have_text(["/", "/", "/"])
    expect(pills.locator(".credential-value")).to_have_text(["熟练度 熟练", "有效期 2030-12-31", "有效期 未知"])
    basics = drawer.get_by_role("region", name="基本信息", exact=True)
    education_line = basics.locator(".education-facts")
    expect(education_line.get_by_text("合成院校/计算机科学与技术", exact=True)).to_be_visible()
    for attribute in school_attributes:
        pill = f'.portrait-attribute[data-kind="{attribute["kind"]}"]'
        expect(education_line.locator(pill)).to_contain_text(attribute["label"])
        expect(drawer.locator('[data-experience-kind="education"]').locator(pill)).to_contain_text(attribute["label"])
    expect(education_line.locator('[data-kind="qs_rank"]')).to_have_attribute("title", "2027 年 · 第 13 名")
    expect(basics.locator(".recent-employment").get_by_text("全职", exact=True)).to_be_visible()
    metrics = basics.locator(".career-metrics .metric-warning")
    expect(metrics).to_have_count(2)
    assert metrics.evaluate_all("""nodes => nodes.every(node => {
        const probe = document.createElement('span');
        probe.style.color = 'var(--candidate-red)';
        node.append(probe);
        const red = getComputedStyle(probe).color;
        probe.remove();
        return getComputedStyle(node).color === red;
    })"""), "Both short tenure and frequent job changes should use red text."
    tags = drawer.get_by_role("region", name="岗位画像标签", exact=True)
    expect(tags.get_by_text("交付负责人", exact=True)).to_be_visible()
    expect(tags.get_by_text("岗位实践", exact=True)).to_be_visible()
    expect(tags.get_by_text("配置联调", exact=True)).to_be_visible()
    expect(tags.get_by_text("全职", exact=True)).to_be_visible()
    expect(tags.get_by_text("合成院校", exact=True)).to_have_count(0)
    expect(tags.get_by_text("合成交付企业", exact=True)).to_have_count(0)
    expect(tags.get_by_role("link")).to_have_count(0)
    expect(drawer.get_by_text("内部证据占位符")).to_have_count(0)
    expect(drawer.get_by_role("heading", name="岗位要求对照")).to_have_count(0)
    assert body_fits(page)


def verify_mapping_review(page, portrait):
    drawer = open_profile(page, portrait)
    basic = drawer.get_by_role("region", name="基本信息", exact=True)
    review = basic.locator(".resume-mapping-summary").get_by_role(
        "link", name="查看词条审核", exact=True
    )
    review.click()
    page.wait_for_url("**/knowledge/mappings?**")
    assert parse_qs(urlsplit(page.url).query) == {
        "resumeId": [portrait["primaryResumeId"]], "status": ["pending"],
    }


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
                    expect(
                        drawer.get_by_role("heading", name="工作经历", exact=True)
                    ).to_be_visible()
                    verify_career_records(page, portrait)
                    verify_mapping_review(page, portrait)
                    verify_examples(page)
                    assert not errors, f"{len(errors)} uncaught browser errors"
                    print(f"{width} × {height} passed")
                finally:
                    page.close()
        finally:
            browser.close()


if __name__ == "__main__":
    main()
