"""Assert which API requests a real drawer makes while switching tabs."""

import unittest
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from threading import Thread
from urllib.parse import parse_qs, urlsplit

from playwright.sync_api import expect, sync_playwright


class StaticWorkbench(SimpleHTTPRequestHandler):
    def do_GET(self):
        if urlsplit(self.path).path in ("/jobs", "/resumes", "/talents"):
            self.path = "/index.html"
        super().do_GET()

    def log_message(self, *_args):
        pass


class DetailTabRequests(unittest.TestCase):
    def test_pdf_education_and_original_language_evidence(self):
        self.run_workbench(self.verify_pdf_sections)

    def verify_pdf_sections(self, page, origin):
        languages = [
            ("维吾尔语", None, "母语", "维 吾尔 语母语"),
            ("中文", None, "流利", "中文流利"),
            ("英语", "读写", "基础", "具备基础英语读写能力"),
            ("乌兹别克语", None, "可听懂", "可听懂乌 兹 别克语"),
        ]
        portrait_languages = []
        for index, (name, ability, level, quote) in enumerate(languages):
            fields = {"kind": "语言", "origin": "原件补证" if index else "经历原文"}
            if ability:
                fields["ability_name"] = ability
            portrait_languages.append({
                "label": name, "detail": quote, "historical": False, "disclosedLevelText": level,
                "fields": [{"key": k, "label": k, "value": v} for k, v in fields.items()],
                "evidence": [{"recordId": "31" if index else "7",
                              "sourceType": "parse_snapshot" if index else "resume_language",
                              "resumeId": "18", "revision": 1, "snippet": quote}],
            })
        resume = {
            "id": "18", "revision": 1, "status": 3, "fileName": "合成双栏简历.pdf",
            "confirmedAt": "2026-12-10T12:00:00Z", "profileParseTaskId": "31",
            "profileRecordIds": {"languages": ["7"], "work": ["5", "6"]},
            "educationWorkIndexes": [0],
            "profile": {
                "basic": {"name": "合成样本"},
                "education": [{"schoolName": "合成大学", "majorName": "信息与计算科学"}],
                "languages": [{"languageName": "维吾尔语", "proficiencyText": "母语", "proficiencyCode": 0}],
                "work": [{"companyName": "合成大学", "positionTitle": "信息与计算科学 | 本科"},
                         {"companyName": "甲门店", "positionTitle": "销售顾问"}],
            },
            "originalDisclosures": [
                {"kind": "language", "name": name, "ability": ability, "level": level,
                 "quote": quote, "snapshotId": "31"}
                for name, ability, level, quote in languages[1:]
            ] + [
                {"kind": "language", "name": "法语", "level": "流利", "quote": "法语流利", "snapshotId": "30"},
                {"kind": "tool", "name": "视频号", "quote": "运营视 频 号", "snapshotId": "31"},
                {"kind": "tool", "name": "旧平台", "quote": "运营旧平台", "snapshotId": "30"},
            ],
        }
        data = {
            "/v1/talents/1": {"id": "1", "state": 1, "name": "合成样本", "version": 1,
                              "jobSearchStatus": 1, "primaryResumeId": "18"},
            "/v1/talents": {"list": [], "total": 0, "pageNo": 1, "pageSize": 20},
            "/v1/resumes": {"list": [], "total": 0, "pageNo": 1, "pageSize": 20},
            "/v1/resumes/18": resume,
            "/v1/talent-portraits/1": {"state": 2, "profileVersion": 2, "strengths": [],
                "dimensions": [{"key": "credential_language", "items": portrait_languages}]},
        }
        page.route("**/v1/**", lambda route: route.fulfill(json={
            "status": "ok", "data": data.get(urlsplit(route.request.url).path, {})
        }))
        for path, title in (("/talents?id=1", "人才档案"), ("/resumes?id=18", "简历详情")):
            page.goto(origin + path, wait_until="networkidle")
            drawer = page.get_by_role("dialog", name=title)
            if title == "人才档案":
                drawer.get_by_role("button", name="人才画像", exact=True).click()
            else:
                expect(drawer.get_by_role("list", name="工具", exact=True)).to_contain_text("视频号")
                expect(drawer).not_to_contain_text("旧平台")
            group = drawer.locator('[data-kind="languages"]')
            expect(group.get_by_role("listitem")).to_have_count(4)
            expect(group).not_to_contain_text("未知")
            expect(group).not_to_contain_text("法语")
            expect(group).to_contain_text("读写")
            expect(drawer).not_to_contain_text("信息与计算科学 | 本科")
            expect(drawer).to_contain_text("甲门店")
            for name, _, level, _ in languages:
                expect(group.get_by_role("listitem").filter(has_text=name)).to_contain_text(level)
            for width in (1280, 390):
                page.set_viewport_size({"width": width, "height": 860})
                self.assertTrue(group.evaluate("el => el.scrollWidth <= el.clientWidth + 1"))

    def test_profile_labels_use_distinct_rows_and_scoped_evidence(self):
        self.run_workbench(self.verify_profile_labels)

    def verify_profile_labels(self, page, origin):
        def item(kind, name, quote, *, source="专项原词", raw=None, record="1"):
            fields = {"kind": kind, "origin": source}
            if raw:
                fields["raw"] = raw
            return {
                "label": name, "detail": quote, "historical": False,
                "fields": [{"key": k, "label": k, "value": v} for k, v in fields.items()],
                "evidence": [{"recordId": record, "sourceType": "resume_work_experience",
                              "resumeId": "18", "revision": 1, "snippet": quote}],
            }

        portrait = {"state": 2, "profileVersion": 2, "strengths": [
            {"title": title} for title in ("渠道销售经历", "统筹市场调研", "拓展海外业务")
        ], "dimensions": [
            {"key": "industry_company", "items": [
                item("企业", "甲设计公司", "甲设计公司", source="经历原文"),
                item("行业", "建筑设计", "建筑设计", source="经历原文"),
                item("细分业务", "全屋定制", "负责全屋定制业务"),
                item("渠道与市场", "海外拓展", "完成海外市场搭建", source="归纳"),
            ]},
            {"key": "position", "items": [
                item("岗位", "营销经理", "营销负责人", raw="营销负责人", source="经历原文"),
            ]},
            {"key": "skill_method", "items": [
                item("工具", "TikTok", "运用FB、TikTok社媒引流"),
                item("工具", "TikTok", "使用TikTok获客", record="2"),
                item("工具", "FB", "运用FB、TikTok社媒引流"),
                item("技能", "经销商管理", "熟悉经销商管理"),
                item("方法", "市场调研", "统筹市场调研"),
            ]},
        ]}
        data = {
            "/v1/talents/1": {"id": "1", "state": 1, "name": "合成样本", "version": 1,
                              "jobSearchStatus": 1, "primaryResumeId": "18"},
            "/v1/talents": {"list": [], "total": 0, "pageNo": 1, "pageSize": 20},
            "/v1/resumes": {"list": [], "total": 0, "pageNo": 1, "pageSize": 20},
            "/v1/resumes/18": {"id": "18", "revision": 1, "status": 3,
                "confirmedAt": "2026-12-10T12:00:00Z", "fileName": "合成样本.html",
                "profileParseTaskId": "31", "skillEvidence": [
                    {"kind": "tool", "label": name, "sourceTable": "resume_work_experience",
                     "sourceRecordId": "1", "sourceField": "responsibilities",
                     "sourceExcerpt": "运用FB、TikTok社媒引流", "sourceSnapshotId": snapshot,
                     "relation": "practiced_skill", "start": start, "end": end}
                    for name, start, end, snapshot in (
                        ("FB", 2, 4, "31"), ("TikTok", 5, 11, "31"), ("社媒", 11, 13, "30")
                    )
                ], "profile": {
                "basic": {"name": "合成样本"}, "work": [{"companyName": "甲设计公司"}, {"companyName": "乙公司"}]
            }, "profileRecordIds": {"work": ["1", "2"]}},
            "/v1/talent-portraits/1": portrait,
        }
        page.route("**/v1/**", lambda route: route.fulfill(json={
            "status": "ok", "data": data.get(urlsplit(route.request.url).path, {})
        }))
        page.goto(origin + "/talents?id=1")
        page.wait_for_load_state("networkidle")
        drawer = page.get_by_role("dialog", name="人才档案")
        drawer.get_by_role("button", name="人才画像", exact=True).click()
        page.wait_for_load_state("networkidle")
        for kind, expected in (("企业", "甲设计公司"), ("行业", "建筑设计"), ("细分业务", "全屋定制"),
                               ("渠道与市场", "海外拓展"), ("岗位", "营销负责人"), ("方法", "市场调研")):
            expect(drawer.get_by_role("list", name=kind, exact=True)).to_contain_text(expected)
        expect(drawer.locator('[data-kind="行业"]')).not_to_contain_text("甲设计公司")
        expect(drawer.locator('[data-kind="岗位"]')).to_contain_text("标准名 营销经理")
        tools = drawer.get_by_role("list", name="工具")
        expect(tools.get_by_role("button")).to_have_count(2)
        expect(tools).not_to_contain_text("未知")
        tools.get_by_role("button", name="TikTok").click()
        expect(drawer.locator(".fact-proof p")).to_have_count(2)
        expect(drawer.locator(".fact-proof")).to_contain_text("运用FB、TikTok社媒引流")
        expect(drawer.locator(".fact-proof")).to_contain_text("乙公司")
        tools.get_by_role("button", name="FB").click()
        expect(drawer.locator(".fact-proof p")).to_have_count(1)
        tools.get_by_role("button", name="FB").click()
        page.mouse.move(0, 0)
        colors = {}
        for kind in ("企业", "行业", "岗位", "工具", "技能", "方法"):
            pill = drawer.get_by_role("list", name=kind, exact=True).get_by_role("button").first
            color, radius = pill.evaluate("""el => {
                const style = getComputedStyle(el)
                return [style.backgroundColor, parseFloat(style.borderTopLeftRadius)]
            }""")
            self.assertGreater(radius, 10)
            self.assertNotIn(color, ("rgba(0, 0, 0, 0)", "rgb(255, 255, 255)"))
            colors[kind] = color
        self.assertNotEqual(colors["企业"], colors["行业"])
        self.assertEqual(len({colors[k] for k in ("技能", "方法", "工具")}), 3)
        for width in (1280, 390):
            page.set_viewport_size({"width": width, "height": 860})
            strengths = drawer.get_by_role("region", name="个人优势").get_by_role("listitem")
            expect(strengths).to_have_count(3)
            rects = strengths.evaluate_all("items => items.map(el => el.getBoundingClientRect().toJSON())")
            self.assertEqual(len({r["x"] for r in rects}), 1)
            self.assertTrue(all(a["bottom"] <= b["top"] for a, b in zip(rects, rects[1:])))
            self.assertTrue(tools.evaluate("el => el.scrollWidth <= el.clientWidth + 1"))

        page.goto(origin + "/resumes?id=18", wait_until="networkidle")
        resume = page.get_by_role("dialog", name="简历详情")
        tools = resume.get_by_role("list", name="工具", exact=True)
        expect(tools.get_by_role("button")).to_have_count(2)
        expect(tools).not_to_contain_text("社媒")
        expect(tools).not_to_contain_text("未披露")
        for width, label in ((390, "TikTok"), (1280, "FB")):
            page.set_viewport_size({"width": width, "height": 860})
            pill = tools.get_by_role("button", name=label, exact=True)
            self.assertEqual(pill.evaluate("el => getComputedStyle(el).backgroundColor"), colors["工具"])
            pill.click()
            expect(resume.locator(".skill-proof")).to_contain_text("甲设计公司 · 原件补证")
            expect(resume.locator(".skill-proof")).to_contain_text("运用FB、TikTok社媒引流")
            expect(resume.locator(".skill-proof button")).to_have_count(0)
            self.assertTrue(tools.evaluate("el => el.scrollWidth <= el.clientWidth + 1"))

    def test_drawers_request_only_the_active_tab_dependencies(self):
        self.run_workbench(self.verify)

    def test_resume_ownership_filter_and_create_talent(self):
        self.run_workbench(self.verify_resume_ownership)

    def test_resume_identity_conflict(self):
        self.run_workbench(self.verify_resume_identity_conflict)

    def test_resume_identity_status(self):
        self.run_workbench(self.verify_resume_identity_status)

    def test_resume_education_catalog_reopens_kept_query(self):
        self.run_workbench(self.verify_resume_education_picker)

    def test_job_selection_only_includes_publishable_drafts(self):
        self.run_workbench(self.verify_job_selection)

    def test_job_reopen_and_retry_use_separate_actions(self):
        self.run_workbench(self.verify_job_actions)

    def run_workbench(self, verify):
        dist = Path(__file__).resolve().parents[2] / "dist"
        handler = partial(StaticWorkbench, directory=str(dist))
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
                    verify(browser.new_page(), f"http://127.0.0.1:{server.server_port}")
            finally:
                server.shutdown()
                thread.join()

    def verify_resume_education_picker(self, page, origin):
        resume = {
            "id": "20", "fileName": "合成档案.pdf", "name": "目录查询测试",
            "revision": 4, "status": 3, "confirmedAt": "2026-12-15T01:00:00Z",
            "profile": {"basic": {"name": "目录查询测试"}},
        }
        searches, writes = [], []

        def reply(route):
            url = urlsplit(route.request.url)
            if route.request.method != "GET":
                writes.append(url.path)
            if url.path == "/v1/resumes":
                result = {"list": [resume], "total": 1, "pageNo": 1, "pageSize": 10, "statusCounts": {"3": 1}}
            elif url.path == "/v1/resumes/20":
                result = resume
            elif url.path == "/v1/knowledge/management/terms":
                args = parse_qs(url.query)
                searches.append((args["catalog"][0], args.get("q", [""])[0]))
                rows = [{"reference": "101", "label": "合成音乐院校"}] if searches[-1][1] != "原文音乐院校" else []
                result = {"list": rows, "total": len(rows)}
            else:
                result = {"list": [], "total": 0, "pageNo": 1, "pageSize": 10}
            route.fulfill(json={"status": "ok", "data": result})

        page.route("**/v1/**", reply)
        page.goto(origin + "/resumes")
        page.get_by_role("button", name="目录查询测试", exact=True).click()
        page.get_by_role("button", name="新增教育经历", exact=True).click()
        drawer = page.get_by_role("dialog", name="新增教育经历")
        select = drawer.get_by_role("combobox", name="院校", exact=True)
        field = drawer.get_by_role("searchbox", name="搜索院校", exact=True)
        select.locator("xpath=ancestor::div[contains(@class,'el-select__wrapper')]").click()
        expect(field).to_be_focused()
        with page.expect_response(lambda response: "/management/terms" in response.url and "q=" in response.url):
            field.fill("音乐")
        expect(drawer.get_by_role("option", name="合成音乐院校")).to_be_visible()
        field.press("ArrowDown")
        field.press("Enter")
        expect(select).to_have_attribute("aria-expanded", "false")
        select.locator("xpath=ancestor::div[contains(@class,'el-select__wrapper')]").click()
        expect(field).to_have_value("音乐")
        expect(drawer.get_by_role("option", name="合成音乐院校")).to_be_visible()
        self.assertEqual(searches.count(("school", "音乐")), 1)
        field.fill("原文音乐院校")
        drawer.get_by_role("option", name="原文音乐院校 使用原文").click()
        expect(select).to_have_attribute("aria-expanded", "false")
        expect(drawer.get_by_text("原文音乐院校", exact=True)).to_be_visible()
        self.assertEqual(searches.count(("school", "原文音乐院校")), 1)
        self.assertEqual(writes, [])

    def verify_resume_identity_conflict(self, page, origin):
        evidence = "页首第 1 行显示陈先生，出生于 1981 年 6 月。正文第 3 行署名陈明，出生于 1983 年 6 月。"
        resume = {
            "id": "20", "fileName": "合成档案.html", "name": "陈明", "status": 3,
            "revision": 4, "confirmedAt": "2026-12-15T01:00:00Z",
            "identityReviewPending": True, "identityReviewHint": "出生年月冲突",
            "identityConflict": {"label": "出生年月冲突"},
        }
        normal = {
            "id": "21", "fileName": "普通档案.html", "name": "陈林",
            "status": 3, "identityReviewPending": False,
        }
        history = [
            {"id": "32", "status": 3, "hasSnapshot": True},
            {"id": "31", "status": 3, "hasSnapshot": True},
        ]
        writes, source_queries = [], []

        def reply(route):
            url = urlsplit(route.request.url)
            path = url.path
            if route.request.method != "GET":
                writes.append(path)
            if path == "/v1/resumes":
                result = {
                    "list": [resume, normal], "total": 2, "pageNo": 1,
                    "pageSize": 10, "statusCounts": {"3": 2}, "identityReviewPendingCount": 1,
                }
            elif path == "/v1/resumes/20":
                result = {
                    **resume, "profile": {"basic": {"name": "陈明"}},
                    "identityConflict": {**resume["identityConflict"], "detail": evidence, "parseTaskId": "31"},
                    "talentReviewReason": "identity_conflict", "identityMatchAllowed": True,
                }
            elif path == "/v1/parsing/records/resume/20/history":
                result = history
            elif path.endswith("/source"):
                task_id = path.split("/")[-2]
                source_queries.append((task_id, parse_qs(url.query)))
                result = {
                    "attemptId": task_id, "contactsMaskedInEvidence": True, "contactsMaskedInText": True,
                    "rawText": "陈先生 1981年6月\r\n\r\n姓名：陈明 出生年月：1983年6月\n", "evidence": [],
                }
            else:
                result = {"list": [], "total": 0, "pageNo": 1, "pageSize": 10}
            route.fulfill(json={"status": "ok", "msg": "", "data": result})

        page.route("**/v1/**", reply)
        page.goto(origin + "/resumes", wait_until="networkidle")
        pending = page.get_by_role("row").filter(has_text="陈明")
        clean = page.get_by_role("row").filter(has_text="陈林")
        expect(clean).to_be_visible()
        expect(clean).not_to_contain_text("待核实")
        expect(clean).not_to_contain_text("出生年月冲突")
        expect(clean.get_by_text("已关联人才", exact=True)).to_be_visible()
        expect(pending.get_by_text("待核实", exact=True)).to_be_visible()
        expect(pending.get_by_text("待核实身份", exact=True)).to_be_visible()
        expect(pending.get_by_text("出生年月冲突", exact=True)).to_be_visible()
        pending.get_by_role("button", name="陈明", exact=True).click()
        detail = page.get_by_role("dialog", name="简历详情")
        note = detail.get_by_role("note", name="身份信息冲突")
        expect(note).to_contain_text(evidence)
        expect(note).to_be_in_viewport()
        expect(detail.get_by_text("姓名待核实", exact=True)).to_be_visible()
        expect(detail.get_by_text("待核实身份", exact=True)).to_be_visible()
        expect(detail.get_by_text("存在身份资料冲突，请核对原文和候选证据。")).to_have_count(0)
        note.get_by_role("button", name="核对原文").click()
        expect(detail.get_by_role("button", name="简历原文")).to_have_attribute("aria-pressed", "true")
        expect(note).to_contain_text("对应解析任务 #31")
        original = detail.get_by_role("region", name="已提取的原文")
        expect(original.get_by_role("listitem")).to_have_text(
            ["陈先生 1981年6月", "", "姓名：陈明 出生年月：1983年6月"]
        )
        detail.get_by_role("button", name="简历详情", exact=True).click()
        history.pop()
        note.get_by_role("button", name="核对原文").click()
        expect(detail.get_by_text("找不到身份冲突对应的解析快照", exact=False)).to_be_visible()
        expect(original).to_have_count(0)
        self.assertEqual(source_queries, [("31", {"maskContacts": ["true"]})])
        detail.get_by_role("button", name="简历详情", exact=True).click()
        detail.get_by_role("button", name="关联人才", exact=True).click()
        dialog = page.get_by_role("dialog", name="关联人才")
        warning = dialog.get_by_role("note", name="身份信息冲突")
        expect(warning).to_contain_text(evidence)
        expect(warning).to_contain_text("姓名与手机号")
        dialog.get_by_role("button", name="新建人才", exact=True).click()
        expect(warning).to_be_in_viewport()
        expect(dialog.get_by_role("button", name="新建并关联")).to_be_enabled()
        dialog.get_by_role("button", name="取消", exact=True).click()
        page.set_viewport_size({"width": 390, "height": 844})
        page.goto(origin + "/resumes?id=20&action=edit", wait_until="networkidle")
        expect(detail.get_by_role("button", name="简历原文")).to_be_disabled()
        expect(note).to_contain_text(evidence)
        expect(note).to_be_in_viewport()
        self.assertTrue(note.evaluate("el => el.scrollWidth <= el.clientWidth + 1"))
        self.assertEqual(writes, [])

    def verify_resume_identity_status(self, page, origin):
        resumes = [
            {
                "id": str(i), "name": f"候选人{i}", "fileName": f"{i}.pdf", "status": 3,
                "identityReviewPending": True, "identityReviewHint": "缺少有效联系方式",
            }
            for i in range(1, 12)
        ]
        resumes.append({"id": "12", "name": "原有人才", "status": 3, "identityReviewPending": False})
        resumes.append({"id": "13", "name": "失败档案", "status": 4, "identityReviewPending": False})
        requests = []

        def reply(route):
            url = urlsplit(route.request.url)
            if url.path == "/v1/resumes":
                query = {key: value[0] for key, value in parse_qs(url.query).items()}
                requests.append(query)
                rows = resumes
                if status := query.get("status"):
                    rows = [item for item in rows if item["status"] == int(status)]
                if review := query.get("identityReviewPending"):
                    rows = [item for item in rows if item["identityReviewPending"] == (review == "true")]
                number, size = int(query["pageNo"]), int(query["pageSize"])
                result = {
                    "list": rows[(number - 1) * size:number * size], "total": len(rows),
                    "pageNo": number, "pageSize": size, "statusCounts": {"3": 12, "4": 1},
                    "identityReviewPendingCount": sum(row["identityReviewPending"] for row in resumes),
                }
            elif url.path == "/v1/resumes/11":
                result = {
                    **resumes[10], "revision": 1, "confirmedAt": "2026-12-15T01:00:00Z",
                    "profile": {"basic": {"name": "候选人11"}}, "talentReviewReason": "missing_contact",
                }
            elif url.path == "/v1/talents/resume-ownership/11/link":
                resumes[10].update(identityReviewPending=False, identityReviewHint=None, talentId="80")
                result = {**resumes[10], "revision": 2, "profile": {"basic": {"name": "候选人11"}}}
            else:
                result = {"list": [], "total": 0, "pageNo": 1, "pageSize": 10}
            route.fulfill(json={"status": "ok", "msg": "", "data": result})

        page.route("**/v1/**", reply)
        tabs = page.get_by_role("group", name="简历管理状态")
        linked = tabs.get_by_role("button", name="已关联人才")
        pending = tabs.get_by_role("button", name="待核实身份")
        for status in ("3", "已入库", "已关联人才"):
            page.goto(origin + "/resumes?status=" + status, wait_until="networkidle")
            expect(linked).to_have_attribute("aria-pressed", "true")
            expect(page.get_by_role("button", name="原有人才", exact=True)).to_be_visible()
            self.assertEqual(requests[-1]["status"], "3")
            self.assertEqual(requests[-1]["identityReviewPending"], "false")
        expect(tabs.get_by_role("button", name="全部简历")).to_contain_text("13")
        expect(linked).to_have_accessible_name("已关联人才 1")
        expect(pending).to_have_accessible_name("待核实身份 11")
        pending.click()
        expect(page.get_by_text("缺少有效联系方式", exact=True)).to_have_count(10)
        self.assertEqual(requests[-1]["identityReviewPending"], "true")
        self.assertNotIn("status", requests[-1])
        self.assertEqual(parse_qs(urlsplit(page.url).query)["status"], ["待核实身份"])
        page.reload(wait_until="networkidle")
        expect(pending).to_have_attribute("aria-pressed", "true")
        page.get_by_role("button", name="下一页").click()
        page.get_by_role("button", name="候选人11", exact=True).click()
        self.assertEqual(requests[-1]["pageNo"], "2")
        detail = page.get_by_role("dialog", name="简历详情")
        detail.get_by_role("button", name="关联人才", exact=True).click()
        dialog = page.get_by_role("dialog", name="关联人才")
        dialog.get_by_role("button", name="新建人才", exact=True).click()
        dialog.get_by_role("button", name="新建并关联", exact=True).click()
        expect(detail.get_by_text("已新建人才并关联当前简历。")).to_be_visible()
        detail.get_by_role("button", name="关闭面板").click()
        expect(page.get_by_role("button", name="候选人1", exact=True)).to_be_visible()
        expect(page.get_by_role("button", name="候选人11", exact=True)).to_have_count(0)
        self.assertEqual(requests[-1]["pageNo"], "1")
        expect(linked).to_have_accessible_name("已关联人才 2")
        expect(pending).to_have_accessible_name("待核实身份 10")
        linked.click()
        expect(page.get_by_role("button", name="候选人11", exact=True)).to_be_visible()
        tabs.get_by_role("button", name="解析失败").click()
        expect(page.get_by_role("button", name="失败档案", exact=True)).to_be_visible()
        self.assertNotIn("identityReviewPending", requests[-1])
        page.set_viewport_size({"width": 390, "height": 844})
        page.goto(origin + "/resumes?status=待核实身份", wait_until="networkidle")
        expect(pending).to_be_in_viewport()
        expect(page.get_by_text("缺少有效联系方式", exact=True).first).to_be_visible()

    def verify_resume_ownership(self, page, origin):
        resume = {
            "id": "20", "fileName": "归属测试.pdf", "name": "合成档案",
            "revision": 4, "status": 3, "confirmedAt": "2026-12-15T01:00:00Z",
            "profile": {"basic": {"name": "合成档案"}},
            "talentReviewReason": "permission_required", "identityReviewPending": True,
            "identityReviewHint": "未开启身份比对",
        }
        filters, writes = [], []

        def reply(route):
            url = urlsplit(route.request.url)
            if url.path == "/v1/resumes":
                linked = parse_qs(url.query).get("talentLinked", [None])[0]
                filters.append(linked)
                matches = resume["status"] == 3 and (linked == "true") == bool(resume.get("talentId"))
                rows = [resume] if linked is None or matches else []
                result = {
                    "list": rows, "total": len(rows), "pageNo": 1,
                    "pageSize": 10, "statusCounts": {"3": len(rows)},
                    "identityReviewPendingCount": sum(row["identityReviewPending"] for row in rows),
                }
            elif url.path == "/v1/resumes/20":
                result = resume
            elif url.path == "/v1/parsing/records/20/retry":
                resume.update(revision=5, status=1, identityReviewPending=False, latestTask={"id": "96", "status": 1})
                result = resume
            elif url.path == "/v1/parsing/records/resume/20/history":
                result = [resume["latestTask"]]
            elif url.path == "/v1/talents/resume-ownership/20/link":
                writes.append(route.request.post_data_json)
                resume.update(
                    revision=7, talentId="81", talentName="合成档案",
                    talentOutcome="new", talentConstructionPath="manual_review",
                    identityReviewPending=False, identityReviewHint=None, talentReviewReason=None,
                )
                result = resume
            else:
                result = {"list": [], "total": 0, "pageNo": 1, "pageSize": 10}
            route.fulfill(json={"status": "ok", "msg": "", "data": result})

        page.route("**/v1/**", reply)
        page.goto(origin + "/resumes", wait_until="networkidle")
        selector = page.locator(".el-select__wrapper").filter(
            has=page.get_by_role("combobox", name="人才归属")
        )
        selector.click()
        page.get_by_role("option", name="待核实身份", exact=True).click()
        page.wait_for_load_state("networkidle")
        self.assertEqual(filters[-1], "false")
        expect(page.get_by_text("未开启身份比对")).to_be_visible()
        page.get_by_role("button", name="合成档案", exact=True).click()
        detail = page.get_by_role("dialog", name="简历详情")
        expect(detail.get_by_text("这份简历当前未启用身份比对。")).to_be_visible()
        detail.get_by_role("button", name="重新解析", exact=True).click()
        expect(detail.get_by_text("解析任务已提交。")).to_be_visible()
        detail.get_by_role("button", name="关闭面板", exact=True).click()
        expect(page.get_by_text("没有符合条件的简历")).to_be_visible()
        resume.update(revision=6, status=3, identityReviewPending=True, latestTask={"id": "96", "status": 3})
        page.evaluate("document.dispatchEvent(new Event('visibilitychange'))")
        expect(page.get_by_role("button", name="合成档案", exact=True)).to_be_visible(timeout=8000)
        page.get_by_role("button", name="合成档案", exact=True).click()
        detail.get_by_role("button", name="关联人才", exact=True).click()
        dialog = page.get_by_role("dialog", name="关联人才")
        expect(dialog.get_by_role("button", name="保存归属")).to_be_disabled()
        dialog.get_by_role("button", name="新建人才", exact=True).click()
        expect(dialog.get_by_role("combobox")).to_have_count(0)
        dialog.get_by_role("button", name="新建并关联", exact=True).click()
        expect(detail.get_by_text("已新建人才并关联当前简历。")).to_be_visible()
        expect(detail.get_by_text("已关联人才", exact=True)).to_be_visible()
        expect(detail.get_by_text("待核实身份", exact=True)).to_have_count(0)
        self.assertEqual(len(writes), 1)
        self.assertEqual(writes[0]["mode"], "new")
        self.assertEqual(writes[0]["expectedRevision"], 6)
        self.assertNotIn("talentId", writes[0])
        detail.get_by_role("button", name="更改归属", exact=True).click()
        dialog = page.get_by_role("dialog", name="更改归属")
        expect(dialog.get_by_role("combobox", name="关联人才")).to_be_visible()
        dialog.get_by_role("button", name="新建人才", exact=True).click()
        expect(dialog.get_by_text("这份简历将从原人才档案移出", exact=False)).to_be_visible()
        dialog.get_by_role("button", name="取消", exact=True).click()
        detail.get_by_role("button", name="关闭面板", exact=True).click()
        expect(page.get_by_text("没有符合条件的简历")).to_be_visible()
        selector.click()
        page.get_by_role("option", name="已关联人才", exact=True).click()
        expect(page.get_by_text("手动新建人才")).to_be_visible()
        self.assertEqual(filters[-1], "true")
        page.get_by_role("button", name="重置", exact=True).click()
        page.wait_for_load_state("networkidle")
        self.assertIsNone(filters[-1])

    def verify_job_selection(self, page, origin):
        def job(identity, status=1, parse=3, **fields):
            return {
                "id": str(identity),
                "title": f"岗位{identity}",
                "editToken": identity,
                "status": status,
                "latestParseStatus": parse,
                "hasArchive": True,
                "latestParseQualityStatus": 1,
                "publishBlocker": None,
                **fields,
            }

        jobs = [
            job(1),
            job(2, status=6, parse=1, title=None, sourceFileName="待处理岗位.pdf"),
            job(3, status=7, parse=2),
            job(4, status=8, parse=4),
            job(5, status=8, parse=5),
            job(6, status=2),
            job(7, status=3),
            job(8, status=4),
            job(9, status=5),
            job(10),
            job(11, publishBlocker="档案有效期已经截止。"),
            job(12, status=8, latestParseQualityStatus=3),
            job(13, parse=None),
        ]
        sent = []

        def reply(route):
            url = urlsplit(route.request.url)
            query = parse_qs(url.query)
            if url.path == "/v1/jobs":
                self.assertNotIn("parseStatus", query)
                status = query.get("status", [None])[0]
                rows = (
                    [j for j in jobs if j["status"] in (3, 4, 5)] if status == "ended"
                    else [j for j in jobs if not status or j["status"] == int(status)]
                )
                result = {
                    "list": rows,
                    "total": len(rows),
                    "pageNo": 1,
                    "pageSize": 20,
                    "statusCounts": {"1": 4, "2": 1, "3": 1, "4": 1, "5": 1, "6": 1, "7": 1, "8": 3},
                    "parseStatusCounts": {"1": 1, "2": 1},
                }
            elif url.path == "/v1/jobs/publish":
                sent.extend(route.request.post_data_json["jobs"])
                result = [{"jobId": j["jobId"], "published": True} for j in sent]
            else:
                result = {}
            route.fulfill(json={"status": "ok", "msg": "", "data": result})

        page.route("**/v1/**", reply)
        page.goto(origin + "/jobs")
        page.wait_for_load_state("networkidle")
        tabs = page.get_by_role("group", name="岗位管理状态")
        self.assertEqual(
            [button.inner_text().split()[0] for button in tabs.get_by_role("button").all()],
            ["全部岗位", "待解析", "解析中", "草稿", "招聘中", "解析失败", "暂停/已关闭/已满员"],
        )
        grid = page.get_by_role("table", name="岗位记录")
        select_all = grid.get_by_role("checkbox", name="全选当前页")
        for label, title in (("待解析", "待处理岗位.pdf"), ("解析中", "岗位3")):
            tabs.get_by_role("button", name=label + " 1", exact=True).click()
            expect(grid.locator("tbody tr")).to_have_count(1)
            expect(grid.get_by_role("button", name=title, exact=True)).to_be_visible()
            expect(grid.get_by_text(label, exact=True)).to_be_visible()
            expect(select_all).to_be_disabled()
        tabs.get_by_role("button", name="解析失败 3", exact=True).click()
        expect(grid.locator("tbody tr")).to_have_count(3)
        expect(grid.get_by_text("解析失败", exact=True)).to_have_count(3)
        expect(select_all).to_be_disabled()
        tabs.get_by_role("button", name="暂停/已关闭/已满员 3", exact=True).click()
        expect(grid.locator("tbody tr")).to_have_count(3)
        for label in ("暂停", "已关闭", "已满员"):
            expect(grid.get_by_text(label, exact=True)).to_be_visible()
        expect(select_all).to_be_disabled()
        tabs.get_by_role("button", name="全部岗位 13", exact=True).click()
        expect(grid.locator("tbody tr")).to_have_count(13)
        for item in jobs:
            row = grid.locator(f'tr[data-record-id="{item["id"]}"]')
            enabled = item["id"] in ("1", "10")
            expect(row.get_by_role("checkbox")).to_be_enabled(enabled=enabled)
            expect(row.get_by_role("button", name="发布")).to_be_enabled(
                enabled=enabled
            )
        select_all.check()
        expect(select_all).to_be_checked()
        expect(grid.locator("tbody input:checked")).to_have_count(2)
        page.get_by_role("button", name="取消选择", exact=True).click()
        page.set_viewport_size({"width": 640, "height": 740})
        page.locator(".mobile-select-page input").check()
        expect(grid.locator("tbody input:checked")).to_have_count(2)
        page.get_by_role("button", name="批量发布", exact=True).click()
        expect(page.get_by_text("已发布 2 个岗位。")).to_be_visible()
        self.assertEqual(
            sent, [{"jobId": "1", "editToken": 1}, {"jobId": "10", "editToken": 10}]
        )

    def verify_job_actions(self, page, origin):
        jobs = {
            str(state): {
                "id": str(state), "title": f"流程验证岗位{state}", "status": state,
                "allowedTransitions": [2] if state in (3, 4) else [],
                "editToken": 10, "latestParseStatus": 4 if state == 8 else 3,
                "hasArchive": state != 8, "latestParseQualityStatus": 1,
                "publishBlocker": "解析失败，请重新解析。" if state == 8 else "不可发布",
            }
            for state in (3, 4, 5, 8)
        }
        writes = []

        def reply(route):
            path = urlsplit(route.request.url).path
            if path == "/v1/jobs":
                result = {"list": list(jobs.values()), "total": 4, "pageNo": 1, "pageSize": 10}
            elif path.startswith("/v1/jobs/"):
                job = jobs[path.split("/")[3]]
                if route.request.method == "PUT":
                    writes.append((path, route.request.post_data_json))
                    job.update(status=2, allowedTransitions=[3, 4, 5])
                result = {"job": job, "details": {}, "selectedSourceId": "81"}
            elif path == "/v1/parsing/records/8/retry":
                writes.append((path, route.request.post_data_json))
                jobs["8"].update(status=6, latestParseStatus=1)
                result = {"taskId": "82"}
            else:
                result = {}
            route.fulfill(json={"status": "ok", "msg": "", "data": result})

        page.route("**/v1/**", reply)
        drawer = page.get_by_role("dialog", name="岗位详情")
        for state in jobs:
            page.goto(origin + "/jobs?id=" + state)
            page.wait_for_load_state("networkidle")
            expect(drawer.get_by_text("流程验证岗位" + state).first).to_be_visible()
            expect(drawer.get_by_role("button", name="发布", exact=True)).to_have_count(0)
            reopen = drawer.get_by_role("button", name="重新开启", exact=True)
            if state in ("3", "4"):
                reopen.click()
                expect(drawer.get_by_text("已重新开启招聘。")).to_be_visible()
                self.assertEqual(writes[-1], (
                    f"/v1/jobs/{state}/facts", {"editToken": 10, "recruiting": {"status": 2}},
                ))
            else:
                expect(reopen).to_have_count(0)
        expect(drawer.get_by_role("button", name="编辑招聘状态与缺口")).to_have_count(0)
        drawer.get_by_role("button", name="重新解析", exact=True).click()
        expect(drawer.get_by_text("待解析", exact=True).first).to_be_visible()
        self.assertEqual(writes[-1], (
            "/v1/parsing/records/8/retry", {"purpose": "job", "sourceId": "81"},
        ))
        self.assertEqual(len(writes), 3)

    def verify(self, page, origin):
        calls = []
        writes = []
        job = {
            "id": "71",
            "title": "合成岗位",
            "status": 1,
            "editToken": 1,
            "archiveConfirmed": True,
            "latestParseStatus": 3,
            "latestParseQualityStatus": 1,
            "allowedTransitions": [2],
            "hasArchive": True,
        }
        benefits = ["底薪/提供", "绩效/按照销售额计算", "提成/提供", "底薪/4,000 元",
                    "无责任底薪/有责任底薪", "提成/计算规则：仅合成明细", "其他薪资构成/合成说明",
                    "餐补/不提供"]
        listing_job = {**job, "salaryMin": "4000", "salaryMax": "6000", "salaryCurrency": "CNY",
                       "salaryPeriod": 1, "companyName": "合成用人单位甲", "workCity": "合成城市",
                       "benefits": benefits, "updatedAt": "2026-12-15T03:00:00Z"}
        daily_job = {**job, "id": "72", "salaryMin": "200", "salaryMax": "200", "salaryCurrency": "CNY",
                     "salaryPeriod": 3, "companyName": "合成用人单位乙", "workCity": "合成城市"}
        publication_requests = []
        snapshot = {
            "id": "17", "rawText": "公共接口返回的岗位原文",
            "parsedJson": {"evidence": {"title": [{"label": "岗位名称"}]}},
        }
        attempt = {
            "id": "17", "attemptNo": 1, "status": 3, "snapshot": snapshot,
        }
        source = {
            "id": "3", "sourceSystem": "manual", "sourceVersion": "1",
            "selected": True, "attempts": [attempt], "extractionWarnings": [],
        }
        record = {
            "id": "1", "action": "合成操作记录", "createdBy": "测试人员",
            "createdAt": "2026-12-15T01:00:00Z", "reason": None,
        }
        result_by_path = {
            "health": {},
            "jobs": {"list": [listing_job, daily_job], "total": 2, "pageNo": 1, "pageSize": 20},
            "jobs/publish": [{"jobId": "71", "published": True}],
            "jobs/71": {"job": {**job, "benefits": benefits}, "details": {}},
            "job-portraits/71": {"state": 3, "conditions": [], "basicRequirements": []},
            "parsing/records/job/71/history": [source],
            "parsing/records/job/71/attempts/17/evidence": {
                "evidence": [{"field": "title", "quote": "公共接口返回的字段证据"}],
            },
            "operation-records/job/71": [record],
            "operation-records/resume/18": [record],
            "resumes": {"list": [], "total": 0, "pageNo": 1, "pageSize": 20},
            "resumes/18": {
                "id": "18", "fileName": "合成简历.pdf", "revision": 1, "status": 3,
                "confirmedAt": "2026-12-15T01:00:00Z", "talentId": "1",
            },
            "resumes/19": {
                "id": "19", "fileName": "自动入库.pdf", "revision": 1, "status": 3, "confirmedAt":"2026-12-15T01:00:00Z",
                "identityReviewPending": True,
                "identityMatchAllowed": True, "profile": {"basic": {"name": "待匹配的人才"}},
            },
            "talents/resume-ownership/19/recheck": {
                "id": "19", "fileName": "自动入库.pdf", "revision": 1, "status": 3, "confirmedAt":"2026-12-15T01:00:00Z",
                "identityReviewPending": True,
                "identityMatchAllowed": True, "profile": {"basic": {"name": "待匹配的人才"}},
            },
            "talents/resume-ownership/19/link": {
                "id":"19", "fileName":"自动入库.pdf", "revision":2, "status":3,
                "confirmedAt":"2026-12-15T01:00:00Z", "talentId":"52",
            },
            "parsing/records/resume/18/history": [{"id": "31", "status": 4, "hasSnapshot": False}],
            "talents?view=simple": {
                "list": [{"id": "52", "name": "合成关联人才"}], "total": 1, "pageNo": 1, "pageSize": 10,
            },
            "talents/resume-ownership/18/link": {
                "id": "18", "fileName": "合成简历.pdf", "revision": 2, "status": 3,
                "confirmedAt": "2026-12-15T01:00:00Z", "talentId": "52",
            },
            "talents": {"list": [], "total": 0, "pageNo": 1, "pageSize": 20},
            "talents/1": {"id": "1", "state": 1, "name": "合成人才", "version": 1, "jobSearchStatus": 1, "primaryResumeId": "18"},
            "talents/1/resumes": [],
            "talent-portraits/1/supplements": [],
            "talents/1/evidence": {"state": 2, "profileVersion": 2, "dimensions": [], "tags": [], "risks": [], "sourceNames": {}},
            "talent-portraits/1": {"state": 2, "profileVersion": 2, "dimensions": [], "strengths": []},
        }

        def reply(route):
            path = urlsplit(route.request.url).path.removeprefix("/v1/")
            query = parse_qs(urlsplit(route.request.url).query)
            if path == "talents" and query.get("view") == ["simple"]:
                self.assertEqual(query.get("linkableOnly"), ["true"])
                path = "talents?view=simple"
            if path == "jobs/publish":
                self.assertEqual(route.request.method, "POST")
                publication_requests.append(route.request.post_data_json)
            if path == "talents/1" and route.request.method == "PATCH":
                writes.append(route.request.post_data_json)
            if path == "parsing/records/job/71/history" and urlsplit(route.request.url).query == "view=sources":
                calls.append(path + "?view=sources")
                route.fulfill(json={"status": "ok", "msg": "", "data": [{**source, "jdText": "公共接口返回的岗位原文", "attempts": []}]})
                return
            calls.append(path)
            if path == "jobs/71/facts" and route.request.method == "PUT":
                body = route.request.post_data_json
                writes.append(body)
                job.update({partition: value for partition, value in body["recruiting"].items()})
                result = {"job": job, "details": {}}
                route.fulfill(json={"status": "ok", "msg": "", "data": result})
                return
            if path == "resumes/19/profile":
                if route.request.method != "PUT":
                    route.abort()
                    return
                writes.append(route.request.post_data_json)
            result = result_by_path.get(path, {"list": [], "total": 0, "pageNo": 1, "pageSize": 20})
            route.fulfill(json={"status": "ok", "msg": "", "data": result})

        page.route("**/v1/**", reply)
        page.goto(origin + "/jobs")
        star = page.locator('button[data-status-value="2"] svg').evaluate("el => el.innerHTML")
        grid = page.get_by_role("table", name="岗位记录", exact=True)
        row = grid.locator("tr[data-record-id='71']")
        checkbox = row.get_by_role("checkbox", name="选择 合成岗位，合成用人单位甲，合成城市", exact=True)
        daily_row = grid.locator("tr[data-record-id='72']")
        daily_checkbox = daily_row.get_by_role("checkbox", name="选择 合成岗位，合成用人单位乙，合成城市", exact=True)
        title = row.get_by_role("button", name="合成岗位", exact=True)
        expect(row.get_by_text("4,000–6,000 元/月", exact=True)).to_be_visible()
        expect(daily_row.get_by_text("200 元/日", exact=True)).to_be_visible()
        expect(row.get_by_text("底薪 · 绩效 · 提成", exact=True)).to_be_visible()
        expect(row.get_by_text("另 1 项", exact=True)).to_be_visible()
        expect(row.get_by_text("仅合成明细", exact=False)).to_have_count(0)
        expect(row.get_by_text("餐补", exact=False)).to_have_count(0)
        self.assertLess(abs(checkbox.bounding_box()["y"] - title.bounding_box()["y"]), 7)
        for key in ("check", "state", "update", "actions"):
            self.assertEqual(row.locator(f'td[data-column="{key}"]').evaluate("el => getComputedStyle(el).verticalAlign"), "top")
        row.locator("td[data-column='terms']").click()
        expect(checkbox).not_to_be_checked()
        checkbox.press("Space")
        expect(checkbox).to_be_checked()
        expect(daily_checkbox).not_to_be_checked()
        expect(page.get_by_text("已选择 1 个岗位", exact=True)).to_be_visible()
        expect(page.get_by_role("dialog", name="岗位详情")).to_have_count(0)
        page.get_by_role("button", name="批量发布", exact=True).click()
        expect(checkbox).not_to_be_checked()
        self.assertEqual(publication_requests, [{"jobs": [{"jobId": "71", "editToken": 1}]}])
        page.set_viewport_size({"width": 640, "height": 720})
        expect(checkbox).to_be_visible()
        self.assertLess(abs(checkbox.bounding_box()["y"] - title.bounding_box()["y"]), 24)
        page.set_viewport_size({"width": 1280, "height": 720})
        title.click()
        expect(checkbox).not_to_be_checked()
        drawer = page.get_by_role("dialog", name="岗位详情")
        expect(drawer.get_by_text("合成岗位").first).to_be_visible()
        page.wait_for_load_state("networkidle")
        self.assertNotIn("job-portraits/71", calls)
        self.assertFalse(any(path.startswith(("parsing/", "operation-records/")) for path in calls), calls)

        expect(drawer.get_by_role("button", name="更多操作", exact=True)).to_have_count(0)
        drawer.get_by_role("button", name="编辑招聘状态与缺口").click()
        drawer.get_by_role("button", name="保存此处", exact=True).click()
        expect(drawer.get_by_text("已更新招聘状态。")).to_be_visible()
        self.assertEqual(writes[0]["recruiting"]["status"], 1)
        self.assertEqual(writes[0]["editToken"], 1)
        self.assertNotIn("jobs/71/recruiting", calls)

        drawer.get_by_role("button", name="岗位画像", exact=True).click()
        page.wait_for_load_state("networkidle")
        self.assertIn("job-portraits/71", calls)
        self.assertNotIn("parsing/records/job/71/history", calls)

        calls.clear()
        drawer.get_by_role("button", name="岗位原文", exact=True).click()
        expect(drawer.get_by_text("公共接口返回的岗位原文")).to_be_visible()
        self.assertEqual(calls.count("parsing/records/job/71/history?view=sources"), 1)
        self.assertFalse(any("/attempts/" in path for path in calls), calls)
        self.assertNotIn("operation-records/job/71", calls)

        calls.clear()
        drawer.get_by_role("button", name="字段证据", exact=True).click()
        expect(drawer.get_by_text("公共接口返回的字段证据")).to_be_visible()
        page.wait_for_load_state("networkidle")
        self.assertNotIn("job-portraits/71", calls)
        self.assertNotIn("operation-records/job/71", calls)

        drawer.get_by_role("button", name="处理日志", exact=True).click()
        expect(drawer.get_by_text("合成操作记录")).to_be_visible()
        self.assertIn("operation-records/job/71", calls)

        calls.clear()
        page.goto(origin + "/resumes", wait_until="networkidle")
        tabs = page.get_by_role("group", name="简历管理状态")
        self.assertEqual(
            [button.inner_text().split()[0] for button in tabs.get_by_role("button").all()],
            ["全部简历", "待解析", "解析中", "已关联人才", "待核实身份", "解析失败"],
        )
        self.assertEqual(star, tabs.locator('button[data-status-value="3"] svg').evaluate("el => el.innerHTML"))
        page.goto(origin + "/resumes?id=18")
        resume = page.get_by_role("dialog", name="简历详情")
        expect(resume.get_by_text("合成简历.pdf").first).to_be_visible()
        page.wait_for_load_state("networkidle")
        self.assertFalse(any(path.startswith(("parsing/", "operation-records/")) for path in calls), calls)
        resume.get_by_role("button", name="处理日志", exact=True).click()
        expect(resume.get_by_text("合成操作记录")).to_be_visible()
        self.assertIn("operation-records/resume/18", calls)
        calls.clear()
        resume.get_by_role("button", name="简历原文", exact=True).click()
        page.wait_for_load_state("networkidle")
        self.assertIn("parsing/records/resume/18/history", calls)
        self.assertFalse(any("/attempts/" in path for path in calls), calls)
        self.assertNotIn("talents?view=simple", calls)

        resume.get_by_role("button", name="更改归属", exact=True).click()
        picker = page.get_by_role("dialog", name="更改归属")
        expect(picker.get_by_role("combobox", name="关联人才")).to_be_enabled()
        picker.get_by_role("combobox", name="关联人才").select_option("52")
        picker.get_by_role("button", name="保存归属", exact=True).click()
        expect(resume.get_by_text("人才归属已更新。")).to_be_visible()
        self.assertIn("talents?view=simple", calls)
        self.assertIn("talents/resume-ownership/18/link", calls)


        calls.clear()
        page.goto(origin + "/resumes?id=19")
        pending = page.get_by_role("dialog", name="简历详情")
        expect(pending.get_by_text("自动入库.pdf").first).to_be_visible()
        self.assertNotIn("resumes/19/profile", calls)
        pending.get_by_role("button", name="重新匹配人才", exact=True).click()
        expect(pending.get_by_text("重新匹配人才已完成。")).to_be_visible()
        self.assertIn("talents/resume-ownership/19/recheck", calls)
        expect(pending.get_by_role("button", name="重新查重", exact=True)).to_have_count(0)
        expect(pending.get_by_role("button", name="人工处理")).to_have_count(0)
        pending.get_by_role("button", name="关联人才", exact=True).click()
        picker = page.get_by_role("dialog", name="关联人才")
        picker.get_by_role("combobox", name="关联人才").select_option("52")
        picker.get_by_role("button", name="保存归属", exact=True).click()
        expect(pending.get_by_text("人才归属已更新。")).to_be_visible()
        self.assertIn("talents/resume-ownership/19/link", calls)
        self.assertNotIn("resumes/19/profile", calls)
        self.assertNotIn("resumes/19/review", calls)

        calls.clear()
        page.goto(origin + "/talents?id=1")
        talent = page.get_by_role("dialog", name="人才档案")
        expect(talent.get_by_role("button", name="人才档案", exact=True)).to_have_attribute("aria-pressed", "true")
        page.wait_for_load_state("networkidle")
        self.assertIn("talents/1", calls)
        self.assertFalse(any(path in calls for path in ("talent-portraits/1", "resumes/18", "talents/1/evidence", "talents/1/resumes")), calls)
        calls.clear()
        talent.get_by_role("button", name="关联简历", exact=True).click()
        expect(talent.get_by_text("暂无关联简历")).to_be_visible()
        expect(talent.get_by_role("button", name="管理补充事实")).to_have_count(0)
        self.assertIn("talents/1/resumes", calls)
        self.assertNotIn("talents/1/evidence", calls)
        self.assertEqual(
            [button.strip() for button in talent.get_by_role("button").all_text_contents()
             if button.strip() in {"人才档案", "人才画像", "关联简历", "补充事实", "来源与字段证据", "岗位对照"}],
            ["人才档案", "人才画像", "关联简历", "补充事实", "来源与字段证据"],
        )
        page.wait_for_load_state("networkidle")
        self.assertNotIn("talent-portraits/1", calls)
        self.assertNotIn("resumes/18", calls)
        talent.get_by_role("button", name="人才画像", exact=True).click()
        page.wait_for_load_state("networkidle")
        self.assertIn("talent-portraits/1", calls)
        self.assertIn("resumes/18", calls)
        self.assertNotIn("talents/1/evidence", calls)
        calls.clear()
        talent.get_by_role("button", name="来源与字段证据", exact=True).click()
        page.wait_for_load_state("networkidle")
        self.assertIn("talents/1/evidence", calls)
        self.assertNotIn("talent-portraits/1", calls)
        self.assertNotIn("resumes/18", calls)

        calls.clear()
        talent.get_by_role("button", name="补充事实", exact=True).click()
        expect(talent.get_by_text("暂无可补充事实。", exact=False)).to_be_visible()
        self.assertIn("talent-portraits/1/supplements", calls)
        self.assertNotIn("talents/1/resumes", calls)
        self.assertNotIn("talents/1/evidence", calls)
