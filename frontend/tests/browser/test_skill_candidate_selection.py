"""Verify scoped candidate review inside the existing Management directory."""

from functools import partial
from http.server import ThreadingHTTPServer
from pathlib import Path
from threading import Thread
from unittest import TestCase
from urllib.parse import parse_qs, urlsplit

from playwright.sync_api import expect, sync_playwright

from test_knowledge_workspaces import KnowledgeStatic


class SkillCandidateSelection(TestCase):
    def test_defaults_deep_link_page_actions_and_columns(self):
        dist = Path(__file__).resolve().parents[2] / "dist"
        with ThreadingHTTPServer(("127.0.0.1", 0), partial(KnowledgeStatic, directory=str(dist))) as server:
            thread = Thread(target=server.serve_forever, daemon=True)
            thread.start()
            try:
                with sync_playwright() as pw, pw.chromium.launch(channel="chrome", headless=True) as browser:
                    self.verify(browser.new_page(), f"http://127.0.0.1:{server.server_port}")
            finally:
                server.shutdown()
                thread.join()

    def verify(self, page, origin):
        management = "/v1/knowledge/management"
        operations = "/v1/knowledge/operations"
        requests = []
        lifecycle = {}
        long_label = "超长合成技能：" + "跨部门项目资料梳理与版本核对" * 5

        def respond(route):
            url = urlsplit(route.request.url)
            query = {k: v[0] for k, v in parse_qs(url.query).items()}
            body = route.request.post_data_json if route.request.method == "POST" else None
            requests.append((url.path, query, body))
            catalog = query.get("catalog", "position")
            pending = query.get("state") == "3"
            if url.path == "/v1/health":
                data = {"status": "ok"}
            elif url.path == management + "/directory":
                narrowed = bool(query.get("q") or query.get("origin") or query.get("evidence"))
                total = 21 if catalog == "skill" else 1
                if narrowed:
                    total = 2
                size = int(query["pageSize"])
                start = (int(query["pageNo"]) - 1) * size
                matching = range(start + 1, min(start + size, total) + 1)
                if query.get("reference"):
                    matching = [int(query["reference"].removeprefix("SK"))]
                    total = 1
                rows = [
                    {"catalog": catalog, "reference": f"SK{i}", "label": long_label if pending and i == 3 else f"合成词条 {i}",
                     "aliases": [], "state": int(query.get("state", 1)), "origin": 2, "revision": i,
                     "version": 1, "counts": {}, "updatedAt": "2026-12-17T00:00:00Z",
                     "fields": {"skill_kind": "SKILL"}, "relations": {}, "rules": [], "childCount": 0}
                    for i in matching
                ]
                if not pending:
                    rows = [row for row in rows if lifecycle.get((catalog, row["reference"]), row["state"]) == row["state"]]
                data = {"total": total, "list": rows, "stateCounts": {"1": 40, "2": 3, "3": 21},
                        "catalogs": {"position": 2, "skill": 21},
                        "skillKindCounts": {"SKILL": total} if catalog == "skill" else {}}
            elif url.path == management + "/entry":
                data = {"catalog": "skill", "reference": "SK3", "label": long_label, "aliases": [], "state": 3,
                        "origin": 2, "counts": {}, "revision": 3, "version": 1, "updatedAt": "2026-12-17T00:00:00Z",
                        "fields": {"skill_kind": "SKILL"}, "relations": {}, "rules": []}
            elif url.path == management + "/candidates/batch-preview":
                data = {"total": (2 if body["filters"] else 21), "token": "frozen-" + body["action"]}
            elif url.path == management + "/candidates/batch-decisions":
                if "token" in body:
                    data = {"applied": 1, "skipped": 1, "conflicts": [{"code": "SK2", "reason": "状态已变化"}]}
                else:
                    for ref in body["references"]:
                        if body["action"] in ("enable", "disable"):
                            lifecycle[(body["catalog"], ref)] = 1 if body["action"] == "enable" else 2
                    data = {"applied": len(body["references"]), "skipped": 0, "conflicts": []}
            elif url.path == management + "/terms":
                terms = [
                    {"reference": "UB1", "label": "标准技能", "qualifier": "SKILL", "description": "标准技能描述"},
                    {"reference": "UB2", "label": "标准工具", "qualifier": "TOOL"},
                    *[{"reference": f"UB{n}", "label": f"标准合并词 {n}", "qualifier": "SKILL"} for n in range(3, 7)],
                ]
                if query.get("q") == "业务别名":
                    terms = terms[:1]
                elif query.get("q") == "没有匹配":
                    terms = []
                term_page = int(query.get("pageNo", "1"))
                limit = int(query.get("pageSize", "5"))
                data = {"total": len(terms), "list": terms[(term_page - 1) * limit:term_page * limit]}
            elif url.path == operations + "/overview":
                data = {"catalogs": [], "status": {}}
            elif url.path == operations + "/sources":
                ordinary = {"id": "42", "subjectType": "resume", "subjectId": "3", "owner": "合成简历",
                            "confirmed": True, "termKey": "existing", "field": "技能", "path": "skills.0",
                            "original": "普通来源", "catalog": "skill", "status": "manual", "sense": "existing",
                            "count": 1, "revision": 3, "qualifiers": ["SKILL"]}
                mention = {**ordinary, "id": "43", "subjectType": "job", "subjectId": "8", "original": "待归一技能引用",
                           "path": "mention.SK2", "sense": "mention", "termKey": "mention", "sourceVersion": "v8"}
                data = {"list": [ordinary, mention], "total": 2} if catalog == "skill" else {"list": [], "total": 0}
            elif url.path == operations + "/mappings/decisions":
                data = {"requestKey": body["requestKey"], "applied": 1, "conflicts": [], "resumeCount": 0, "jobCount": 1}
            else:
                raise AssertionError((url.path, query))
            route.fulfill(json={"status": "ok", "data": data})

        page.route("**/v1/**", respond)
        page.goto(origin + "/knowledge/management")
        expect(page.get_by_role("button", name="岗位", exact=True)).to_have_attribute("aria-pressed", "true")
        expect(page.get_by_role("button", name="全部", exact=True)).to_have_attribute("aria-pressed", "true")
        expect(page.get_by_role("table", name="岗位词条")).to_be_visible()
        page.get_by_role("button", name="技能", exact=True).click()
        view = page.get_by_role("table", name="技能词条")
        expect(view.get_by_text("合成词条 1", exact=True)).to_be_visible()
        expect(page.get_by_role("group", name="待确认词条审核")).to_have_count(0)
        original_columns = view.locator("thead th[data-column]").all_text_contents()

        expect(page.get_by_role("button", name="查看技能候选", exact=True)).to_have_count(0)
        page.get_by_role("button", name="待确认", exact=True).click()
        expect(page.get_by_role("button", name="待确认", exact=True)).to_have_attribute("aria-pressed", "true")
        expect(view.get_by_role("checkbox", name="选择 合成词条 1", exact=True)).to_be_visible()
        self.assertEqual(view.locator("thead th[data-column]").all_text_contents(), original_columns)
        expect(page.get_by_role("heading", name="知识库管理")).to_be_visible()
        actions = page.locator("form.kb-toolbar").get_by_role("group", name="待确认词条审核")
        expect(actions.get_by_text("已选 0 条")).to_be_visible()
        for action in ("采纳", "停用", "合并到现有"):
            expect(actions.get_by_role("button", name=action, exact=True)).to_be_disabled()
        page.set_viewport_size({"width": 1530, "height": 920})
        toolbar_rects = page.locator("form.candidate-toolbar").evaluate("""
            form => Object.fromEntries([
                ['query', form.querySelector('button[type=submit], .directory-query-controls .kb-primary')],
                ['actions', form.querySelector('.candidate-batch-bar')],
                ['add', form.querySelector('.directory-add')],
            ].map(([key, element]) => [key, element.getBoundingClientRect().toJSON()]))
        """)
        self.assertGreater(toolbar_rects["actions"]["x"], toolbar_rects["query"]["right"])
        self.assertLess(toolbar_rects["actions"]["right"], toolbar_rects["add"]["x"])
        self.assertAlmostEqual(
            toolbar_rects["actions"]["y"] + toolbar_rects["actions"]["height"] / 2,
            toolbar_rects["query"]["y"] + toolbar_rects["query"]["height"] / 2,
            delta=4, msg=repr(toolbar_rects),
        )
        page.set_viewport_size({"width": 900, "height": 920})
        expect(actions.get_by_role("button", name="合并到现有")).to_be_visible()
        self.assertTrue(page.locator("form.candidate-toolbar").evaluate(
            """form => form.scrollWidth <= form.clientWidth + 1 &&
              form.querySelector('.directory-toolbar-actions').getBoundingClientRect().top >=
              form.querySelector('.directory-query-controls').getBoundingClientRect().bottom"""
        ))
        page.set_viewport_size({"width": 1280, "height": 720})
        long_term = view.get_by_role("button", name=long_label, exact=True)
        long_row = view.get_by_role("row").filter(has=page.get_by_role("button", name=long_label, exact=True))
        long_check = long_row.get_by_role("checkbox", name="选择 " + long_label)
        code = long_row.locator(".entry-code")
        expect(long_check).to_be_visible()
        check_box, name_box, code_box = long_check.bounding_box(), long_term.bounding_box(), code.bounding_box()
        self.assertLess(check_box["x"] + check_box["width"], name_box["x"])
        self.assertAlmostEqual(check_box["y"], name_box["y"], delta=4)
        self.assertAlmostEqual(code_box["x"], name_box["x"], delta=1)
        self.assertGreaterEqual(code_box["y"], name_box["y"] + name_box["height"] - 1)
        self.assertGreater(name_box["height"], 2 * float(long_term.evaluate("el => getComputedStyle(el).lineHeight").removesuffix("px")))
        self.assertGreaterEqual(int(long_term.evaluate("el => getComputedStyle(el).fontWeight")), 700)
        relations_cell = long_row.locator("td[data-column='relations']")
        relations_cell.click(position={"x": 42, "y": 16})
        expect(long_check).to_be_checked()
        expect(page.get_by_text("已选 1 条")).to_be_visible()
        relations_cell.click(position={"x": 42, "y": 16})
        expect(long_check).not_to_be_checked()
        code.click()
        expect(long_check).to_be_checked()
        expect(page.get_by_role("dialog")).to_have_count(0)
        long_term.click()
        expect(page.get_by_role("dialog", name=long_label)).to_be_visible()
        page.get_by_role("dialog", name=long_label).get_by_role("button", name="关闭面板").click()
        expect(long_check).to_be_checked()
        long_check.uncheck()
        page.get_by_label("选择当前页").check()
        expect(page.get_by_text("已选 10 条")).to_be_visible()
        expect(actions.get_by_role("button", name="采纳", exact=True)).to_be_enabled()
        expect(actions.get_by_role("button", name="合并到现有")).to_be_disabled()
        page.get_by_role("button", name="下一页").click()
        expect(view.get_by_role("checkbox", name="选择 合成词条 11", exact=True)).not_to_be_checked()
        expect(page.get_by_text("已选 0 条")).to_be_visible()
        view.get_by_role("checkbox", name="选择 合成词条 11", exact=True).check()
        expect(actions.get_by_role("button", name="合并到现有")).to_be_enabled()
        page.get_by_role("button", name="采纳", exact=True).click()
        modal = page.get_by_role("dialog", name="采纳词条")
        expect(modal.get_by_text("只更新知识库词条，不改变任何业务来源的归一状态。")).to_be_visible()
        modal.get_by_role("button", name="确认采纳").click()
        expect(modal).to_have_count(0)
        outcome = [request for request in requests if request[0].endswith("batch-decisions")][-1][2]
        self.assertEqual(outcome, {"catalog": "skill", "action": "approve", "references": ["SK11"], "revisions": {"SK11": 11}})

        page.get_by_label("知识来源").select_option("2")
        page.get_by_label("候选原文").select_option("missing")
        expect(view.get_by_text("合成词条 2", exact=True)).to_be_visible()
        expect(view.get_by_text("合成词条 3", exact=True)).to_have_count(0)
        self.assertTrue(any(q.get("origin") == "2" and q.get("evidence") == "missing" for _, q, _ in requests))
        expect(page.get_by_role("button", name="全部数据", exact=True)).to_have_count(0)
        view.get_by_role("checkbox", name="选择 合成词条 2", exact=True).check()
        actions.get_by_role("button", name="停用", exact=True).click()
        modal = page.get_by_role("dialog", name="停用词条")
        expect(modal.get_by_text("当前页所选 · 1 条")).to_be_visible()
        modal.get_by_role("button", name="确认停用").click()
        expect(page.get_by_text("已停用 1 条词条；未改变业务来源。")).to_be_visible()
        self.assertEqual([r for r in requests if r[0].endswith("batch-decisions")][-1][2],
                         {"catalog": "skill", "action": "reject", "references": ["SK2"], "revisions": {"SK2": 2}})
        self.assertFalse(any(path.endswith("batch-preview") for path, _, _ in requests))

        view.get_by_role("checkbox", name="选择 合成词条 2", exact=True).check()
        actions.get_by_role("button", name="合并到现有", exact=True).click()
        modal = page.get_by_role("dialog", name="合并到现有词条")
        target_table = modal.get_by_role("table", name="启用词条列表")
        target_query = modal.get_by_role("searchbox", name="搜索启用词条")
        confirm_merge = modal.get_by_role("button", name="确认合并到现有")
        expect(target_table.get_by_text("标准技能描述")).to_be_visible()
        self.assertEqual(target_table.locator("thead th[data-column]").all_text_contents(),
                         ["词条名称", "编码", "描述"])
        self.assertEqual(target_table.get_by_role("separator").count(), 3)
        expect(target_table.get_by_role("radio")).to_have_count(5)
        expect(target_table.get_by_role("radio", name="选择 标准工具")).to_be_disabled()
        target_table.get_by_role("cell", name="UB2", exact=True).click()
        expect(confirm_merge).to_be_disabled()
        previous_decisions = sum(path.endswith("batch-decisions") for path, _, _ in requests)
        target_table.get_by_role("cell", name="标准技能描述", exact=True).click()
        expect(target_table.get_by_role("radio", name="选择 标准技能", exact=True)).to_be_checked()
        expect(target_table.get_by_role("radio", name="选择 标准技能", exact=True)).to_be_focused()
        target_table.get_by_text("标准合并词 3", exact=True).click()
        expect(target_table.get_by_role("radio", name="选择 标准合并词 3")).to_be_checked()
        expect(target_table.get_by_role("radio", name="选择 标准技能", exact=True)).not_to_be_checked()
        target_table.get_by_role("cell", name="UB1", exact=True).click()
        expect(modal.get_by_text("已选目标：标准技能 · UB1")).to_be_visible()
        self.assertEqual(sum(path.endswith("batch-decisions") for path, _, _ in requests), previous_decisions)
        modal.get_by_role("button", name="下一页").click()
        expect(target_table.get_by_role("radio", name="选择 标准合并词 6")).to_be_visible()
        expect(modal.get_by_text("已选目标：标准技能 · UB1")).to_be_visible()
        expect(confirm_merge).to_be_enabled()
        self.assertTrue(target_query.evaluate("""
          input => {
            const event = new KeyboardEvent('keydown', { key: 'Enter', bubbles: true, cancelable: true, isComposing: true });
            input.dispatchEvent(event);
            return event.defaultPrevented;
          }
        """))
        target_query.fill("没有匹配")
        target_query.press("Enter")
        expect(target_table.get_by_role("radio")).to_have_count(0)
        expect(modal.get_by_text("没有匹配的启用词条。")).to_be_visible()
        expect(confirm_merge).to_be_disabled()
        target_query.fill("业务别名")
        modal.get_by_role("button", name="查询", exact=True).click()
        target_table.get_by_role("radio", name="选择 标准技能").check()
        confirm_merge.click()
        expect(modal).to_have_count(0)
        self.assertEqual([r for r in requests if r[0].endswith("batch-decisions")][-1][2],
                         {"catalog": "skill", "action": "merge", "references": ["SK2"],
                          "revisions": {"SK2": 2}, "targetReference": "UB1"})
        term_requests = [q for path, q, _ in requests if path == management + "/terms"]
        self.assertEqual([(q.get("pageNo"), q.get("pageSize"), q.get("q") or "") for q in term_requests],
                         [("1", "5", ""), ("2", "5", ""), ("1", "5", "没有匹配"), ("1", "5", "业务别名")])
        self.assertTrue(all(q.get("skillKind") == "SKILL" and q.get("catalog") == "skill" for q in term_requests))

        for state, action, label, refs in [
            ("1", "disable", "停用", ["SK1", "SK2"]),
            ("2", "enable", "启用", ["SK1", "SK2"]),
        ]:
            page.goto(origin + "/knowledge/management?catalog=skill&state=" + state)
            controls = page.get_by_role("group", name="词条状态操作")
            operation = controls.get_by_role("button", name=label, exact=True)
            expect(operation).to_be_disabled()
            first = view.get_by_role("row").filter(has=page.get_by_role("button", name="合成词条 1", exact=True))
            first.locator("td[data-column='relations']").click()
            expect(first.get_by_role("checkbox")).to_be_checked()
            view.get_by_role("checkbox", name="选择 合成词条 2", exact=True).check()
            expect(controls.get_by_text("已选 2 条")).to_be_visible()
            expect(page.get_by_role("button", name="新增技能", exact=True)).to_be_visible()
            before = len([r for r in requests if r[0].endswith("batch-decisions")])
            operation.click()
            dialog = page.get_by_role("dialog", name=label + "词条")
            expect(dialog.get_by_text("当前页所选 · 2 条")).to_be_visible()
            self.assertEqual(len([r for r in requests if r[0].endswith("batch-decisions")]), before)
            dialog.get_by_role("button", name="确认" + label, exact=True).click()
            expect(view.get_by_role("button", name="合成词条 1", exact=True)).to_have_count(0)
            expect(operation).to_be_disabled()
            self.assertEqual([r for r in requests if r[0].endswith("batch-decisions")][-1][2],
                             {"catalog": "skill", "action": action, "references": refs,
                              "revisions": {"SK1": 1, "SK2": 2}})
            controls.get_by_role("button", name="全选", exact=True).click()
            operation.click()
            expect(dialog.get_by_text("当前筛选全部结果（跨页） · 21 条")).to_be_visible()
            self.assertEqual([r for r in requests if r[0].endswith("batch-preview")][-1][2],
                             {"catalog": "skill", "action": action, "state": int(state), "filters": {}})
            dialog.get_by_role("button", name="取消", exact=True).click()
            expect(dialog).to_have_count(0)
            self.assertEqual(len([r for r in requests if r[0].endswith("batch-decisions")]), before + 1)

        page.locator("form.kb-toolbar").get_by_role("button", name="重置", exact=True).click()
        page.get_by_role("button", name="待确认", exact=True).click()
        expect(view.get_by_role("checkbox", name="选择 合成词条 1", exact=True)).to_be_visible()
        select_all = actions.get_by_role("button", name="全选", exact=True)
        expect(select_all).to_have_css(
            "font-size", actions.locator(".candidate-pick-count").evaluate("el => getComputedStyle(el).fontSize")
        )
        expect(select_all).to_have_css("border-top-width", "0px")
        expect(select_all).to_have_css("background-color", "rgba(0, 0, 0, 0)")
        select_all.press("Enter")
        expect(actions.get_by_text("已全选 21 条", exact=True)).to_be_visible()
        expect(view.get_by_role("checkbox", name="选择当前页")).to_be_checked()
        expect(view.get_by_role("checkbox", name="选择 合成词条 1", exact=True)).to_be_checked()
        expect(actions.get_by_role("button", name="合并到现有")).to_be_disabled()
        page.get_by_role("button", name="下一页").click()
        expect(view.get_by_role("checkbox", name="选择 合成词条 11", exact=True)).to_be_checked()
        expect(actions.get_by_text("已全选 21 条", exact=True)).to_be_visible()
        actions.get_by_role("button", name="取消全选", exact=True).click()
        expect(view.get_by_role("checkbox", name="选择 合成词条 11", exact=True)).not_to_be_checked()
        actions.get_by_role("button", name="全选", exact=True).click()
        page.get_by_label("知识来源").select_option("2")
        page.get_by_label("候选原文").select_option("missing")
        expect(view.get_by_text("合成词条 2", exact=True)).to_be_visible()
        expect(actions.get_by_text("已选 0 条", exact=True)).to_be_visible()
        actions.get_by_role("button", name="全选", exact=True).click()
        expect(actions.get_by_text("已全选 2 条", exact=True)).to_be_visible()
        actions.get_by_role("button", name="采纳", exact=True).click()
        modal = page.get_by_role("dialog", name="采纳词条")
        expect(modal.get_by_text("当前筛选全部结果（跨页） · 2 条")).to_be_visible()
        self.assertEqual([r for r in requests if r[0].endswith("batch-preview")][-1][2],
                         {"catalog": "skill", "action": "approve", "state": 3,
                          "filters": {"origin": 2, "evidence": "missing"}})
        modal.get_by_role("button", name="确认采纳", exact=True).click()
        expect(modal).to_have_count(0)
        expect(page.get_by_text("已采纳 1 条词条，1 条未处理；未改变业务来源。", exact=True)).to_be_visible()
        self.assertEqual([r for r in requests if r[0].endswith("batch-decisions")][-1][2],
                         {"catalog": "skill", "action": "approve", "token": "frozen-approve"})

        page.goto(origin + "/knowledge/operations?tab=skills&code=SK2")
        expect(page.get_by_role("heading", name="知识库管理")).to_be_visible()
        expect(view.get_by_role("checkbox", name="选择 合成词条 2")).to_be_visible()
        expect(view.get_by_role("row")).to_have_count(2)
        expect(page.get_by_role("button", name="解除定位")).to_be_visible()
        page.goto(origin + "/knowledge/operations?catalog=invalid")
        expect(page.get_by_role("button", name="岗位", exact=True)).to_have_attribute("aria-pressed", "true")
        expect(page.get_by_role("link", name="待人工决策", exact=True)).to_have_attribute("aria-current", "page")
        expect(page.get_by_role("columnheader", name="标准词条")).to_be_visible()
        with page.expect_request(lambda req: "/sources?" in req.url and "issue=ambiguous" in req.url and "grouped=0" in req.url):
            page.get_by_role("combobox", name="待审原因", exact=True).select_option("ambiguous")
        expect(page.get_by_role("button", name="按来源", exact=True)).to_have_attribute("aria-pressed", "true")
        self.assertFalse(any("/skill-candidates" in path for path, _, _ in requests))

        page.goto(origin + "/knowledge/operations?catalog=skill&candidateReference=SK2")
        expect(page.get_by_role("button", name="按来源", exact=True)).to_have_attribute("aria-pressed", "true")
        mention = page.get_by_role("checkbox", name="选择 待归一技能引用")
        expect(mention).to_be_enabled()
        self.assertTrue(any(q.get("candidateReference") == "SK2" and q.get("grouped") == "0" for _, q, _ in requests))
        mention.check()
        expect(page.get_by_role("checkbox", name="选择 普通来源")).to_be_disabled()
        expect(page.get_by_role("checkbox", name="全选当前页")).to_be_disabled()
        page.get_by_role("group", name="批量处理").get_by_role("button", name="忽略", exact=True).click()
        ignore = page.get_by_role("dialog", name="确认忽略")
        ignore.get_by_role("button", name="确认忽略 · 1 处").click()
        expect(ignore).to_have_count(0)
        result = [request for request in requests if request[0].endswith("/mappings/decisions")][-1][2]
        self.assertTrue(result["selectedOnly"])
        self.assertNotIn("group", result)
        self.assertEqual(result["items"], [{"id": "43", "sense": "mention", "revision": 3, "sourceVersion": "v8"}])
