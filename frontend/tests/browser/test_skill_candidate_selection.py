"""Exercise skill candidate selection against paged, synthetic API data."""

from functools import partial
from http.server import ThreadingHTTPServer
from pathlib import Path
from threading import Thread
from unittest import TestCase
from urllib.parse import parse_qs, urlsplit

from playwright.sync_api import expect, sync_playwright

from test_knowledge_workspaces import KnowledgeStatic


class SkillCandidateSelection(TestCase):
    def test_current_page_and_exact_filter_selection(self):
        dist = Path(__file__).resolve().parents[2] / "dist"
        handler = partial(KnowledgeStatic, directory=str(dist))
        with ThreadingHTTPServer(("127.0.0.1", 0), handler) as server:
            thread = Thread(target=server.serve_forever, daemon=True)
            thread.start()
            try:
                with sync_playwright() as pw, pw.chromium.launch(channel="chrome", headless=True) as browser:
                    self.verify(browser.new_page(), f"http://127.0.0.1:{server.server_port}")
            finally:
                server.shutdown()
                thread.join()

    def verify(self, page, origin):
        endpoint = "/v1/knowledge/operations/skill-candidates"
        decisions = []
        confirms = []

        def respond(route):
            url = urlsplit(route.request.url)
            query = parse_qs(url.query)
            if url.path == endpoint:
                total = 109 if not query.get("q") else 2
                size = int(query["pageSize"][0])
                start = (int(query["pageNo"][0]) - 1) * size
                data = {"total": total, "list": [
                    {"code": f"S{i}", "label": f"合成技能 {i}", "kind": "SKILL", "sources": [],
                     "state": 3, "jobCount": 0, "talentCount": 0}
                    for i in range(start + 1, min(start + size, total) + 1)
                ]}
            elif url.path == endpoint + "/batch-decisions":
                body = route.request.post_data_json
                decisions.append(body)
                data = {"applied": len(body["codes"]), "conflicts": []}
            else:
                data = {"status": {}}
            route.fulfill(json={"status": "ok", "data": data})

        def confirm(dialog):
            confirms.append(dialog.message)
            dialog.accept()

        page.route("**/v1/**", respond)
        page.on("dialog", confirm)
        page.goto(origin + "/knowledge/operations?tab=skills")
        view = page.get_by_role("region", name="技能候选审核")
        expect(view.get_by_role("heading", name="技能候选审核")).to_have_count(0)
        expect(view.get_by_role("link", name="运营总览")).to_have_count(0)
        expect(view.get_by_role("link", name="查看词条映射")).to_have_count(0)
        view.get_by_label("全选当前页").check()
        expect(view.get_by_text("已选 12 个")).to_be_visible()
        view.get_by_role("button", name="下一页").click()
        expect(view.get_by_label("选择合成技能 13", exact=True)).not_to_be_checked()
        expect(view.get_by_text("已选 12 个")).to_be_visible()
        view.get_by_role("button", name="上一页").click()
        expect(view.get_by_label("选择合成技能 1", exact=True)).to_be_checked()
        view.get_by_role("button", name="选择全部筛选结果（109）").click()
        expect(view.get_by_text("已选 109 个")).to_be_visible()
        view.get_by_label("搜索技能名称").fill("筛选后")
        view.get_by_role("button", name="搜索", exact=True).click()
        expect(view.get_by_text("已选 0 个")).to_be_visible()
        view.get_by_role("button", name="选择全部筛选结果（2）").click()
        expect(view.get_by_text("已选 2 个")).to_be_visible()
        view.get_by_role("button", name="批量采纳（2）").click()
        expect(view.get_by_text("已处理 2 / 2 个技能候选。")).to_be_visible()
        expect(view.get_by_text("已选 0 个")).to_be_visible()
        self.assertEqual(decisions, [{"codes": ["S1", "S2"], "action": "approve"}])
        self.assertIn("2 个技能候选", confirms[0])
