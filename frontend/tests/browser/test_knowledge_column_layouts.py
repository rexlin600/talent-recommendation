"""Browser coverage for draggable paginated tables in Knowledge Operations."""

from functools import partial
from http.server import ThreadingHTTPServer
from pathlib import Path
from threading import Thread
from unittest import TestCase
from urllib.parse import parse_qs, urlsplit

from playwright.sync_api import expect, sync_playwright

from test_knowledge_workspaces import KnowledgeStatic


class KnowledgeColumnLayouts(TestCase):
    def test_queues_and_binding_picker_share_the_column_interactions(self):
        dist = Path(__file__).resolve().parents[2] / "dist"
        with ThreadingHTTPServer(("127.0.0.1", 0), partial(KnowledgeStatic, directory=str(dist))) as server:
            runner = Thread(target=server.serve_forever, daemon=True)
            runner.start()
            try:
                with sync_playwright() as pw, pw.chromium.launch(channel="chrome", headless=True) as browser:
                    self.verify(browser.new_page(viewport={"width": 1530, "height": 920}), f"http://127.0.0.1:{server.server_port}")
            finally:
                server.shutdown()
                runner.join()

    def verify(self, page, origin):
        def respond(route):
            url = urlsplit(route.request.url)
            query = {key: values[0] for key, values in parse_qs(url.query).items()}
            if url.path.endswith("/overview"):
                data = {"catalogs": [], "status": {}}
            elif url.path.endswith("/sources"):
                source = {
                    "id": "61", "subjectType": "resume", "subjectId": "18", "owner": "合成简历",
                    "confirmed": True, "termKey": "test", "field": "岗位", "path": "records.0",
                    "original": "示例词", "catalog": "position", "status": query.get("status", "manual"),
                    "sense": "same-sense", "count": 1, "groupCount": 1, "groupToken": "example-token",
                    "revision": 3, "reason": "合成待审原因", "updatedAt": "2026-12-17 12:00:00",
                    "sourceCounts": {"resume": 1},
                }
                if query.get("status") == "pending":
                    source["automaticReview"] = [
                        {"code": "request_http", "count": 1, "httpStatus": 429,
                         "attemptedAt": "2026-12-17T03:30:00+00:00", "retryAt": "2026-12-17T04:00:00+00:00"}
                    ]
                data = {"list": [source], "total": 1}
            elif url.path.endswith("/directory"):
                item = {"catalog": "position", "reference": "ZW0000000001", "label": "管理词条",
                        "aliases": [], "state": int(query.get("state", 1)), "origin": 4, "revision": 1,
                        "updatedAt": "2026-12-17T00:00:00Z", "fields": {}, "relations": {}, "rules": [],
                        "childCount": 0}
                data = {"total": 1, "catalogs": {"position": 1}, "stateCounts": {"1": 1, "2": 0, "3": 0},
                        "list": [item]}
            elif url.path.endswith("/terms"):
                rows = [
                    {"reference": f"ZW{n:010}", "label": f"模拟绑定词 {n}", "description": "词条描述"}
                    for n in range(1, 7)
                ]
                idx = 5 if query.get("pageNo") == "2" else 0
                data = {"total": 6, "list": rows[idx:idx + 5]}
            else:
                data = {"status": "ok"}
            route.fulfill(json={"status": "ok", "data": data})

        def columns(table):
            return table.locator("thead th[draggable]").evaluate_all("nodes => nodes.map(node => node.dataset.column)")

        def edit_layout(table, moved_key, anchor_key, label):
            header = table.locator(f'th[data-column="{moved_key}"]')
            anchor = table.locator(f'th[data-column="{anchor_key}"]')
            expect(header).to_have_attribute("draggable", "true")
            handle = header.get_by_role("separator", name=f"调整{label}列宽")
            handle.scroll_into_view_if_needed()
            before = int(handle.get_attribute("aria-valuenow"))
            edge = handle.bounding_box()
            page.mouse.move(edge["x"] + edge["width"] / 2, edge["y"] + edge["height"] / 2)
            page.mouse.down()
            page.mouse.move(edge["x"] + edge["width"] / 2 + 40, edge["y"] + edge["height"] / 2, steps=5)
            page.mouse.up()
            resized = int(handle.get_attribute("aria-valuenow"))
            self.assertGreaterEqual(resized - before, 35)
            self.assertAlmostEqual(header.bounding_box()["width"], resized, delta=2)
            header.locator(".column-heading").drag_to(anchor, target_position={"x": 6, "y": 9})
            self.assertEqual(columns(table)[:2], [moved_key, anchor_key])
            return resized

        def inset(table, key):
            return tuple(table.locator(f'{tag}[data-column="{key}"]').first.evaluate(
                "node => getComputedStyle(node).paddingInlineStart"
            ) for tag in ("th", "td"))

        def grip_offset(table, key):
            return table.locator(f'th[data-column="{key}"]').evaluate(
                "th => th.querySelector('.column-grip').getBoundingClientRect().left - th.getBoundingClientRect().left"
            )

        page.route("**/v1/**", respond)
        page.goto(origin + "/knowledge/management?catalog=position&state=3")
        management = page.get_by_role("table", name="岗位词条")
        expect(management.get_by_text("管理词条", exact=True)).to_be_visible()
        management_inset = inset(management, "term")
        management_grip_offset = grip_offset(management, "term")
        self.assertEqual(management_inset, ("8px", "8px"))
        def offset(child, parent):
            return child.bounding_box()["x"] - parent.bounding_box()["x"]

        management_edge_offset = offset(management.locator("thead .column-grip").first, management)
        term = management.locator('td[data-column="term"]').first
        management_checkbox = management.get_by_role("checkbox", name="选择 管理词条")
        self.assertAlmostEqual(management.get_by_role("columnheader").first.bounding_box()["width"], 32, delta=1)
        management.get_by_role("checkbox", name="选择当前页", exact=True).check()
        expect(management_checkbox).to_be_checked()
        management_checkbox.uncheck()
        management_checkbox_offset = offset(management_checkbox, management)
        management_name_offset = offset(term.get_by_role("button", name="管理词条"), management_checkbox)
        def verify_readonly_selection(table):
            all_readonly = table.get_by_role("checkbox", name="当前列表不支持批量选择")
            readonly_row = table.get_by_role("checkbox", name="此行不可选择").first
            for box in (all_readonly, readonly_row):
                expect(box).to_be_visible()
                expect(box).to_be_disabled()
                expect(box).not_to_be_checked()
                self.assertEqual(box.evaluate("element => getComputedStyle(element).pointerEvents"), "none")
            leading_header = table.get_by_role("columnheader").first
            self.assertAlmostEqual(leading_header.bounding_box()["width"], 32, delta=1)
            expect(leading_header).not_to_have_attribute("draggable", "true")
            expect(leading_header.get_by_role("separator")).to_have_count(0)
            self.assertAlmostEqual(offset(table.locator("thead .column-grip").first, table), management_edge_offset, delta=1)
            self.assertAlmostEqual(offset(readonly_row, table), management_checkbox_offset, delta=1)

        for state in ("全部", "启用", "停用"):
            page.get_by_role("group", name="按启用状态筛选").get_by_role("button", name=state, exact=True).click()
            expect(management.get_by_text("管理词条", exact=True)).to_be_visible()
            if state == "全部":
                verify_readonly_selection(management)
            else:
                expect(management_checkbox).to_be_enabled()
                expect(management.get_by_role("checkbox", name="选择当前页")).to_be_enabled()
                self.assertAlmostEqual(management.get_by_role("columnheader").first.bounding_box()["width"], 32, delta=1)
            expect(page.get_by_role("group", name="待确认词条审核")).to_have_count(0)

        page.goto(origin + "/knowledge/operations")
        manual = page.get_by_role("table", name="待决词条列表")
        expect(manual.get_by_text("示例词", exact=True)).to_be_visible()
        self.assertEqual(inset(manual, "original"), management_inset)
        all_page = manual.get_by_role("checkbox", name="全选当前页")
        checkbox = manual.get_by_role("checkbox", name="选择 示例词")
        original = manual.locator('td[data-column="original"]').first
        expect(all_page).to_be_visible()
        self.assertEqual(manual.get_by_role("columnheader").count(), 5)
        self.assertAlmostEqual(manual.get_by_role("columnheader").first.bounding_box()["width"], 32, delta=1)
        self.assertAlmostEqual(offset(manual.locator("thead .column-grip").first, manual), management_edge_offset, delta=1)
        self.assertAlmostEqual(offset(checkbox, manual), management_checkbox_offset, delta=1)
        self.assertAlmostEqual(offset(original.locator("strong"), checkbox), management_name_offset, delta=1)
        self.assertAlmostEqual(offset(original.locator("small"), original.locator("strong")), 0, delta=1)
        original.locator("strong").click()
        expect(checkbox).to_be_checked()
        all_page.uncheck()
        expect(checkbox).not_to_be_checked()
        all_page.check()
        expect(checkbox).to_be_checked()
        checkbox.uncheck()
        expect(checkbox).not_to_be_checked()
        self.assertAlmostEqual(grip_offset(manual, "original"), management_grip_offset, delta=1)
        manual_width = edit_layout(manual, "reason", "original", "待审原因")
        expect(manual.locator("tbody td[data-column=reason]")).to_have_text("合成待审原因")
        expect(manual.get_by_role("checkbox", name="选择 示例词")).not_to_be_checked()
        page.reload()
        expect(manual.get_by_role("separator", name="调整待审原因列宽")).to_have_attribute("aria-valuenow", str(manual_width))
        self.assertEqual(columns(manual)[:2], ["reason", "original"])

        page.get_by_role("button", name="按来源", exact=True).click()
        expect(manual.get_by_text("示例词", exact=True)).to_be_visible()
        self.assertEqual(columns(manual)[0], "original")
        for edge in ("待自动处理", "已归一", "已忽略"):
            page.get_by_role("link", name=edge, exact=True).click()
            work = page.get_by_role("table", name="业务来源列表")
            expect(work.get_by_text("示例词", exact=True)).to_be_visible()
            verify_readonly_selection(work)
            self.assertEqual(inset(work, "original"), management_inset)
            expected = ["original", "source", "standard", "basis", "time"]
            if edge == "待自动处理":
                expected.insert(3, "automatic-review")
                receipt = work.locator("td[data-column='automatic-review']")
                expect(receipt.get_by_text("模型请求失败（HTTP 429）")).to_be_visible()
                expect(receipt.get_by_text("最近尝试", exact=False)).to_be_visible()
                expect(receipt.get_by_text("最早可重试", exact=False)).to_be_visible()
            self.assertEqual(columns(work), expected)
            expect(work.get_by_role("separator")).to_have_count(len(expected))
            page.get_by_role("button", name="按来源", exact=True).click()
            expect(work.get_by_role("columnheader", name="脱敏证据与判断依据")).to_be_visible()
            self.assertEqual(columns(work), expected)
            verify_readonly_selection(work)
            if edge == "待自动处理":
                source_width = edit_layout(work, "basis", "original", "脱敏证据与判断依据")
                page.reload()
                page.get_by_role("button", name="按来源", exact=True).click()
                expect(work.get_by_role("separator", name="调整脱敏证据与判断依据列宽")).to_have_attribute(
                    "aria-valuenow", str(source_width)
                )
                self.assertEqual(columns(work)[:2], ["basis", "original"])

        page.get_by_role("link", name="待人工决策", exact=True).click()
        page.get_by_role("button", name="按来源", exact=True).click()
        row = manual.get_by_role("row").filter(has_text="示例词")
        checkbox = row.get_by_role("checkbox", name="选择 示例词")
        checkbox.check()
        actions = page.get_by_role("group", name="批量处理")
        actions.get_by_role("button", name="绑定现有", exact=True).click()
        drawer = page.get_by_role("dialog", name="绑定现有")
        picker = drawer.get_by_role("table", name="相关知识库词条")
        expect(picker.get_by_role("radio", name="模拟绑定词 1", exact=True)).to_be_visible()
        self.assertEqual(inset(picker, "term"), management_inset)
        self.assertAlmostEqual(grip_offset(picker, "term"), management_grip_offset, delta=1)
        picker_width = edit_layout(picker, "code", "term", "编码")
        expect(picker.locator("tbody tr").first.locator("td[data-column=code]")).to_have_text("ZW0000000001")
        picker.get_by_role("radio", name="模拟绑定词 1", exact=True).check()
        expect(drawer.get_by_role("button", name="确认绑定现有 · 1 处")).to_be_enabled()
        viewport = drawer.get_by_role("region", name="标准词条搜索结果")
        viewport.evaluate("node => { node.scrollTop = node.scrollHeight }")
        expect(picker.get_by_role("radio", name="模拟绑定词 6", exact=True)).to_be_visible()
        page.keyboard.press("Escape")
        expect(drawer).to_be_visible()
        drawer.get_by_role("button", name="关闭面板").click()
        expect(drawer).to_have_count(0)
        expect(checkbox).to_be_checked()
        actions.get_by_role("button", name="绑定现有", exact=True).click()
        expect(picker.get_by_role("separator", name="调整编码列宽")).to_have_attribute("aria-valuenow", str(picker_width))
        self.assertEqual(columns(picker)[:2], ["code", "term"])
