"""The only supplement tab loads lazily and groups actions by source résumé."""

from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from threading import Thread
from unittest import TestCase
from urllib.parse import parse_qs, urlsplit

from playwright.sync_api import expect, sync_playwright


class TalentStatic(SimpleHTTPRequestHandler):
    def do_GET(self):
        if urlsplit(self.path).path == "/talents":
            self.path = "/index.html"
        super().do_GET()

    def log_message(self, *_args):
        pass


class SupplementSourceBrowserTest(TestCase):
    def test_supplement_tab_groups_sources_and_preserves_adoption_scope(self):
        dist = Path(__file__).resolve().parents[2] / "dist"
        handler = partial(TalentStatic, directory=str(dist))
        with ThreadingHTTPServer(("127.0.0.1", 0), handler) as server:
            thread = Thread(target=server.serve_forever, daemon=True)
            thread.start()
            try:
                with sync_playwright() as pw, pw.chromium.launch(
                    channel="chrome", headless=True
                ) as browser:
                    self.verify(browser.new_page(), f"http://127.0.0.1:{server.server_port}")
            finally:
                server.shutdown()
                thread.join()

    def verify(self, page, origin):
        suffix = "/v1/talent-portraits/1/supplements"
        calls, posts, resume_requests = [], [], []

        def resume(id, name, status=3):
            return {
                "resumeId": id, "status": status, "fileName": name, "channelCode": 100,
                "ingestMethod": 1, "updatedAt": "2026-12-15T02:15:00Z", "updatedBy": "测试",
                "isPrimary": id == "18", "fileAvailable": False, "revision": 1, "sha256": "a" * 64,
            }

        def choice(id, label):
            return {
                "resumeId": id, "recordId": "25", "sourceType": "resume_certificate",
                "revision": 1, "contentHash": "a" * 64, "label": label,
                "detail": "合成证书来源", "supplementId": None,
                "sourceFileName": "补充简历.pdf" if id == "19" else "另一补充简历.pdf",
            }

        def reply(route):
            url = urlsplit(route.request.url)
            if url.path == suffix:
                if route.request.method == "POST":
                    posts.append(route.request.post_data_json)
                    data = {**choice("19", "第二份简历证书"), "supplementId": "30"}
                else:
                    calls.append(parse_qs(url.query))
                    data = [choice("19", "第二份简历证书"), choice("20", "其他简历证书")]
            else:
                if url.path == "/v1/talents/1/resumes":
                    resume_requests.append(url.path)
                data = {
                    "/v1/talents/1": {"id": "1", "state": 1, "name": "合成人才",
                                      "version": 1, "jobSearchStatus": 1, "primaryResumeId": "18"},
                    "/v1/talents/1/resumes": [
                        resume("18", "主简历.pdf"), resume("19", "补充简历.pdf"),
                        resume("20", "另一补充简历.pdf"), resume("21", "待复核.pdf", 5),
                    ],
                    "/v1/talents": {"list": [], "total": 0, "pageNo": 1, "pageSize": 20},
                }.get(url.path, {})
            route.fulfill(json={"status": "ok", "data": data})

        page.route("**/v1/**", reply)
        page.goto(origin + "/talents?id=1")
        drawer = page.get_by_role("dialog", name="人才档案")
        expect(drawer).to_be_visible()
        self.assertEqual(calls, [])
        drawer.get_by_role("button", name="关联简历").click()
        table = drawer.get_by_role("table", name="关联简历列表")
        expect(table.get_by_role("row", name="主简历.pdf", exact=False)).to_be_visible()
        expect(table.get_by_role("button", name="管理补充事实")).to_have_count(0)
        self.assertEqual(calls, [])
        self.assertEqual(len(resume_requests), 1)
        drawer.get_by_role("button", name="补充事实", exact=True).click()
        expect(table).to_have_count(0)
        panel = drawer.get_by_role("region", name="补充事实采纳")
        expect(panel.get_by_role("link", name="补充简历.pdf", exact=True)).to_be_visible()
        expect(panel.get_by_role("link", name="另一补充简历.pdf", exact=True)).to_be_visible()
        expect(panel.get_by_text("第二份简历证书")).to_be_visible()
        expect(panel.get_by_text("其他简历证书")).to_be_visible()
        self.assertEqual(calls, [{}])
        self.assertEqual(len(resume_requests), 1)
        panel.get_by_role("button", name="采纳到画像").first.click()
        panel.get_by_label("采纳依据").fill("已核对合成证书")
        panel.get_by_role("button", name="确认采纳").click()
        expect(panel.get_by_text("已采纳", exact=True)).to_be_visible()
        self.assertEqual(len(posts), 1)
        self.assertEqual(posts[0]["resumeId"], "19")
        self.assertEqual(posts[0]["recordId"], "25")
        self.assertTrue(posts[0]["adopt"])
