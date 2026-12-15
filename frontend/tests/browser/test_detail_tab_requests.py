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
        dist = Path(__file__).resolve().parents[2] / "dist"
        handler = partial(StaticWorkbench, directory=str(dist))
        with ThreadingHTTPServer(("127.0.0.1", 0), handler) as server:
            thread = Thread(target=server.serve_forever, daemon=True)
            thread.start()
            try:
                with sync_playwright() as playwright, playwright.chromium.launch(
                    channel="chrome", headless=True
                ) as browser:
                    self.verify(browser.new_page(), f"http://127.0.0.1:{server.server_port}")
            finally:
                server.shutdown()
                thread.join()

    def verify(self, page, origin):
        calls = []
        writes = []
        job = {
            "id": "71", "title": "合成岗位", "status": 1, "editToken": 1,
            "archiveConfirmed": True, "latestParseStatus": 3, "hasArchive": True,
        }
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
            "jobs": {"list": [], "total": 0, "pageNo": 1, "pageSize": 20},
            "jobs/71": {"job": job, "details": {}},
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
                "id": "19", "fileName": "自动待复核.pdf", "revision": 1, "status": 5,
                "identityMatchAllowed": True, "profile": {"basic": {"name": "待匹配的人才"}},
            },
            "talents/resume-ownership/19/recheck": {
                "id": "19", "fileName": "自动待复核.pdf", "revision": 1, "status": 5,
                "identityMatchAllowed": True, "profile": {"basic": {"name": "待匹配的人才"}},
            },
            "resumes/19/profile": {"id": "19", "fileName": "自动待复核.pdf", "revision": 2, "status": 5},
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
        page.goto(origin + "/jobs?id=71")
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
        expect(pending.get_by_text("自动待复核.pdf").first).to_be_visible()
        self.assertNotIn("resumes/19/profile", calls)
        pending.get_by_role("button", name="重新匹配人才", exact=True).click()
        expect(pending.get_by_text("重新匹配人才已完成。")).to_be_visible()
        self.assertIn("talents/resume-ownership/19/recheck", calls)
        expect(pending.get_by_role("button", name="重新查重", exact=True)).to_have_count(0)
        pending.get_by_role("button", name="人工处理", exact=True).click()
        disposition = page.get_by_role("dialog", name="人工处理")
        disposition.get_by_label("处理决定").select_option("defer")
        disposition.get_by_role("textbox", name="处理说明", exact=True).fill("待核对资料")
        disposition.get_by_role("button", name="保存处理决定", exact=True).click()
        expect(pending.get_by_text("处理结果已保存。")).to_be_visible()
        self.assertEqual(writes[-1], {
            "expectedRevision": 1, "reason": "待核对资料", "decision": "retain",
        })
        self.assertIn("resumes/19/profile", calls)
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
