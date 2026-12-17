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
    def test_drawers_request_only_the_active_tab_dependencies(self):
        self.run_workbench(self.verify)

    def test_resume_ownership_filter_and_create_talent(self):
        self.run_workbench(self.verify_resume_ownership)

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

    def verify_resume_ownership(self, page, origin):
        resume = {
            "id": "20", "fileName": "归属测试.pdf", "name": "合成档案",
            "revision": 4, "status": 3, "confirmedAt": "2026-12-15T01:00:00Z",
            "profile": {"basic": {"name": "合成档案"}},
            "talentReviewReason": "permission_required",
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
                }
            elif url.path == "/v1/resumes/20":
                result = resume
            elif url.path == "/v1/parsing/records/20/retry":
                resume.update(revision=5, status=1, latestTask={"id": "96", "status": 1})
                result = resume
            elif url.path == "/v1/parsing/records/resume/20/history":
                result = [resume["latestTask"]]
            elif url.path == "/v1/talents/resume-ownership/20/link":
                writes.append(route.request.post_data_json)
                resume.update(
                    revision=7, talentId="81", talentName="合成档案",
                    talentOutcome="new", talentConstructionPath="manual_review",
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
        page.get_by_role("option", name="未关联人才", exact=True).click()
        page.wait_for_load_state("networkidle")
        self.assertEqual(filters[-1], "false")
        page.get_by_role("button", name="合成档案", exact=True).click()
        detail = page.get_by_role("dialog", name="简历详情")
        detail.get_by_role("button", name="重新解析", exact=True).click()
        expect(detail.get_by_text("解析任务已提交。")).to_be_visible()
        detail.get_by_role("button", name="关闭面板", exact=True).click()
        expect(page.get_by_text("没有符合条件的简历")).to_be_visible()
        resume.update(revision=6, status=3, latestTask={"id": "96", "status": 3})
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
                "identityMatchAllowed": True, "profile": {"basic": {"name": "待匹配的人才"}},
            },
            "talents/resume-ownership/19/recheck": {
                "id": "19", "fileName": "自动入库.pdf", "revision": 1, "status": 3, "confirmedAt":"2026-12-15T01:00:00Z",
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
            ["全部简历", "待解析", "解析中", "已入库", "解析失败"],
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
