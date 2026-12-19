"""Exercise live paging and feedback against a local frontend with synthetic API responses."""

import unittest
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from threading import Thread
from urllib.parse import urlsplit

from playwright.sync_api import expect, sync_playwright


def verify_drawers(page, row, hard, reasons, toggle):
    url = page.url
    job = page.get_by_role("dialog", name="岗位详情")
    talent = page.get_by_role("dialog", name="人才档案")
    resume = page.get_by_role("dialog", name="简历详情")
    page.get_by_role("link", name="查看岗位画像").click()
    expect(job.get_by_role("button", name="岗位画像")).to_have_attribute(
        "aria-pressed", "true"
    )
    expect(job.locator(".job-portrait")).to_contain_text("至少两年工作经验")
    expect(job.get_by_role("link", name="查看人才推荐")).to_have_count(0)
    job.get_by_role("button", name="关闭面板").click()
    hard.get_by_role("link", name="至少两年工作经验").click()
    expect(job.locator(".linked-condition [data-requirement-id='123']")).to_be_focused()
    page.keyboard.press("Escape")
    expect(job).to_be_visible()
    job.get_by_role("button", name="关闭面板").click()
    expect(job).to_have_count(0)

    toggle.click()
    name = row.get_by_role("link", name="合成人才 1", exact=True)
    name.evaluate("el => el.scrollIntoView({block: 'center'})")
    offset = page.evaluate("window.scrollY")
    name.click()
    expect(talent.get_by_role("button", name="人才档案", exact=True)).to_have_attribute(
        "aria-pressed", "true"
    )
    talent.get_by_role("button", name="关联简历").click()
    talent.get_by_role("link", name="查看主简历").click()
    expect(resume).to_contain_text("合成简历.pdf")
    expect(page.locator("dialog.record-drawer[open]")).to_have_count(2)
    page.keyboard.press("Escape")
    expect(resume).to_be_visible()
    resume.get_by_role("button", name="关闭面板").click()
    expect(resume).to_have_count(0)
    expect(talent.get_by_role("button", name="关联简历")).to_have_attribute(
        "aria-pressed", "true"
    )
    expect(talent.get_by_role("button", name="岗位对照")).to_have_count(0)
    expect(page).to_have_url(url)
    page.keyboard.press("Escape")
    expect(talent).to_be_visible()
    talent.get_by_role("button", name="关闭面板").click()
    expect(name).to_be_focused()
    assert page.evaluate("window.scrollY") == offset
    reasons.get_by_role("link").first.click()
    expect(resume).to_contain_text("合成简历.pdf")
    resume.get_by_role("button", name="关闭面板").click()
    expect(page).to_have_url(url)
    expect(page.get_by_label("工作内容相似", exact=True)).to_be_checked()
    expect(toggle).to_have_attribute("aria-expanded", "true")
    toggle.click()


def verify(page, origin):
    projects = [
        {"id": job, "title": title, "ready": True, "status": 2, "latestWindowId": "999"}
        for job, title in [("71", "合成销售岗位"), ("72", "合成财务岗位")]
    ]
    duty = "开拓零售客户"
    proof = {
        "sourceTable": "job_duty",
        "sourceId": "7",
        "field": "duty_text",
        "lineNo": 4,
        "quote": "岗位职责：开拓零售客户",
    }
    target = {
        "positions": [],
        "industries": [],
        "workContent": [{"label": duty, "evidence": proof}],
    }
    source = {
        "sourceType": "resume_work_experience",
        "recordId": "24",
        "resumeId": "18",
        "revision": 2,
        "snippet": "任职期间独立开拓了十二家零售客户",
    }
    position = {
        "relevanceGrade": "A",
        "dimension": "position",
        "relation": "role_family",
        "target": "销售",
        "matched": "渠道销售",
        "evidence": source,
    }
    work = {
        "dimension": "work_content",
        "relation": "experience",
        "target": duty,
        "matched": "客户开发",
        "evidence": source,
        "experienceLabel": "渠道销售",
        "additionalMatches": [
            {
                "target": "续约维护",
                "matched": "客户续约",
                "evidence": {**source, "snippet": "协助门店完成长期客户续约"},
            }
        ],
    }
    preferred = {
        "requirement": "渠道谈判",
        "required": False,
        "state": "supported",
        "tier": "preferred",
        "use": "ranking",
        "useRank": True,
        "priority": 2,
        "observation": "有谈判经历",
        "evidence": [{**source, "snippet": "负责渠道合同的谈判与续签"}],
    }
    missing = {
        **preferred,
        "requirement": "独立带队",
        "state": "unknown",
        "evidence": [],
    }
    candidates = [str(i) for i in range(1, 22)]
    hard_source = {
        **proof,
        "sourceTable": "job_qualification",
        "field": "qualification_text",
        "quote": "任职资格：至少两年工作经验",
    }
    supported_hard = {
        "requirementId": "123",
        "requirement": "至少两年工作经验",
        "required": True,
        "tier": "hard",
        "use": "qualification",
        "useRank": False,
        "jobEvidence": [hard_source],
        "state": "supported",
        "evidence": [
            {
                **source,
                "snippet": "2020 年 1 月至 2023 年 1 月，负责开拓、维护零售渠道。",
            }
        ],
        "observation": "任职时间及渠道工作内容已核对。",
    }
    age_limit = {
        "requirementId": "518",
        "requirement": "年龄要求 18–35岁",
        "facetCode": "BASIC.AGE",
        "required": True,
        "tier": "hard",
        "use": "qualification",
        "useRank": False,
        "allowUnknown": True,
        "state": "unknown",
        "evidence": [],
        "observation": "年龄信息未知",
    }
    known_age = {
        **age_limit,
        "state": "supported",
        "observation": "26岁，在要求范围内",
        "evidence": [{**source, "sourceType": "resume_basic", "snippet": "26岁"}],
    }
    gender_limit = {
        **age_limit,
        "requirementId": "519",
        "requirement": "性别要求 女",
        "facetCode": "BASIC.GENDER",
        "observation": "性别信息未知",
    }
    known_gender = {
        **gender_limit,
        "state": "supported",
        "observation": "已确认性别为女",
        "evidence": [{**source, "sourceType": "resume_basic", "snippet": "女"}],
    }
    residence = {
        **supported_hard,
        "requirementId": "520",
        "requirement": "Paris, France",
        "facetCode": "BASIC.LOCATION",
        "observation": "已确认现居地",
        "evidence": [
            {**source, "sourceType": "resume_basic", "snippet": "Paris, France"}
        ],
    }
    intent = {
        **residence,
        "facetCode": "INTENT.CITY",
        "observation": "期望城市为 Paris, France",
        "evidence": [
            {**source, "sourceType": "resume_intent", "snippet": "Paris, France"}
        ],
    }
    city = {
        **residence,
        "terms": [{**residence, "state": "unknown", "evidence": []}, intent],
        "observation": intent["observation"],
        "evidence": intent["evidence"],
    }
    hard_rules = [supported_hard, gender_limit, age_limit, city]
    degree = {
        "requirementId": "517",
        "label": "本科",
        "use": "ranking",
        "tier": "preferred",
        "evidence": [proof],
    }
    basic_fields = [
        {
            "kind": "gender",
            "entries": [
                {
                    "requirementId": "519",
                    "label": "性别要求 女",
                    "use": "qualification",
                    "tier": "hard",
                    "evidence": [proof],
                }
            ],
        },
        {"kind": "education", "entries": [degree]},
        {
            "kind": "age",
            "entries": [
                {
                    "requirementId": "518",
                    "label": "年龄要求 18–35岁",
                    "use": "qualification",
                    "tier": "hard",
                    "evidence": [proof],
                }
            ],
        },
        *[
            {
                "kind": kind,
                "entries": [
                    {
                        "requirementId": rule["requirementId"],
                        "label": rule["requirement"],
                        "use": "qualification",
                        "tier": "hard",
                        "evidence": [proof],
                    }
                ],
            }
            for kind, rule in [
                ("work_years", supported_hard),
                ("current_location", city),
            ]
        ],
    ]
    calls = []
    feedback = {}
    unexpected = []
    empty_funnel = None
    saved_version = indexed_version = "a" * 32

    def record_api(route):
        path = urlsplit(route.request.url).path.removeprefix("/v1/")
        person = path.split("/")[1]
        if path == "jobs/71":
            data = {
                "job": {**projects[0], "archiveConfirmed": True, "editToken": 1},
                "details": {},
            }
        elif path in ("job-portraits/71", "job-portraits/72"):
            data = {
                "state": 3,
                "changeToken": saved_version,
                "basicRequirements": basic_fields,
                "conditions": [
                    {
                        "kind": "work_years",
                        "id": "123",
                        "label": supported_hard["requirement"],
                        "requiredForRecommendation": True,
                        "use": "qualification",
                        "evidence": [],
                    }
                ],
            }
        elif path == "parsing/records/job/71/history":
            data = []
        elif path == f"talents/{person}":
            data = {
                "id": person,
                "state": 1,
                "name": f"合成人才 {person}",
                "primaryResumeId": "18" if person == "1" else None,
            }
        elif path == f"talents/{person}/resumes":
            data = []
        elif path == f"talent-portraits/{person}":
            data = {
                "state": 2,
                "profileVersion": 7,
                "dimensions": [],
                "strengths": [],
                "risks": [],
            }
        elif path == "resumes/18":
            data = {
                "id": "18",
                "talentId": "1",
                "name": "合成人才 1",
                "fileName": "合成简历.pdf",
                "status": 3,
                "revision": 2,
                "profile": {"basic": {"name": "合成人才 1"}},
            }
        else:
            unexpected.append(path)
            route.abort()
            return
        route.fulfill(json={"status": "ok", "data": data, "msg": ""})

    def api(route):
        path = urlsplit(route.request.url).path.removeprefix("/v1/recommendations/")
        if path == "desk-projects":
            data = {"list": projects, "total": 2, "pageNo": 1, "pageSize": 20}
        elif path in ("jobs/71/select", "jobs/72/select"):
            job = path.split("/")[1]
            body = route.request.post_data_json
            assert body["pageSize"] == 10 and route.request.method == "POST"
            calls.append((job, body["pageNo"]))
            mode = body.pop("mode")
            assert mode in ("auto", "recompute")
            if mode == "recompute":
                assert 8 <= len(body.pop("requestId")) <= 80
                assert "expectedPortraitToken" in body
            if "expectedPortraitToken" in body:
                assert body.pop("expectedPortraitToken") == saved_version
                if indexed_version != saved_version:
                    route.fulfill(
                        json={
                            "status": "ok",
                            "data": {
                                "project": next(p for p in projects if p["id"] == job),
                                "page": None,
                                "syncPending": True,
                                "portraitToken": indexed_version,
                            },
                        }
                    )
                    return
            assert set(body) == {"pageNo", "pageSize"}
            people = (
                candidates[:200]
                if job == "71"
                else candidates[: (empty_funnel or {}).get("qualifiedCount", 0)]
            )
            n = min(body["pageNo"], max(1, (len(people) + 9) // 10))
            items = [
                {
                    "talentId": t,
                    "matchId": t,
                    "displayName": f"合成人才 {t}",
                    "requirements": (
                        [*hard_rules, preferred, missing]
                        if t == "1"
                        else [supported_hard, known_gender, known_age, city]
                    ),
                    "preferredHits": [0, 1, 0] if t == "1" else [0, 0, 0],
                    "occupationalMatches": [position, work] if t == "1" else [position],
                    "reason": "有相关任职事实",
                    "feedback": feedback.get(t, []),
                    "position": (n - 1) * 10 + i + 1,
                }
                for i, t in enumerate(people[(n - 1) * 10 : n * 10])
            ]
            data = {
                "id": "88",
                "jobId": job,
                "title": "合成岗位",
                "items": items,
                "criteria": {
                    "hard": [item["requirement"] for item in hard_rules]
                    if job == "71"
                    else [],
                    "preferred": [
                        preferred["requirement"],
                        missing["requirement"],
                        "本科学历优先",
                    ],
                    "bonus": [],
                    "basicRequirements": basic_fields
                    if job == "71"
                    else [{"kind": f["kind"], "entries": []} for f in basic_fields],
                    "occupationalTarget": target,
                    "rules": (
                        [
                            {
                                "tier": "hard",
                                "requirementId": item["requirementId"],
                                "text": item["requirement"],
                            }
                            for item in hard_rules
                        ]
                        if job == "71"
                        else []
                    )
                    + [
                        {"tier": "preferred", "requirementId": item_id, "text": label}
                        for item_id, label in (
                            ("21", preferred["requirement"]),
                            ("22", missing["requirement"]),
                            ("517", "本科学历优先"),
                        )
                    ],
                },
                "total": len(people),
                "pageNo": n,
                "pageSize": 10,
                "size": 200,
                "archived": False,
                "hasEffectiveCriteria": True,
                "hasQualificationRules": job == "71",
            }
            if job == "71":
                data["funnel"] = {
                    "baseCount": len(candidates) + 38,
                    "hardPassCount": len(candidates) + 9,
                    "candidateCount": len(candidates) + 3,
                    "fallbackCount": 2,
                    "qualifiedCount": len(candidates),
                    "positionCount": len(candidates),
                    "elapsedMs": 123,
                    "hardRejected": 2,
                    "occupationRejected": 1,
                }
            elif empty_funnel is not None:
                data["funnel"] = empty_funnel
            if indexed_version == "b" * 32:
                data["criteria"]["preferred"].append("乳制品")
                data["criteria"]["rules"].append(
                    {"tier": "preferred", "text": "乳制品", "requirementId": "531"}
                )
            data = {
                "project": next(p for p in projects if p["id"] == job),
                "page": data,
                "portraitToken": indexed_version,
                "syncPending": False,
            }
        elif path.startswith("windows/88/candidates/") and path.endswith("/feedback"):
            person = path.split("/")[3]
            data = {
                **route.request.post_data_json,
                "id": str(1 + len(feedback.get(person, []))),
                "createdAt": "2026-12-11T11:00:00",
            }
            feedback.setdefault(person, []).append(data)
            if data["kind"] == "fit" and data["verdict"] == 1:
                candidates.remove(person)
        else:
            unexpected.append(path)
            route.abort()
            return
        route.fulfill(json={"status": "ok", "data": data, "msg": ""})

    page.on("pageerror", lambda error: unexpected.append(str(error)))
    page.route("**/v1/{jobs,job-portraits,talents,talent-portraits,resumes,parsing,operation-records}/**", record_api)
    page.route("**/v1/recommendations/**", api)
    page.goto(f"{origin}/recommendations?job=71")
    page.wait_for_load_state("networkidle")
    ranked = page.get_by_role("list", name="按推荐顺序排列的人才")
    rows = ranked.get_by_role("listitem")
    expect(rows).to_have_count(10)
    expect(rows.first.locator(".fit-grade")).to_have_text("经历对口")
    expect(page.get_by_label("推荐排序规则")).to_have_text(
        "经历相关度相同时，优先条件命中多的靠前"
    )
    toggle = page.get_by_role("button", name="推荐漏斗")
    funnel = page.get_by_role("region", name="本次推荐漏斗")
    expect(toggle).to_have_attribute("aria-expanded", "false")
    toggle.click()
    expect(toggle).to_have_attribute("aria-expanded", "true")
    chart = funnel.get_by_label("各阶段人数")
    stages = chart.locator(".people")
    expect(funnel.locator("svg polygon")).to_have_count(5)
    expect(chart.locator("dt")).to_have_text(
        ["初始人才池", "硬条件预筛后", "召回去重后", "通过资格核验", "最终推荐"]
    )
    expect(stages).to_have_text(["59 人", "30 人", "24 人", "21 人", "21 人"])
    expect(chart.locator(".loss")).to_have_text(["29", "6", "3"])
    expect(chart).to_contain_text("未召回 6 人")
    expect(chart).to_contain_text("本次未记录各项预筛人数")
    expect(chart).to_contain_text("本次没有按索引线索分组的数据")
    expect(funnel.get_by_role("button", name="召回与核验明细")).to_have_count(0)
    expect(funnel.get_by_role("table")).to_have_count(0)
    expect(funnel.get_by_role("button", name="分层耗时")).to_have_count(0)
    expect(funnel).not_to_contain_text("服务端用时")
    expect(chart).to_be_visible()
    toggle.click()
    expect(funnel).to_be_hidden()
    assert calls == [("71", 1)]
    criteria = page.get_by_role("region", name="岗位匹配条件")
    expect(criteria.locator(".criteria-line > strong")).to_have_text(
        ["硬性条件", "优先条件", "加分项"]
    )
    expect(
        page.locator(".candidate-panel details, .candidate-panel summary")
    ).to_have_count(0)
    hard = criteria.locator("[data-tier=hard]")
    expect(hard.locator("[data-kind=education] dd")).to_have_text("不限")
    expect(hard.locator("[data-kind=work_years] dd")).to_have_text(
        supported_hard["requirement"]
    )
    expect(hard.locator("[data-kind=gender] dd")).to_have_text("女")
    expect(hard.locator("[data-kind=age] dd")).to_have_text("18–35岁")
    expect(hard.locator("dt")).to_have_text(
        ["性别", "学历", "年龄", "工作年限", "期望城市 / 所在地"]
    )
    expect(hard.locator("[data-kind=current_location] dd")).to_have_text(
        city["requirement"]
    )
    expect(hard).not_to_contain_text("出差")
    expect(page.get_by_role("button", name="硬条件核验")).to_have_count(0)
    expect(hard.get_by_role("link", name=city["requirement"])).to_have_attribute(
        "href", "/jobs?id=71&tab=portrait&requirement=520"
    )
    expect(
        hard.get_by_role("link", name=supported_hard["requirement"])
    ).to_have_attribute("href", "/jobs?id=71&tab=portrait&requirement=123")
    pref = criteria.locator("[data-tier=preferred]")
    expect(pref.locator("[data-kind=education]")).to_have_count(1)
    expect(pref.get_by_text("本科学历优先")).to_have_count(0)
    expect(pref.get_by_label("相似职业经历")).to_contain_text(duty)
    expect(criteria.get_by_text(proof["quote"])).to_have_count(0)
    filter_work = page.get_by_label("工作内容相似", exact=True)
    filter_work.check()
    expect(rows).to_have_count(1)
    reasons = rows.first.get_by_role("region", name="推荐依据", exact=True)
    expect(reasons.locator("a.reason-pill[data-kind=work_content]")).to_contain_text(
        duty
    )
    expect(reasons.get_by_text(source["snippet"], exact=False).first).to_be_visible()
    expect(reasons).to_contain_text("协助门店完成长期客户续约")
    expect(reasons.get_by_role("link").first).to_have_attribute(
        "href", "/resumes?id=18&fromTalent=1"
    )
    expect(reasons.locator("[data-kind=preferred]")).to_contain_text("渠道谈判")
    expect(reasons).to_contain_text(preferred["evidence"][0]["snippet"])
    expect(reasons.get_by_text("独立带队")).to_have_count(0)
    expect(rows.first.locator(".condition-hits dd")).to_have_text(
        ["2 / 4", "性别、年龄未知", "1 / 3", "未设置"]
    )
    expect(reasons.locator(".city-fact")).to_have_text("期望城市符合")
    expect(reasons.locator(".met-conditions")).to_contain_text(
        supported_hard["requirement"]
    )
    expect(reasons.locator(".met-conditions")).not_to_contain_text(
        age_limit["requirement"]
    )
    expect(reasons.locator(".met-conditions")).not_to_contain_text(
        gender_limit["requirement"]
    )
    expect(rows.first.locator("[aria-expanded]")).to_have_count(0)
    expect(page.get_by_text("待核实")).to_have_count(0)
    search = page.get_by_label("搜索岗位", exact=True)
    search.fill("合成")
    search.press("Enter")
    expect(page.get_by_text("2 个结果")).to_be_visible()
    for width in (1280, 390):
        page.set_viewport_size({"width": width, "height": 844})
        verify_drawers(page, rows.first, hard, reasons, toggle)
    page.set_viewport_size({"width": 1280, "height": 720})
    expect(search).to_have_value("合成")
    expect(page.get_by_role("button", name="合成销售岗位")).to_have_attribute(
        "aria-pressed", "true"
    )
    expect(rows).to_have_count(1)
    assert calls == [("71", 1)]
    filter_work.uncheck()
    expect(rows).to_have_count(10)
    expect(rows.nth(1).locator(".condition-hits [data-tier=hard] dd")).to_have_text(
        "4 / 4"
    )

    def evaluate(row, verdict):
        row.get_by_role("button", name=verdict, exact=True).click()
        row.get_by_label("原因").fill("合成验收反馈")
        row.get_by_role("button", name="保存反馈").click()

    actions = rows.first.get_by_role("group", name="反馈评价")
    expect(actions.get_by_role("button")).to_have_text(["匹配", "不匹配"])
    actions.get_by_role("button", name="不匹配", exact=True).click()
    rows.first.get_by_label("评价结论").select_option("3")
    rows.first.get_by_label("原因").fill("合成历史反馈")
    rows.first.get_by_role("button", name="保存反馈").click()
    expect(rows.first.locator(".feedback-verdict")).to_contain_text("信息不足")
    evaluate(rows.first, "不匹配")
    expect(rows.first.locator(".feedback-verdict")).to_contain_text("不匹配")
    expect(rows.first.get_by_label("反馈记录")).to_contain_text("信息不足")
    expect(rows.first.locator("details, summary")).to_have_count(0)
    assert len(calls) == 1
    page.get_by_role("button", name="下一页人才").click()
    expect(rows.first.get_by_label("推荐顺序 11")).to_be_visible()
    expect(rows).to_have_count(10)
    page.get_by_role("button", name="下一页人才").click()
    expect(rows).to_have_count(1)
    expect(rows.first.get_by_label("推荐顺序 21")).to_be_visible()
    page.go_back()
    expect(rows).to_have_count(10)
    page.go_forward()
    expect(rows).to_have_count(1)
    evaluate(rows.first, "匹配")
    expect(rows).to_have_count(10)
    expect(page.locator(".candidate-count")).to_have_text("20 人")
    expect(page.get_by_text("待核实")).to_have_count(0)
    expect(page.get_by_role("navigation", name="推荐人才分页")).to_contain_text("第 2 / 2 页")
    page.get_by_role("button", name="上一页人才").click()
    expect(rows.first.get_by_text("最新人工评价")).to_be_visible()
    page.wait_for_load_state("networkidle")
    assert calls == [("71", n) for n in [1, 2, 3, 2, 3, 3, 1]]
    page.get_by_role("button", name="合成财务岗位").click()
    expect(page.get_by_text("暂无可推荐的人才")).to_be_visible()
    expect(hard.locator("[data-kind=expected_city]")).to_have_count(0)
    expect(hard.locator("[data-kind=current_location] dd")).to_have_text("不限")
    expect(hard).not_to_contain_text("出差")
    expect(toggle).to_have_count(0)
    expect(page.locator(".fit-grade")).to_have_count(0)
    expect(page.get_by_label("推荐排序规则")).to_have_count(0)
    expect(page.locator(".candidate-count")).to_have_text("0 人")
    page.get_by_role("button", name="合成销售岗位").click()
    expect(rows).to_have_count(10)
    page.clock.install()
    page.clock.fast_forward(20_000)
    page.wait_for_load_state("networkidle")
    assert calls[-2:] == [("72", 1), ("71", 1)] and len(calls) == 9
    # Bookmarks from the retired list should resolve to one live request and a usable page.
    page.goto(
        f"{origin}/recommendations?job=71&list=pending&pendingPage=99&candidatePage=22"
    )
    expect(rows).to_have_count(10)
    expect(page.get_by_text("待核实")).to_have_count(0)
    expect(page).to_have_url(f"{origin}/recommendations?job=71&candidatePage=2")
    assert len(calls) == 10 and calls[-1] == ("71", 20)
    # Another eligible candidate can fill the final slot only after a match is saved.
    candidates.extend(str(i) for i in range(22, 203))
    page.goto(f"{origin}/recommendations?job=71&candidatePage=20")
    expect(page.locator(".candidate-count")).to_have_text("200 人")
    expect(rows.last).to_contain_text("合成人才 201")
    toggle.click()
    expect(stages.nth(3)).to_have_text("201 人")
    expect(stages.nth(4)).to_have_text("200 人")
    expect(chart).to_contain_text("超出展示上限 1 人")
    expect(page.get_by_role("button", name="下一页人才")).to_be_disabled()
    compare = rows.last.get_by_role("link", name="合成人才 201")
    compare.scroll_into_view_if_needed()
    offset = page.evaluate("window.scrollY")
    assert offset > 0
    compare.click()
    archive = page.get_by_role("dialog", name="人才档案")
    expect(archive).to_contain_text("合成人才 201")
    expect(archive.get_by_role("button", name="岗位对照")).to_have_count(0)
    expect(page).to_have_url(f"{origin}/recommendations?job=71&candidatePage=20")
    archive.get_by_role("button", name="关闭面板").click()
    expect(compare).to_be_focused()
    assert page.evaluate("window.scrollY") == offset
    expect(toggle).to_have_attribute("aria-expanded", "true")
    evaluate(rows.last, "匹配")
    expect(rows.last).to_contain_text("合成人才 202")
    expect(rows.last.get_by_label("推荐顺序 200")).to_be_visible()
    expect(stages.nth(3)).to_have_text("200 人")
    expect(chart).not_to_contain_text("超出展示上限")
    expect(page.locator(".candidate-count")).to_have_text("200 人")
    assert calls[10:] == [("71", 20), ("71", 20)]
    empty_funnel = {
        "baseCount": 671,
        "hardPassCount": 188,
        "candidateCount": 50,
        "qualifiedCount": 0,
        "prefilterReasons": [
            {"label": "学历", "count": 220, "firstCount": 220},
            {"label": "年龄", "count": 128, "firstCount": 78},
            {"label": "工作年限", "count": 200, "firstCount": 95},
            {"label": "期望城市 / 所在地", "count": 265, "firstCount": 90},
            {"label": "性别", "count": 3, "firstCount": 0},
        ],
        "hardReasons": {"城市信息不足": 2},
        "hardRejected": 2,
        "occupationRejected": 48,
        "elapsedMs": 129,
        "fallbackCount": 0,
    }
    page.goto(f"{origin}/recommendations?job=72")
    toggle.click()
    expect(stages).to_have_text(["671 人", "188 人", "50 人", "0 人", "0 人"])
    expect(chart.locator(".loss")).to_have_text(["483", "138", "50"])
    widths = funnel.locator("svg polygon").evaluate_all(
        "layers => layers.map(layer => layer.getBBox().width)"
    )
    assert widths[0] > widths[1] > widths[2] > widths[3] == widths[4] > 0
    expect(chart).to_contain_text("硬条件未通过 2 人")
    expect(chart).to_contain_text("未通过条件「城市信息不足」 2 人")
    expect(chart).to_contain_text("相关经历证据不足 48 人")
    expect(chart).to_contain_text("占初始人才池 0%")
    reasons = chart.locator(".hard .reasons span")
    first = [
        "学历 220 人",
        "年龄 78 人",
        "工作年限 95 人",
        "期望城市 / 所在地 90 人",
        "性别 0 人",
    ]
    expect(reasons).to_have_text(first)
    individual = chart.get_by_role("button", name="逐项统计")
    individual.click()
    expect(individual).to_have_attribute("aria-pressed", "true")
    expect(chart).to_contain_text("同一人可计入多项")
    expect(reasons).to_have_text(
        [
            "学历 220 人",
            "年龄 128 人",
            "工作年限 200 人",
            "期望城市 / 所在地 265 人",
            "性别 3 人",
        ]
    )
    expect(chart.locator(".loss")).to_have_text(["483", "138", "50"])
    page.set_viewport_size({"width": 390, "height": 844})
    chart.get_by_role("button", name="按首项去重").click()
    expect(reasons).to_have_text(first)
    expect(reasons.last).to_be_visible()
    assert funnel.evaluate("node => node.scrollWidth <= node.clientWidth")
    expect(chart.get_by_text("最终推荐")).to_be_visible()
    # Missing postings are grouped only among people outside the recall union.
    # The four failed qualifications include one person in two supplemental lanes.
    empty_funnel.update(
        baseCount=672,
        hardPassCount=15,
        candidateCount=6,
        qualifiedCount=2,
        hardRejected=0,
        occupationRejected=4,
        hardReasons={},
        prefilterReasons=[
            {"label": "学历", "count": 235, "firstCount": 235},
            {"label": "年龄", "count": 171, "firstCount": 112},
            {"label": "期望城市 / 所在地", "count": 640, "firstCount": 310},
        ],
        missedSignals={
            "position+industry+work_content": 2,
            "position+work_content": 2,
            "position": 3,
            "none": 2,
        },
        occupationSources={"lexical+vector": 1, "vector": 1, "lexical": 2},
        occupationChannels={"lexical": 3, "vector": 2},
    )
    page.get_by_role("button", name="刷新", exact=True).click()
    recall = chart.locator(".recall")
    qualified = chart.locator(".qualified")
    expect(stages).to_have_text(["672 人", "15 人", "6 人", "2 人", "2 人"])
    expect(recall).to_contain_text("未召回 9 人")
    expect(recall.locator(".note")).to_contain_text("通过硬条件预筛")
    expect(recall.locator(".note")).to_contain_text("不代表简历没写")
    expect(recall.locator(".note")).to_contain_text("尚未进入资格核验")
    expect(recall.locator(".reasons span")).to_have_text(
        ["三类索引线索均无 2 人", "行业、工作内容均无索引线索 3 人", "仅行业无索引线索 2 人", "三类索引线索均有 2 人"]
    )
    expect(qualified.locator(".subtotal")).to_have_text(
        ["硬条件未通过 0 人", "相关经历证据不足 4 人"]
    )
    expect(qualified.locator(".reasons span")).to_have_text(
        ["仅关键词 2 人", "仅语义 1 人", "关键词和语义 1 人"]
    )
    expect(funnel.locator("table")).to_have_count(0)
    request_count = len(calls)
    recall.get_by_role("button", name="逐项统计").click()
    expect(recall.locator(".reasons span")).to_have_text(
        ["岗位无索引线索 2 人", "行业无索引线索 7 人", "工作内容无索引线索 5 人", "三类索引线索均有 2 人"]
    )
    expect(qualified.get_by_role("button", name="按组合去重")).to_have_attribute(
        "aria-pressed", "true"
    )
    qualified.get_by_role("button", name="逐项统计").click()
    expect(qualified.locator(".reasons span")).to_have_text(
        ["关键词 3 人", "语义 2 人"]
    )
    expect(chart.locator(".hard .reasons span").nth(1)).to_have_text("年龄 112 人")
    assert len(calls) == request_count
    assert funnel.evaluate("node => node.scrollWidth <= node.clientWidth")
    empty_funnel.update(
        candidateCount=0,
        qualifiedCount=0,
        occupationRejected=0,
        vectorStatus="skipped",
        missedSignals={},
        occupationSources={},
        occupationChannels={},
    )
    page.get_by_role("button", name="刷新", exact=True).click()
    expect(recall).to_contain_text("已跳过召回")
    expect(qualified).not_to_contain_text("关键词")
    empty_funnel.update(
        baseCount=0,
        hardPassCount=0,
        candidateCount=0,
        qualifiedCount=0,
        hardRejected=0,
        occupationRejected=0,
        prefilterReasons=[],
        hardReasons={},
    )
    page.get_by_role("button", name="刷新", exact=True).click()
    expect(stages).to_have_text(["0 人"] * 5)
    expect(chart).to_contain_text("暂无候选人")
    expect(individual).to_have_count(0)
    expect(chart).not_to_contain_text("城市信息不足")
    expect(chart).not_to_contain_text("NaN")

    # A new preference may change the criteria without changing the result count.
    empty_funnel.update(
        baseCount=672,
        hardPassCount=250,
        candidateCount=70,
        qualifiedCount=2,
        hardRejected=11,
        occupationRejected=57,
        vectorStatus="ok",
        hardReasons={"四川省/成都市": 11},
        hardReasonDetails={
            "四川省/成都市": {
                "city_both_unknown": 2,
                "city_intent_unknown": 3,
                "city_location_unknown": 6,
            }
        },
    )
    page.get_by_role("button", name="刷新", exact=True).click()
    expect(stages).to_have_text(["672 人", "250 人", "70 人", "2 人", "2 人"])
    expect(rows).to_have_count(2)
    saved_version = "b" * 32
    page.get_by_role("button", name="刷新", exact=True).click()
    expect(page.locator(".refresh-status")).to_contain_text("新画像同步中")
    expect(page.locator(".matches")).to_have_attribute("inert", "")
    expect(pref).not_to_contain_text("乳制品")
    indexed_version = saved_version
    page.clock.fast_forward(2500)
    expect(page.locator(".refresh-status")).to_contain_text("已应用新画像")
    expect(page.locator(".refresh-status")).to_contain_text("本页人选及顺序未变")
    expect(rows).to_have_count(2)
    expect(pref).to_contain_text("乳制品")
    expect(qualified.locator(".failures")).to_contain_text(
        "无法确认符合城市要求「四川省/成都市」 11 人"
    )
    expect(qualified.locator(".failures li")).to_have_text(
        [
            "所在地未知，期望城市不符 6 人",
            "所在地不符，期望城市未知 3 人",
            "所在地和期望城市均未知 2 人",
        ]
    )
    assert funnel.evaluate("node => node.scrollWidth <= node.clientWidth")
    page.get_by_role("button", name="刷新", exact=True).click()
    expect(page.locator(".refresh-status")).to_contain_text(
        "已刷新 · 本页人选及顺序未变"
    )

    # Saving in a drawer or another tab starts the same version check. Switching jobs cancels it.
    saved_version = "c" * 32
    page.evaluate("""() => {
        const channel = new BroadcastChannel('job-portrait-updated')
        channel.postMessage('72')
        channel.close()
    }""")
    expect(page.locator(".refresh-status")).to_contain_text("新画像同步中")
    page.get_by_role("button", name="切换岗位").click()
    page.get_by_role("button", name="合成销售岗位").click()
    expect(rows).to_have_count(10)
    request_count = len(calls)
    page.clock.fast_forward(7000)
    page.wait_for_load_state("networkidle")
    assert len(calls) == request_count and calls[-1] == ("71", 1)
    expect(page.locator(".refresh-status")).to_have_count(0)
    assert not unexpected, unexpected


def verify_job_sync(page, origin):
    calls = []
    project = {"id": "71", "title": "补同步的岗位", "company": None, "status": 2, "ready": False}
    synced = False

    def api(route):
        nonlocal synced
        path = urlsplit(route.request.url).path
        method = route.request.method
        calls.append((method, path.removeprefix("/v1/recommendations")))
        if path.endswith('/refresh'):
            if sum(1 for m, p in calls if m == "POST" and p.endswith("/refresh")) == 1:
                route.fulfill(status=409, json={"status": "error", "msg": "岗位正在同步，请稍后重试。"})
                return
            synced = True
            data = {"updated": 1, "removed": 0, "deferred": 0}
        elif path.endswith('/desk-projects'):
            data = {"list": [project] if synced else [], "pageNo": 1, "pageSize": 20, "total": int(synced)}
        else:
            data = {"project": project, "page": None}
        route.fulfill(json={"status": "ok", "data": data})

    page.route("**/v1/recommendations/**", api)
    page.goto(origin + "/recommendations")
    expect(page.get_by_text("暂无招聘中的项目", exact=True)).to_be_visible()
    sync = page.get_by_role("button", name="同步岗位", exact=True)
    assert calls == [("GET", "/desk-projects")], calls
    sync.click()
    expect(page.get_by_text("岗位正在同步，请稍后重试。", exact=True)).to_be_visible()
    assert calls == [("GET", "/desk-projects"), ("POST", "/desk-projects/refresh")], calls
    sync.click()
    expect(page.get_by_role("button", name="补同步的岗位")).to_be_visible()
    expect(page.get_by_text("岗位已同步：更新 1 个，撤下 0 个。", exact=True)).to_be_visible()
    assert calls[2:4] == [("POST", "/desk-projects/refresh"), ("GET", "/desk-projects")], calls


class WorkbenchHandler(SimpleHTTPRequestHandler):
    """Serve the production SPA locally without forwarding business requests."""

    def do_GET(self):
        if urlsplit(self.path).path == "/recommendations":
            self.path = "/index.html"
        super().do_GET()

    def log_message(self, format, *args):
        pass


class RecommendationBrowserTest(unittest.TestCase):
    def test_parallel_recommendations(self):
        self.run_browser(verify_parallel)

    def test_recommendation_workflow(self):
        self.run_browser(verify)

    def test_refresh_syncs_jobs_before_reloading_the_empty_list(self):
        self.run_browser(verify_job_sync)

    def run_browser(self, check):
        dist = Path(__file__).resolve().parents[2] / "dist"
        self.assertTrue((dist / "index.html").is_file(), "Run pnpm build first")
        handler = partial(WorkbenchHandler, directory=str(dist))
        with ThreadingHTTPServer(("127.0.0.1", 0), handler) as server:
            thread = Thread(target=server.serve_forever, daemon=True)
            thread.start()
            try:
                with (
                    sync_playwright() as playwright,
                    playwright.chromium.launch(
                        channel="chrome", headless=True
                    ) as browser,
                ):
                    check(browser.new_page(), f"http://127.0.0.1:{server.server_port}")
            finally:
                server.shutdown()
                thread.join()


def verify_parallel(page, origin):
    """The drawer, paging, evidence and refresh warning must describe one and the same run."""
    job = {"id": "81", "title": "合成渠道岗位","contentRev":1,"hasNew":True, "ready": True, "status": 2}
    run, token = "a" * 32, "b" * 32
    label, action = "渠道建设", "本人开拓区域经销商并建立销售渠道。"
    proof = {
        "section": "work", "revision": 2, "scopeKey": "18/resume_work_experience/24",
        "sourceRef": "18/resume_work_experience/24/responsibilities", "excerpt": action,
    }
    item = {
        "requirementId": "7", "tier": "preferred", "label": label, "points": 30,
        "state": "supported","material":"complete", "method": "rule", "reason": action,
        "earned": 30, "maximum": 30, "evidenceRefs": [proof],
    }
    core = item | {
        "requirementId": "1", "tier": "core", "label": "开拓经销商", "keyGroup": 1,
        "maximum": 35, "points": 35, "earned": 35,
    }
    unknown = core | {
        "requirementId": "2", "label": "跟进回款", "state": "unknown", "keyGroup": None,
        "earned": 0, "evidenceRefs": [], "reason": "未见本人跟进回款的材料",
    }
    page_score = {
        "qualification": "confirmed", "supportedDuties": 1, "supportingRecords": 1, "contraryPoints": 0,
        "total": 65, "matchEarned": 35, "matchMaximum": 70, "status":"eligible", "pendingPoints":35, "incompletePoints":0,
        "preferredEarned": 30, "bonusEarned": 0, "label": "关键职责均有依据",
        "items": [core, unknown, item], "evidenceRefs": [proof],
    }
    same_proof = page_score | {
        "pendingPoints": 0,
        "items": [core, core | {"requirementId": "2", "label": "开拓区域经销商",
            "reason": "同一句中的同一动作已计入「开拓经销商」，本项不重复计分", "earned": 0}, item],
    }
    no_proof = page_score | {
        "total": 0, "matchEarned": 0, "preferredEarned": 0, "status": "review",
        "supportedDuties": 0, "supportingRecords": 0, "pendingPoints": 100,
        "label": "职责待核", "evidenceRefs": [],
        "items": [entry | {"state": "unknown", "earned": 0, "evidenceRefs": [], "reason": "待核"}
                  for entry in page_score["items"]],
    }
    score_policy = {
        "version": 5, "canEdit": False, "mode": "custom", "state": "active",
        "matchPoints": 70, "preferredPoints": 30, "bonusPoints": 0, "items": [core, unknown, item],
    }

    def row(key, n, name="检索", status="completed"):
        return {
            "id": key, "name": name, "status": status, "hits": n, "distinct": n,
            "qualified": n, "verified":n, "reserve":0, "decisionPass": n, "recommended": n, "allowedUnknown": 0, "failed": 0,
        }

    overall = {**row("all", 21), "hits": 31, "globalAdded": 3, "finalAdded": 3,
               "decisionPass": 20, "singleCore": 20, "supportedCore": 20, "unprovenCore": 1,
               "zeroScore": 1, "review": 1}
    routes = [
        row(key, n, name) if n else row(key, 0, name, "skipped") for key, n, name in [
            ("A1", 0, "同行业同岗"), ("A2", 0, "同行业近岗"),
            ("B2", 18, "工作内容与场景"),
            ("C2", 0, "技能匹配"),
            ("D1", 13, "采纳原文"), ("D2", 0, "经历语义"),
        ]
    ]
    funnel = {
        "funnelVersion": "rules-7", "overall": overall, "routes": routes,
        "groups": [row(k, n) for k, n in zip("ABD", [0, 18, 13], strict=True)],
        "partialReasons": ["条件向量超时"],
        "conditionQueries": [{"label": label, "requirementId": "7", "routeId": "D1",
            "status": "completed", "hits": 13, "globalAdded": 3, "finalAdded": 3}],
        "requests": [{"queryId": "D2-1", "requirementIds": ["7"], "kind": "condition",
            "routeId": "D2", "status": "failed", "reason": "条件向量超时", "limit": 30},
            {"queryId":"D1-2", "requirementIds":["7"], "kind":"condition",
             "routeId":"D1", "status":"skipped", "reason":"属性资料待补采", "materialCount":0, "limit":30}],
    }

    def result(number):
        return {
            "id": str(100 + number), "runId": run,"contentRev":1, "jobId": "81", "title": job["title"],
            "pageNo": number, "pageSize": 10, "size": 21, "total": 21,
            "generatedAt": "2026-01-22T10:00:00+08:00", "scorePolicy": score_policy,
            "complete": False, "hasMore": number < 3, "funnel": funnel,
            "criteria": {"hard": [], "preferred": [label], "bonus": []},
            "items": [
                {"talentId": str(i), "matchId": str(i), "displayName": f"合成人才 {i}",
                 "scoreBreakdown":{2: same_proof, 21: no_proof}.get(i, page_score), "recallChannels":["D1"], "position": i,
                 "requirements": [], "feedback": [], "reason":action, "routeHits": [
                    {"routeId":"D1", "queryId":"D1-1", "rank":i, "requirementIds":["7"]}]}
                for i in range(10 * (number - 1) + 1, min(22, number * 10 + 1))
            ],
        }

    calls, issues = [], []
    page.on("pageerror", lambda e: issues.append(str(e)))

    def respond(route):
        path = urlsplit(route.request.url).path.removeprefix("/v1/")
        if path == "recommendations/desk-projects":
            extra = [
                {**job, "id": "82", "title": "合成零推荐岗位", "recommendedCount": 0},
                {**job, "id": "83", "title": "合成未计算岗位", "recommendedCount": None},
                {**job, "id": "84","hasNew":True, "title": "合成已推荐岗位", "recommendedCount": 8},
                {**job, "id": "85","hasNew":False, "title": "合成待核岗位", "recommendedCount": 2},
            ]
            data = {"list": [job, *extra], "total": 1 + len(extra), "pageNo": 1, "pageSize": 20}
        elif path == "recommendations/jobs/82/select":
            calls.append("empty")
            project = {**job, "id": "82", "title": "合成零推荐岗位", "recommendedCount": 0}
            summary = {**row("all", 3), "qualified": 0, "insufficient": 1, "conflict": 2, "verified": 0,
                       "missingCore": 0, "incomplete": 0, "decisionPass": 0, "recommended": 0}
            empty = {**result(1), "total": 0, "size": 0, "items": [], "complete": True, "hasMore": False,
                     "jobId": "82", "title": project["title"], "runId": "f"*32,
                     "funnel": {**funnel, "overall": summary, "partialReasons": []}}
            data = {"project": project, "portraitToken": token, "policyVersion": 5,
                    "policyState": "active", "page": empty, "calculation": {
                        "runId": "f"*32, "status": "completed", "total": 3, "completed": 3}}
        elif path == "recommendations/jobs/82/read":
            assert route.request.post_data_json == {"runId": "f"*32, "contentRev": 1}
            data = {"acknowledged": True}
        elif path == "recommendations/jobs/85/select":
            calls.append("unverified")
            project = {**job, "id": "85", "hasNew":False, "title": "合成待核岗位", "recommendedCount": 2}
            summary = {**row("all", 2), "missingCore": 2, "unprovenCore": 2, "zeroScore": 2,
                       "incomplete": 0, "decisionPass": 0, "recommended": 2}
            items = [row | {"scoreBreakdown":no_proof, "reason":"待核实"} for row in result(1)["items"][:2]]
            pending = {**result(1), "total": 2, "size": 2, "items": items, "complete": True,
                       "hasMore": False, "jobId": "85", "title": project["title"], "runId": "e"*32,
                       "funnel": {**funnel, "overall": summary, "partialReasons": []}}
            data = {"project": project, "portraitToken": token, "policyVersion": 5,
                    "policyState": "active", "page": pending, "calculation": {
                        "runId": "e"*32, "status": "completed", "total": 2, "completed": 2}}
        elif path == "recommendations/jobs/85/read":
            data = {"acknowledged": True}
        elif path == "recommendations/jobs/85/review-candidates":
            calls.append("review")
            assert route.request.post_data_json["runId"] == "e"*32
            data = {"pageNo": 1, "pageSize": 10, "total": 2, "list": [
                {"talentId": str(i), "status": "review", "reason": "缺少本人开发经销商的证据",
                 "items": [{"requirementId":"core-1", "keyGroup":1, "label":"独立开发新经销商",
                            "reason":"未见本人独立负责的依据", "evidenceRefs": []}]}
                for i in (1, 2)
            ]}
        elif path=="recommendations/jobs/81/read":
            assert route.request.post_data_json=={"runId":run,"contentRev":1}
            calls.append("read")
            data={"acknowledged":True}
        elif path=="recommendations/batches":
            assert route.request.post_data_json["requestId"]
            calls.append("all")
            data={"batchId":"c"*32,"total":4,"running":True,"completed":0,"unchanged":0,"partial":0,"failed":0,"skipped":0,"pending":0}
        elif path=="recommendations/batches/"+"c"*32:
            calls.append("batch")
            job.update(hasNew=False)
            data={"batchId":"c"*32,"total":4,"running":False,"completed":2,"unchanged":1,"partial":0,"failed":1,"skipped":0,"pending":0}
        elif path == "job-portraits/81":
            data = {"state": 3, "scorePolicy": score_policy, "changeToken": token}
        elif path == "resumes/18":
            data = {"id":"18","revision":2,"status":3,"talentId":"1",
                    "profileRecordIds":{"work":["22","24"]},
                    "profile":{"basic":{"name":"合成人才 1"},"work":[
                        {"companyName":"合成甲","responsibilities":"维护日常清单"},
                        {"companyName":"合成乙","responsibilities":action}]}}
        elif path == "recommendations/jobs/81/live":
            body = route.request.post_data_json
            calls.append("live")
            assert body == {"pageNo": calls.count("live") + 1, "pageSize": 10, "runId": run}, body
            data = result(body["pageNo"])
        elif path == "recommendations/jobs/81/select":
            body = route.request.post_data_json
            assert body["pageSize"] == 10
            mode = body["mode"]
            calls.append(mode)
            data = {"project": job, "portraitToken":token, "policyVersion":5,
                    "canReviewFacts":False, "policyState":"active", "page":None}
            progress = {"runId":run,"status":"running","stage":"核实本人经历","total":21,"completed":3}
            if mode == "poll":
                assert body["runId"] == run and body["expectedPolicyVersion"] == 5
                progress.update(status="partial", completed=21)
                data["page"] = result(1)
            elif mode == "recompute":
                assert body["requestId"] and body["expectedPolicyVersion"] == 5
                progress.update(status="failed", stage="检索服务超时", runId="e"*32)
                if calls.count("recompute") == 2:
                    progress.update(status="partial", stage="经历语义补漏超时")
                data["page"] = result(body["pageNo"])
            data["calculation"] = progress
        elif path == "health":
            data = {}
        else:
            issues.append(path)
            route.abort()
            return
        route.fulfill(json={"status":"ok","data":data,"msg":""})

    def button(label):
        return page.get_by_role("button",name=label,exact=True)

    page.route("**/v1/**", respond)
    page.goto(origin + "/recommendations?job=81")
    toggle = button("推荐漏斗")
    expect(toggle).to_have_attribute("aria-expanded", "false")
    expect(page.locator(".parallel-funnel")).to_have_count(0)
    expect(page.locator(".match")).to_have_count(10)
    for job_id, text in (
        ("81", "推荐 21 人 · 部分"),
        ("82", "推荐 0 人"),
        ("83", "未计算"),
        ("84", "推荐 8 人"),
    ):
        expect(page.locator(f'[data-project-id="{job_id}"] .project-recommend-count')).to_have_text(text)
    expect(page.locator('[data-project-id="84"] .project-new')).to_have_text("New")
    expect(page.locator('[data-project-id="81"] .project-new')).to_have_count(0)
    button("刷新全部在招岗位").click()
    expect(page.locator(".rail-message").first).to_contain_text("后台刷新中")
    expect(button("仅重试失败岗位")).to_be_visible(timeout=9000)
    assert page.locator(".project-panel").bounding_box()["width"] >= 218
    toggle.click()
    expect(toggle).to_have_attribute("aria-expanded", "true")
    expect(page.locator(".parallel-funnel .stages li")).to_have_count(4)
    expect(page.locator(".parallel-funnel .stages")).to_contain_text("去除重复 10 次")
    expect(page.locator(".parallel-funnel")).to_contain_text("正式推荐")
    expect(page.locator(".recall-notice")).to_contain_text("条件向量超时")
    expect(page.locator(".match")).to_have_count(10)
    expect(button("人才事实审核")).to_have_count(0)
    button("漏斗明细").click()
    detail = page.get_by_role("region", name="多路召回对比")
    expect(detail.locator("tr.group")).to_have_count(3)
    expect(detail.locator("tr.route")).to_have_count(6)
    expect(detail.locator("tfoot")).to_contain_text("整体去重")
    expect(detail).to_contain_text("20 人只有一项核心职责得分")
    expect(detail).to_contain_text("1 人总分为零")
    expect(detail).to_contain_text("条件向量超时")
    expect(detail).to_contain_text("补充条件额外找到 3 人")
    expect(detail).to_contain_text("未执行")
    expect(detail.locator("table")).to_have_count(1)
    for width in (390, 320):
        page.set_viewport_size({"width": width, "height": 844})
        assert detail.evaluate("node => node.scrollWidth <= node.clientWidth")
        assert detail.locator(".route th").filter(has_text="工作内容与场景").evaluate("""cell => {
            const label = [...cell.childNodes].find(n => n.nodeType === Node.TEXT_NODE && n.textContent.includes('工作内容与场景'))
            const line = document.createRange()
            line.selectNodeContents(label)
            return line.getClientRects().length === 1
        }""")
        assert detail.locator("tfoot td").first.evaluate("""cell => {
            const previous = cell.textContent
            cell.textContent = '1,200'
            const line = document.createRange()
            line.selectNodeContents(cell)
            const fits = line.getClientRects().length === 1 && cell.scrollWidth <= cell.clientWidth
            cell.textContent = previous
            return fits
        }""")
    page.set_viewport_size({"width":1280,"height":850})
    button("关闭面板").click()
    expect(page.locator(".decision .found").first).to_contain_text("已核实 1 / 2 项核心职责")
    expect(page.locator(".single-duty").first).to_contain_text("开拓经销商（35 分）")
    expect(page.locator(".single-duty").first).to_contain_text(action)
    expect(page.locator(".decision").nth(1)).to_contain_text("仅一项独立计分")
    expect(page.locator(".decision").nth(1)).to_contain_text("只计较高分")
    expect(page.locator(".decision .subtotal").first).to_contain_text("待核 35 分")
    page.get_by_text("判断依据与逐项得分").first.click()
    expect(page.locator(".decision").first).to_contain_text("已核实职责 35 / 70 分")
    page.locator(".decision .proof a").first.click()
    expect(page.locator(".drawer-note")).to_contain_text("已定位到本次推荐的来源字段")
    expect(page.locator('[data-resume-field="work.1.responsibilities"]')).to_contain_text(action)
    button("关闭面板").click()
    button("下一页人才").click()
    expect(page.locator(".match").first).to_contain_text("合成人才 11")
    expect(page.locator(".match")).to_have_count(10)
    button("下一页人才").click()
    expect(page.locator(".match")).to_have_count(1)
    expect(page.locator(".match")).to_contain_text("合成人才 21")
    expect(page.locator(".decision")).to_contain_text("仅有召回线索，尚无计分依据")
    button("刷新").click()
    expect(page.locator(".desk-notice.error")).to_contain_text("本次更新失败，当前显示上次有效结果")
    button("刷新").click()
    expect(page.locator(".desk-notice.error")).to_contain_text("本次仅部分完成，当前显示上次有效结果")
    expect(page.locator(".match")).to_contain_text("合成人才 21")
    expect(page.locator(".parallel-funnel .stages")).to_contain_text("去除重复 10 次")
    toggle.click()
    expect(toggle).to_have_attribute("aria-expanded", "false")
    expect(page.locator(".parallel-funnel")).to_have_count(0)
    page.set_viewport_size({"width":390,"height":844})
    assert page.evaluate("document.body.scrollWidth <= window.innerWidth")
    assert calls == ["auto","poll","read","all","batch","live","live","recompute","recompute"], calls
    page.set_viewport_size({"width": 1280, "height": 850})
    page.locator('[data-project-id="82"]').click()
    expect(page.get_by_text("暂无通过资格复核的人才")).to_be_visible()
    expect(page.locator(".desk-empty")).to_contain_text("去重后 3 人，其中 2 人与硬条件冲突")
    expect(page.locator(".match")).to_have_count(0)
    page.locator('[data-project-id="85"]').click()
    expect(page.locator(".match")).to_have_count(2)
    expect(page.locator(".match").first).to_contain_text("仅有召回线索，尚无计分依据")
    button("待核实 2 人").click()
    expect(page.get_by_text("重点组 1 · 独立开发新经销商")).to_have_count(2)
    expect(page.get_by_text("未见本人独立负责的依据")).to_have_count(2)
    page.set_viewport_size({"width": 390, "height": 844})
    assert page.evaluate("document.body.scrollWidth <= window.innerWidth")
    assert calls[-3:] == ["empty", "unverified", "review"], calls
    assert not issues, issues
