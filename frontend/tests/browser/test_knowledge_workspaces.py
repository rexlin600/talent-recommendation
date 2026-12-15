"""Check knowledge management and operations through the two sidebar entries."""

import re
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from threading import Thread
from unittest import TestCase
from urllib.parse import parse_qs, urlsplit

from playwright.sync_api import expect, sync_playwright


class KnowledgeStatic(SimpleHTTPRequestHandler):
    def do_GET(self):
        if urlsplit(self.path).path.startswith("/knowledge"):
            self.path = "/index.html"
        super().do_GET()

    def log_message(self, *_args):
        pass


class KnowledgeWorkspaces(TestCase):
    def test_workspaces_fetch_only_their_active_content(self):
        dist = Path(__file__).resolve().parents[2] / "dist"
        handler = partial(KnowledgeStatic, directory=str(dist))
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
        calls = []
        management = "/v1/knowledge/management"
        operations = "/v1/knowledge/operations"

        queries = []
        creates = []
        decisions = []
        bulk_completed = False
        skill_candidate_processed = False
        source = {
            "id": "61", "subjectType": "resume", "subjectId": "18",
            "owner": "合成简历", "confirmed": True, "termKey": "synthetic-technique",
            "field": "技能", "path": "skills.0", "original": "合成工艺",
            "catalog": "skill", "status": "manual", "sense": "same-sense",
            "count": 2, "groupCount": 25, "groupToken": "fake-token", "revision": 3, "qualifiers": ["SKILL"],
            "context": "熟练掌握合成工艺", "sourceCounts": {"resume": 25},
            "suggestion": {"candidates": [{"label": "候选合成工艺", "reference": "SK001", "aliases": ["候选工艺别名"]}]},
        }
        entry = {
            "catalog": "position", "reference": "ZW000001", "label": "合成岗位词条",
            "aliases": ["岗位别名"], "state": 1, "origin": 4, "revision": 1, "version": 1,
            "updatedAt": "2026-12-15T02:15:00Z", "counts": {}, "fields": {"level_no": 1, "source": 100, "description": "合成岗位职责说明"},
            "childCount": 1,
            "relations": {
                "industry_json": {"catalog": "industry", "refs": ["HY000001"], "labels": ["合成行业"]},
            },
            "rules": [],
        }

        def reply(route):
            nonlocal bulk_completed, skill_candidate_processed
            path = urlsplit(route.request.url).path
            calls.append(path)
            queries.append(parse_qs(urlsplit(route.request.url).query))
            if path == operations + "/skill-candidates":
                candidate = {"code": "SK000001", "label": "无来源的合成技能候选", "kind": "METHOD",
                             "state": 3, "jobCount": 0, "talentCount": 0, "sources": []}
                enabled = queries[-1].get("includeUnlinked") == ["1"] and not skill_candidate_processed
                route.fulfill(json={"status": "ok", "data": {"total": int(enabled), "list": [candidate] if enabled else []}})
                return
            if path == operations + "/skill-candidates/SK000001/decisions":
                skill_candidate_processed = True
                self.assertEqual(route.request.post_data_json["action"], "approve")
                route.fulfill(json={"status": "ok", "data": {"code": "SK000001", "state": 1, "jobsUpdated": 0, "talentsQueued": 0}})
                return
            if path == management + "/directory" and route.request.method == "POST":
                creates.append(route.request.post_data_json)
                route.fulfill(json={"status": "ok", "data": {"reference": "SYNTH", "version": 1}})
                return
            if path == operations + "/mappings/decisions" and route.request.method == "POST":
                decisions.append(route.request.post_data_json)
                if decisions[-1].get("group"):
                    bulk_completed = True
                route.fulfill(json={"status": "ok", "data": {"applied": 24 if decisions[-1].get("group") else 1, "conflicts": []}})
                return
            if path == operations + "/sources" and queries[-1].get("status") == ["manual"]:
                if "sense" in queries[-1]:
                    rows = [{"same-sense": source, "other-sense": {**source, "sense": "other-sense", "termKey": "other", "id": "63", "catalog": "position"}}[queries[-1]["sense"][0]]]
                    if queries[-1]["sense"] == ["same-sense"]:
                        rows += [{**source, "id": "62", "subjectId": "19"}]
                    total = 25 if queries[-1]["sense"] == ["same-sense"] else 1
                elif queries[-1].get("grouped") == ["1"]:
                    other = {**source, "sense": "other-sense", "termKey": "other", "id": "63", "catalog": "position", "groupCount": 1}
                    rows = [other] if bulk_completed else [source, other]
                    total = len(rows)
                else:
                    rows = [{**source, "id": "62", "subjectId": "19"}]
                    total = 1
                route.fulfill(json={"status": "ok", "data": {"total": total, "list": rows}})
                return
            if path == operations + "/sources" and queries[-1].get("method") == ["judge"]:
                rows = [{**source, "catalog": "position", "reference": "ZW000001",
                         "label": "合成岗位词条", "status": "mapped", "method": "judge", "aliases": ["合成标准别名"], "sourceCounts": {"job": 2, "resume": 1}}]
                route.fulfill(json={"status": "ok", "data": {"total": 1, "list": rows}})
                return
            if path == management + "/directory" and queries[-1].get("source"):
                channel = int(queries[-1]["source"][0])
                record = {**entry, "fields": {"level_no": 1, "source": channel}}
                if queries[-1].get("catalog") == ["industry"]:
                    record.update(catalog="industry", label="筛选后行业", reference="HY-SOURCE",
                                  fields={"level_no": 1, "source": channel, "description": "行业描述"})
                route.fulfill(json={"status": "ok", "data": {"list": [record], "total": 1, "catalogs": {}}})
                return
            if path == management + "/directory" and queries[-1].get("parentCode") == ["ZW000001"]:
                child = {**entry, "childCount": 0, "label": "下级岗位", "reference": "ZW000002",
                         "state": 2, "fields": {"level_no": 2, "source": 10}, "relations": {"parent_code": {
                             "catalog": "position", "refs": ["ZW000001"], "labels": [entry["label"]],
                         }}, "rules": []}
                route.fulfill(json={"status": "ok", "data": {"list": [child], "total": 1, "catalogs": {}}})
                return
            if path == management + "/directory" and queries[-1].get("parentCode") == ["SKILL0"]:
                child = {**entry, "catalog": "skill", "reference": "SK-CHILD", "label": "合成下级技能",
                         "fields": {"skill_kind": "SKILL"}, "relations": {}, "rules": [], "childCount": 0}
                route.fulfill(json={"status": "ok", "data": {"list": [child], "total": 1, "catalogs": {}}})
                return
            if path == management + "/directory" and queries[-1].get("catalog") == ["skill"]:
                page_no = queries[-1].get("pageNo", ["1"])[0]
                kind = queries[-1].get("skillKind", [None])[0]
                counts = {"SKILL": 40, "TOOL": 10, "METHOD": 12, "EXPERIENCE": 11, "CONDITION": 2}
                total = counts[kind] if kind else sum(counts.values())
                items = [
                    {**entry, "reference": f"SKILL{n}", "catalog": "skill", "label": f"技能第{page_no}页 {n}", "state": 3,
                     "fields": {"skill_kind": kind or "SKILL", "level_no": 1, "description": "合成技能概念释义"}, "childCount": 1 if n == 0 else 0,
                     "relations": {"parent_code": {"catalog": "skill", "refs": ["SK-PARENT"], "labels": ["技能上级"]},
                                   "related_json": {"catalog": "skill", "refs": ["SK-RELATED"], "labels": ["合成关联技能"]}}, "rules": []}
                    for n in range(min(total, int(queries[-1]["pageSize"][0])))
                ]
                route.fulfill(json={"status": "ok", "data": {"list": items, "total": total,
                                                            "catalogs": {"skill": 75}, "skillKindCounts": counts}})
                return
            if path == management + "/directory" and queries[-1].get("catalog") in (["company"], ["language"], ["region"]):
                cat = queries[-1]["catalog"][0]
                common = {**entry, "catalog": cat, "rules": [], "childCount": 0}
                if cat == "company":
                    rows = [
                        {**common, "label": "合成企业甲", "reference": "9991", "fields": {"unified_code": "91330000SYNTHETIC0", "main_business": "合成企业主营业务"}, "relations": {"industry_json": {"catalog": "industry", "refs": ["HY-SYNTH"], "labels": ["合成相关行业"]}}},
                        {**common, "label": "合成企业乙", "reference": "9992", "fields": {}, "relations": {}},
                    ]
                elif cat == "language":
                    rows = [{**common, "label": "合成语言", "reference": "LA1", "fields": {"language_tag": "方言", "lookup_only": 1, "description": "合成语种说明"}, "childCount": 2, "relations": {
                        "parent_code": {"catalog": "language", "refs": ["LA4"], "labels": ["上级合成语言"]},
                        "direct_children": {"catalog": "language", "refs": ["LA2", "LA3"], "labels": ["下级合成语言甲", "下级合成语言乙"]},
                    }}]
                else:
                    rows = [{**common, "label": f"合成地区 {i}", "reference": str(i), "fields": {"level_no": i, "province_name": "合成省", "province_code": "990000", **({"city_name": "合成市", "city_code": "990100"} if i >= 2 else {}), **({"district_name": "合成区", "district_code": "990101"} if i == 3 else {})}, "relations": {}} for i in (1, 2, 3)]
                extra = {}
                if cat == "language":
                    extra["languageKinds"] = ["宏语言", "方言"]
                    usage = queries[-1].get("languageUsage", [""])[0]
                    scope = queries[-1].get("languageScope", [""])[0]
                    if usage or scope not in ("", "dialect"):
                        rows = []
                    tag = queries[-1].get("languageTag", [""])[0]
                    if tag:
                        rows = [r for r in rows if tag == r["fields"]["language_tag"]]
                route.fulfill(json={"status": "ok", "data": {"list": rows, "total": len(rows), "catalogs": {}, **extra}})
                return
            if path == management + "/directory" and queries[-1].get("catalog") == ["school"]:
                row = {**entry, "catalog": "school", "label": "合成院校", "reference": "12", "origin": 1,
                       "relations": {}, "fields": {"school_code": "SCH-CODE", "country_code": "CN",
                       "school_category": "普通高校", "school_level": "本科", "is_985": 1, "is_211": 0}}
                route.fulfill(json={"status": "ok", "data": {"list": [row], "total": 1, "catalogs": {}}})
                return
            if path == management + "/directory" and queries[-1].get("catalog") == ["major"]:
                major = {**entry, "catalog": "major", "label": "合成专业", "reference": "MA000001",
                         "childCount": 0, "fields": {"catalog_kind": "本科", "level_no": 1},
                         "relations": {"school_json": {"catalog": "school", "refs": [str(i) for i in range(1, 6)],
                             "labels": [f"合成院校{i}" for i in range(1, 6)]}}}
                route.fulfill(json={"status": "ok", "data": {"list": [major], "total": 1, "catalogs": {}}})
                return
            if path == management + "/directory" and queries[-1].get("catalog") == ["certificate"]:
                sample = {**entry, "catalog": "certificate", "reference": "9996", "label": "合成证书",
                          "aliases": ["证书别名"], "childCount": 0, "relations": {}, "rules": [],
                          "fields": {"concept_code": "CT0000000123", "issuer_name": "合成机构",
                                     "certificate_type": 2, "validity_months": None, "usage_scope": 2}}
                timed = {**sample, "reference": "9997", "label": "固定期限证书",
                         "fields": {**sample["fields"], "concept_code": "CT0000000124", "validity_months": 36}}
                weekly = {**sample, "reference": "9998", "label": "按天期限证书",
                          "fields": {**sample["fields"], "concept_code": "CT0000000125", "validity_days": 7}}
                route.fulfill(json={"status": "ok", "data": {"list": [sample, timed, weekly], "total": 3, "catalogs": {}}})
                return
            if path == management + "/directory" and queries[-1].get("catalog") in (["industry"], ["function"]):
                kind = queries[-1]["catalog"][0]
                spec = {**entry, "catalog": kind, "label": "行业合成词" if kind == "industry" else "职能合成词",
                        "fields": {"source": 100, "description": "合成行业描述"} if kind == "industry" else {"level_no": 2, "description": "合成职能描述"},
                        "relations": {
                            "parent_code": {"catalog": kind, "refs": ["PARENT-" + kind], "labels": ["合成上级"]},
                        }, "rules": [{"relation": "EQUIVALENT", "catalog": "function", "ref": "STANDARD-function", "label": "旧归一目标"}] if kind == "function" else []}
                route.fulfill(json={"status": "ok", "data": {"list": [spec], "total": 1, "catalogs": {}}})
                return
            data = {
                management + "/directory": {"list": [entry], "total": 1, "catalogs": {}},
                management + "/entry": entry,
                management + "/terms": {"list": [{"reference": "SK001", "label": "候选合成工艺", "qualifier": "SKILL"}], "total": 1},
                management + "/entry/history": [{
                    "action": "create", "at": "2026-12-15", "by": "测试员",
                    "method": "manual", "reason": "合成操作记录", "scope": "catalog",
                }],
                operations + "/overview": {"judgeMappedOccurrences": 8, "directMappedOccurrences": 5, "status": {"manual": {"occurrences": 25}}},
                operations + "/mappings/groups": {
                    "groups": [], "total": 0, "occurrenceCount": 0,
                },
            }.get(path, {"list": [], "total": 0, "pageNo": 1, "pageSize": 20})
            route.fulfill(json={"status": "ok", "data": data})

        page.route("**/v1/**", reply)

        def knowledge_calls():
            page.wait_for_load_state("networkidle")
            return [path for path in calls if path.startswith("/v1/knowledge/")]

        page.goto(origin + "/knowledge/management")
        expect(page.get_by_role("heading", name="知识库管理")).to_be_visible()
        expect(page.get_by_role("button", name="＋ 新增岗位")).to_be_visible()
        self.assertEqual(knowledge_calls(), [management + "/directory"])

        page.get_by_role("button", name="＋ 新增岗位").click()
        create_drawer = page.get_by_role("dialog")
        source_select = create_drawer.get_by_role("combobox", name="职位来源编号")
        expect(source_select).to_have_value("100")
        expect(source_select.locator('option[value="10"]')).to_have_text("10 · BOSS 直聘")
        create_drawer.get_by_role("button", name="关闭面板").click()
        expect(create_drawer).to_have_count(0)

        table = page.get_by_role("region", name="知识库词条列表")
        expect(table.get_by_role("columnheader")).to_have_text(
            ["标准词条", "别名", "词条关系", "词条来源", "状态", "描述"]
        )
        expect(page.get_by_role("button", name="列设置", exact=True)).to_have_count(0)
        assert table.get_by_role("columnheader").first.bounding_box()["height"] >= 35
        assert table.locator("th[draggable=true]").count() == 6
        assert table.get_by_role("separator").count() == 6
        term_cell = table.get_by_role("row").nth(1).get_by_role("cell").first
        expect(term_cell.get_by_role("button", name="合成岗位词条", exact=True)).to_be_visible()
        expect(term_cell.get_by_text("ZW000001", exact=True)).to_be_visible()
        expect(term_cell.get_by_text("合成岗位职责说明", exact=True)).to_have_count(0)
        expect(table.get_by_role("row").nth(1).get_by_role("cell").last).to_have_text("合成岗位职责说明")
        for label in ("关联行业", "下级"):
            expect(table.get_by_text(label, exact=True)).to_be_visible()
        for label in ("等价", "关联", "关联职能"):
            expect(table.get_by_text(label, exact=True)).to_have_count(0)
        self.assertEqual(knowledge_calls(), [management + "/directory"])
        table.get_by_role("button", name="查看合成岗位词条的1个下级岗位").click()
        expect(table.get_by_text("从属", exact=True)).to_be_visible()
        expect(table.get_by_text("下级岗位", exact=True)).to_be_visible()
        expect(table.get_by_role("row").nth(1).get_by_role("cell").first.get_by_text("ZW000002", exact=True)).to_be_visible()
        expect(table.get_by_role("cell", name="BOSS 直聘", exact=True)).to_be_visible()
        expect(table.get_by_role("cell", name="停用", exact=True)).to_be_visible()
        page.get_by_role("button", name="返回上一级").click()
        expect(table.get_by_role("columnheader", name="岗位层级")).to_have_count(0)
        for heading in ("招聘渠道", "上级职位编码", "归一职位编码"):
            expect(table.get_by_role("columnheader", name=heading, exact=False)).to_have_count(0)
        expect(table.get_by_role("columnheader", name="词条来源", exact=True)).to_be_visible()
        expect(table.get_by_role("columnheader", name="状态", exact=True)).to_be_visible()
        expect(table.get_by_role("cell", name="其他", exact=True)).to_be_visible()
        expect(table.get_by_role("cell", name="100 · 其他", exact=True)).to_have_count(0)
        expect(table.get_by_role("cell", name="启用", exact=True)).to_be_visible()
        expect(table.get_by_text("人工维护", exact=True)).to_have_count(0)
        expect(page.get_by_role("checkbox", name="未被引用")).to_have_count(0)
        search_box = page.locator("label.kb-search").filter(has=page.get_by_label("搜索知识库"))
        self.assertAlmostEqual(search_box.bounding_box()["width"], 300, delta=1)
        page.set_viewport_size({"width": 1440, "height": 720})
        self.assertAlmostEqual(search_box.bounding_box()["width"], 300, delta=1)
        page.set_viewport_size({"width": 320, "height": 720})
        self.assertLessEqual(search_box.bounding_box()["width"], 300)
        self.assertGreater(search_box.bounding_box()["width"], 150)
        page.set_viewport_size({"width": 1280, "height": 720})
        source_filter = page.get_by_label("职位来源", exact=True)
        expect(source_filter).to_have_value("")
        expect(page.get_by_label("知识来源", exact=True)).to_have_count(0)
        for code, name in (("10", "BOSS 直聘"), ("11", "58 同城"), ("100", "其他")):
            expect(source_filter.locator(f'option[value="{code}"]')).to_have_text(name)
            source_filter.select_option(code)
            expect(table.get_by_role("cell", name=name, exact=True)).to_be_visible()
            self.assertEqual(queries[-1]["source"], [code])
            self.assertNotIn("origin", queries[-1])
            self.assertEqual(queries[-1]["pageNo"], ["1"])
        page.get_by_role("button", name="重置", exact=True).click()
        expect(source_filter).to_have_value("")
        knowledge_calls()
        self.assertNotIn("source", queries[-1])

        expect(table.get_by_text("BOSS 直聘", exact=True)).to_have_count(0)

        expect(table.get_by_text("岗位族", exact=True)).to_have_count(0)
        expect(table.get_by_text("层级 2", exact=True)).to_have_count(0)
        expect(table.get_by_text("具体岗位", exact=True)).to_have_count(0)
        expect(table.get_by_role("button", name="查看合成岗位词条的1个下级岗位")).to_be_visible()
        self.assertNotIn("parentCode", queries[-1])

        calls.clear()
        page.get_by_role("button", name="合成岗位词条", exact=True).click()
        drawer = page.get_by_role("dialog")
        expect(drawer.get_by_role("heading", name="基础信息")).to_be_visible()
        expect(drawer.get_by_role("heading", name="别名", exact=True)).to_be_visible()
        expect(drawer.get_by_role("button", name="归一合并")).to_have_count(0)
        expect(drawer.get_by_role("heading", name="知识关系")).to_be_visible()
        expect(drawer.get_by_text("岗位别名", exact=True)).to_be_visible()
        expect(drawer.get_by_text("100 · 其他", exact=True)).to_be_visible()
        expect(drawer.get_by_role("button", name="合成行业")).to_be_visible()
        self.assertEqual(knowledge_calls(), [management + "/entry"])
        calls.clear()
        expect(drawer.get_by_role("button", name="业务来源")).to_have_count(0)
        expect(page.get_by_role("columnheader", name="业务引用", exact=False)).to_have_count(0)
        self.assertEqual(knowledge_calls(), [])
        drawer.get_by_role("button", name="操作记录").click()
        expect(drawer.get_by_text("合成操作记录")).to_be_visible()
        self.assertEqual(knowledge_calls(), [management + "/entry/history"])
        page.keyboard.press("Escape")
        expect(drawer).to_have_count(0)

        calls.clear()
        directory_nav = page.get_by_role("complementary", name="知识库分类")
        directory_nav.get_by_role("button", name="行业", exact=True).click()
        expect(page.get_by_role("table", name="行业词条").get_by_role("button", name="合成上级")).to_be_visible()
        expect(table.get_by_role("columnheader", name="上级行业编码")).to_have_count(0)
        expect(table.get_by_role("columnheader", name="招聘渠道", exact=False)).to_have_count(0)
        expect(table.get_by_text("其他", exact=True)).to_be_visible()
        industry_source = page.get_by_role("combobox", name="行业来源")
        expect(industry_source.get_by_role("option", name="全部行业来源")).to_have_count(1)
        industry_source.select_option(label="其他")
        expect(table.get_by_text("筛选后行业", exact=True)).to_be_visible()
        self.assertEqual(queries[-1].get("source"), ["100"])
        self.assertNotIn("origin", queries[-1])
        industry_source.select_option("")
        directory_nav.get_by_role("button", name="职能", exact=True).click()
        function_table = page.get_by_role("table", name="职能词条")
        expect(function_table.get_by_role("button", name="合成上级", exact=True)).to_be_visible()
        expect(function_table.get_by_role("button", name="旧归一目标", exact=True)).to_be_visible()
        expect(function_table.get_by_text("合成职能描述", exact=True)).to_be_visible()
        self.assertEqual(function_table.get_by_role("columnheader").all_text_contents(),
                         ["标准词条 / 编码", "别名", "词条关系", "词条来源", "状态", "描述"])
        expect(table.get_by_role("columnheader", name="层级", exact=True)).to_have_count(0)

        directory_nav = page.get_by_role("complementary", name="知识库分类")
        directory_nav.get_by_role("button", name="企业", exact=True).click()
        expect(table.get_by_role("columnheader", name="属性")).to_have_count(0)
        company_table = page.get_by_role("table", name="企业词条")
        self.assertEqual(company_table.get_by_role("columnheader").all_text_contents(),
                         ["企业名称 / 统一社会信用代码", "别名", "词条关系", "词条来源", "状态", "主营业务"])
        for text in ("91330000SYNTHETIC0", "合成相关行业", "合成企业主营业务"):
            expect(company_table.get_by_text(text, exact=True)).to_be_visible()
        expect(company_table.get_by_text("HY-SYNTH", exact=True)).to_have_count(0)
        expect(company_table.get_by_role("columnheader", name="所属行业编码")).to_have_count(0)
        expect(company_table.get_by_role("columnheader", name="更新时间")).to_have_count(0)
        expect(table.get_by_text("9991", exact=True)).to_have_count(0)
        expect(table.get_by_text("9992", exact=True)).to_have_count(0)
        directory_nav.get_by_role("button", name="证书", exact=True).click()
        certificate_table = page.get_by_role("table", name="证书词条")
        expect(certificate_table.get_by_text("CT0000000123", exact=True)).to_be_visible()
        expect(certificate_table.get_by_text("9996", exact=True)).to_have_count(0)
        expect(certificate_table.get_by_text("待核实", exact=True)).to_be_visible()
        expect(certificate_table.get_by_text("3 年", exact=True)).to_be_visible()
        expect(certificate_table.get_by_text("1 周", exact=True)).to_be_visible()
        expect(certificate_table.get_by_text("专业认证", exact=True).first).to_be_visible()
        expect(certificate_table.get_by_role("cell").filter(has_text="合成证书CT0000000123").get_by_text("专业认证")).to_have_count(0)
        expect(certificate_table.get_by_text("合成机构", exact=True).first).to_be_visible()
        self.assertEqual(certificate_table.get_by_role("columnheader").all_text_contents(),
                         ["标准词条 / 编码", "证书类型 / 颁发机构", "有效期", "别名", "词条关系", "词条来源", "状态", "描述"])
        directory_nav.get_by_role("button", name="语言", exact=True).click()
        expect(table.get_by_role("button", name="合成语言", exact=True)).to_be_visible()
        language_table = page.get_by_role("table", name="语言词条")
        self.assertEqual(language_table.get_by_role("columnheader").all_text_contents(),
                         ["标准词条 / 编码", "别名", "语种", "词条关系", "词条来源", "状态", "描述"])
        for label in ("从属", "下级", "方言", "合成语种说明"):
            expect(language_table.get_by_text(label, exact=True)).to_be_visible()
        expect(language_table.get_by_role("button", name="上级合成语言", exact=False)).to_be_visible()
        for child in ("下级合成语言甲", "下级合成语言乙"):
            expect(language_table.get_by_role("button", name=child, exact=True)).to_be_visible()
        for label in ("标准引用", "关联", "更新时间"):
            expect(language_table.get_by_text(label, exact=True)).to_have_count(0)
        expect(page.get_by_label("知识来源")).to_have_count(0)
        expect(page.get_by_role("combobox", name="语言范围")).to_have_count(0)
        expect(language_table.get_by_text("仅供检索", exact=True)).to_be_visible()
        language_filter = page.get_by_role("combobox", name="语种筛选")
        expect(language_filter.locator("option").first).to_have_text("全部语种")
        language_filter.select_option("标准语")
        expect(language_table.get_by_role("button", name="合成语言", exact=True)).to_have_count(0)
        self.assertEqual(queries[-1].get("languageTag"), ["标准语"])
        language_filter.select_option("方言")
        expect(language_table.get_by_role("button", name="合成语言", exact=True)).to_be_visible()
        directory_nav.get_by_role("button", name="地区", exact=True).click()
        for label in ("省级", "市级", "区级"):
            expect(table.get_by_text(label, exact=True)).to_be_visible()
        region_table = page.get_by_role("table", name="地区词条")
        self.assertEqual(region_table.get_by_role("columnheader").all_text_contents(),
                         ["标准词条 / 编码", "行政区划级别", "省", "市", "区", "别名", "词条关系", "状态"])
        expect(region_table.get_by_text("990101", exact=True)).to_be_visible()
        expect(region_table.get_by_text("更新时间", exact=True)).to_have_count(0)
        expect(region_table.get_by_text("状态与来源", exact=True)).to_have_count(0)
        expect(page.get_by_role("combobox", name="知识来源")).to_have_count(0)
        self.assertNotIn("origin", queries[-1])
        directory_nav.get_by_role("button", name="学校", exact=True).click()
        school = page.get_by_role("table", name="学校词条")
        expect(school.get_by_role("button", name="合成院校", exact=True)).to_be_visible()
        self.assertEqual(school.get_by_role("columnheader").all_text_contents(),
                         ["标准词条 / 编码", "别名", "属性", "院校类别", "办学层次",
                          "是否 985", "是否 211", "是否双一流", "词条来源", "状态"])
        for value in ("SCH-CODE", "普通高校", "本科", "是", "否", "公开标准"):
            expect(school.get_by_text(value, exact=True)).to_be_visible()
        expect(school.get_by_role("cell").nth(7)).to_have_text("—")

        calls.clear()

        page.get_by_role("link", name="前往知识库运营 →").click()
        expect(page.get_by_role("columnheader", name="操作", exact=True)).to_be_visible()
        expect(page.get_by_role("region", name="当前词条决策")).to_have_count(0)
        left = page.get_by_role("navigation", name="选择知识库").bounding_box()
        right = page.locator("#governance-content").bounding_box()
        pager = page.locator('[aria-label="决策列表分页"]').bounding_box()
        search = page.get_by_role("searchbox", name="搜索原词或来源").locator("..")
        self.assertAlmostEqual(left["y"] + left["height"], right["y"] + right["height"], delta=2)
        self.assertAlmostEqual(pager["y"] + pager["height"], right["y"] + right["height"], delta=2)
        self.assertAlmostEqual(right["y"] + right["height"], page.viewport_size["height"] - 22, delta=2)
        self.assertGreater(search.bounding_box()["width"], 260)
        self.assertEqual(search.evaluate("el => getComputedStyle(el).borderTopStyle"), "solid")
        expect(page.get_by_role("group", name="列表视图").get_by_role("button", name="按词条")).to_have_attribute("aria-pressed", "true")
        self.assertIn(operations + "/overview", knowledge_calls())
        self.assertFalse(any(q.get("groupMembers") == ["1"] for q in queries))
        calls.clear()
        page.get_by_role("link", name="待自动处理", exact=True).click()
        expect(page.get_by_text("暂无待自动处理词条。")).to_be_visible()
        self.assertEqual(knowledge_calls(), [operations + "/sources"])
        self.assertEqual(queries[-1]["status"], ["pending"])
        self.assertEqual(queries[-1]["termSummary"], ["1"])
        page.get_by_role("button", name="按来源", exact=True).click()
        expect(page.get_by_label("来源类型")).to_be_visible()
        expect(page.get_by_text("暂无待自动处理词条。")).to_be_visible()
        self.assertNotIn("termSummary", queries[-1])
        page.get_by_role("button", name="按词条", exact=True).click()
        expect(page.get_by_text("暂无待自动处理词条。")).to_be_visible()
        self.assertEqual(queries[-1]["termSummary"], ["1"])

        calls.clear()
        page.get_by_role("link", name="已归一", exact=True).click()
        expect(page.get_by_label("归一渠道")).to_be_visible()
        self.assertEqual(knowledge_calls(), [operations + "/sources"])
        self.assertEqual(queries[-1]["status"], ["mapped"])
        calls.clear()
        page.get_by_label("归一渠道").select_option("judge")
        expect(page.get_by_role("button", name="合成岗位词条")).to_be_visible()
        expect(page.get_by_text("别名：合成标准别名", exact=True)).to_be_visible()
        expect(page.get_by_text("岗位 2 处、简历 1 处", exact=True)).to_be_visible()
        self.assertEqual(knowledge_calls(), [operations + "/sources"])
        self.assertEqual((queries[-1]["status"], queries[-1]["method"]), (["mapped"], ["judge"]))

        calls.clear()
        page.get_by_role("button", name="合成岗位词条").click()
        expect(drawer.get_by_role("button", name="业务来源")).to_be_visible()
        self.assertEqual(knowledge_calls(), [management + "/entry"])
        calls.clear()
        drawer.get_by_role("button", name="业务来源").click()
        self.assertEqual(knowledge_calls(), [operations + "/sources"])
        self.assertEqual(queries[-1]["reference"], ["ZW000001"])
        page.keyboard.press("Escape")
        expect(drawer).to_have_count(0)

        calls.clear()
        page.get_by_label("归一渠道").select_option("direct")
        expect(page.get_by_role("navigation", name="按处理状态查看来源").get_by_role("link")).to_have_count(4)
        expect(page.get_by_role("link", name="已归一", exact=True)).to_have_attribute("aria-current", "page")
        self.assertEqual(knowledge_calls(), [operations + "/sources"])
        self.assertEqual((queries[-1]["status"], queries[-1]["method"]), (["mapped"], ["direct"]))

        calls.clear()
        page.get_by_role("link", name="已忽略", exact=True).click()
        expect(page.get_by_text("暂无已忽略记录。")).to_be_visible()
        self.assertEqual(knowledge_calls(), [operations + "/sources"])
        self.assertEqual(queries[-1]["status"], ["ignored"])

        calls.clear()
        page.get_by_role("link", name="待人工决策", exact=True).click()
        expect(page.get_by_role("button", name="按词条", exact=True)).to_be_visible()
        catalog_bar = page.get_by_role("navigation", name="选择知识库")
        catalog_bar.get_by_role("link", name="技能", exact=True).click()
        expect(catalog_bar.get_by_role("link", name="技能", exact=True)).to_have_attribute("aria-current", "page")
        skill_row = page.get_by_role("row").filter(has_text="候选合成工艺").filter(has_text="技能")
        expect(skill_row.get_by_text("别名：候选工艺别名", exact=True)).to_be_visible()
        for caption in ("新增", "绑定现有", "忽略"):
            expect(skill_row.get_by_role("button", name=caption, exact=True)).to_be_visible()
        expect(page.get_by_role("region", name="当前词条决策")).to_have_count(0)
        skill_row.get_by_role("button", name="新增", exact=True).click()
        action_panel = page.get_by_role("region", name="当前词条决策")
        expect(action_panel.get_by_label("标准名称")).to_be_visible()
        skill_row.get_by_role("button", name="绑定现有", exact=True).click()
        expect(action_panel).to_have_count(1)
        expect(action_panel.get_by_label("标准名称")).to_have_count(0)
        expect(action_panel.get_by_text("本次处理 25 处")).to_be_visible()
        expect(action_panel.get_by_role("checkbox", name="包含来源 62")).to_have_count(0)
        knowledge_calls()
        self.assertTrue(any(q.get("catalog") == ["skill"] and q.get("status") == ["manual"] for q in queries))
        action_panel.get_by_role("button", name="核对来源", exact=True).click()
        expect(action_panel.get_by_role("checkbox", name="包含来源 62")).to_be_visible()
        action_panel.get_by_role("button", name="查看各库同名词").click()
        expect(catalog_bar.get_by_role("link", name="全部知识库", exact=True)).to_have_attribute("aria-current", "page")
        expect(action_panel).to_have_count(0)
        knowledge_calls()
        self.assertTrue(any(q.get("q") == ["合成工艺"] and q.get("grouped") == ["1"] and "catalog" not in q for q in queries))
        skill_row.get_by_role("button", name="绑定现有", exact=True).click()
        action_panel.get_by_role("button", name="核对来源", exact=True).click()
        expect(action_panel.get_by_role("checkbox", name="包含来源 62")).to_be_visible()
        self.assertTrue(any(q.get("groupMembers") == ["1"] and q.get("sense") == ["same-sense"] for q in queries))
        url = page.url
        page.get_by_role("checkbox", name="包含来源 62").uncheck()
        expect(page.get_by_text("本次处理 24 处")).to_be_visible()
        expect(page.get_by_role("radio", name="暂缓", exact=True)).to_have_count(0)
        page.get_by_role("radio", name="候选合成工艺", exact=False).check()
        alias_option = page.get_by_role("checkbox", name="将当前词加入该标准词条的别名")
        expect(alias_option).not_to_be_checked()
        alias_option.check()
        page.get_by_role("button", name="确认绑定现有 · 24 处").click()
        expect(page.get_by_text("已处理 24 处。")).to_be_visible()
        expect(page.get_by_role("region", name="当前词条决策")).to_have_count(0)
        expect(page.get_by_role("dialog")).to_have_count(0)
        self.assertEqual(page.url, url)
        self.assertEqual(decisions[0]["action"], "bind")
        self.assertTrue(decisions[0]["publishAlias"])
        self.assertEqual(decisions[0]["items"], [])
        self.assertEqual(decisions[0]["group"], {"sense": "same-sense", "token": "fake-token", "excludeIds": ["62"]})
        self.assertTrue(decisions[0]["selectedOnly"])

        page.get_by_role("button", name="按来源", exact=True).click()
        page.get_by_label("来源类型").select_option("resume")
        page.get_by_label("来源编号").fill("19")
        page.get_by_role("button", name="查询", exact=True).click()
        page.get_by_role("button", name="忽略", exact=True).click()
        expect(page.get_by_text("本次处理 1 处")).to_be_visible()
        knowledge_calls()
        self.assertTrue(any(q.get("subjectType") == ["resume"] and q.get("subjectId") == ["19"] for q in queries))
        page.get_by_role("button", name="确认忽略 · 1 处").click()
        expect(page.get_by_text("已处理 1 处。")).to_be_visible()
        self.assertEqual(decisions[1]["items"], [{"id": "62", "revision": 3, "sense": "same-sense"}])
        self.assertNotIn("group", decisions[1])

        calls.clear()
        expect(page.get_by_text("更多审核", exact=True)).to_have_count(0)
        ops_pager = page.get_by_label("决策列表分页")
        expect(ops_pager.get_by_label("每页条数")).to_have_value("10")
        self.assertEqual(ops_pager.get_by_label("每页条数").locator("option").evaluate_all("nodes => nodes.map(node => node.value)"), ["5", "10", "20", "50"])
        ops_pager.get_by_label("每页条数").select_option("5")
        expect(ops_pager.get_by_label("每页条数")).to_have_value("5")
        knowledge_calls()
        self.assertTrue(any(q.get("pageSize") == ["5"] and q.get("status") == ["manual"] for q in queries))

        calls.clear()
        page.goto(origin + "/knowledge/mappings?jobId=17&status=pending")
        expect(page.get_by_role("heading", name="词条映射审核")).to_be_visible()
        self.assertIn(operations + "/mappings/groups", knowledge_calls())
        self.assertNotIn(operations + "/overview", knowledge_calls())

        page.goto(origin + "/knowledge/management")
        page.get_by_role("button", name="技能", exact=True).click()
        page.set_viewport_size({"width": 1280, "height": 720})
        pager = page.get_by_label("知识库分页")
        table = page.get_by_role("table", name="技能词条")
        expect(page.get_by_role("button", name="技能第1页 0", exact=True)).to_be_visible()
        expect(table.get_by_text("合成技能概念释义", exact=True).first).to_be_visible()
        expect(table.get_by_text("专业技能", exact=True).first).to_be_visible()
        row = table.get_by_role("row").filter(has_text="技能第1页 0")
        expect(row.get_by_role("button", name="技能上级", exact=True)).to_be_visible()
        expect(row.get_by_text("关联", exact=True)).to_be_visible()
        expect(row.get_by_role("button", name="合成关联技能", exact=True)).to_be_visible()
        expect(row.get_by_text("下级", exact=True)).to_be_visible()
        row.get_by_role("button", name="查看技能第1页 0的1个下级技能").click()
        expect(table.get_by_role("button", name="合成下级技能", exact=True)).to_be_visible()
        self.assertEqual(queries[-1].get("parentCode"), ["SKILL0"])
        page.get_by_role("button", name="返回上一级", exact=False).click()
        expect(table.get_by_role("button", name="技能第1页 0", exact=True)).to_be_visible()
        self.assertEqual(table.get_by_role("columnheader").all_text_contents(),
                         ["标准词条 / 编码", "别名", "词条关系", "词条来源", "状态", "描述"])
        expect(table.get_by_role("columnheader", name="上级概念编码")).to_have_count(0)

        expect(pager.get_by_text("第 1 / 8 页")).to_be_visible()
        expect(pager.get_by_label("每页条数")).to_have_value("10")
        assert pager.bounding_box()["y"] + pager.bounding_box()["height"] <= 720
        pager.get_by_role("button", name="下一页").click()
        expect(page.get_by_role("button", name="技能第2页 0", exact=True)).to_be_visible()
        self.assertEqual(queries[-1]["pageNo"], ["2"])
        kinds = page.get_by_role("tablist", name="技能类型")
        for name in ["专业技能 40", "工具 10", "方法 12", "经验 11", "条件术语 2"]:
            expect(kinds.get_by_role("tab", name=name)).to_be_visible()
        experience = kinds.get_by_role("tab", name="经验 11")
        experience.click()
        expect(experience).to_have_attribute("aria-selected", "true")
        expect(table.get_by_text("经验", exact=True)).to_have_count(0)
        expect(pager.get_by_text("第 1 / 2 页")).to_be_visible()
        self.assertEqual(queries[-1]["pageNo"], ["1"])
        self.assertEqual(queries[-1]["skillKind"], ["EXPERIENCE"])
        experience.press("ArrowRight")
        expect(kinds.get_by_role("tab", name="条件术语 2")).to_have_attribute("aria-selected", "true")
        expect(kinds.get_by_role("tab", name="条件术语 2")).to_be_focused()
        page.get_by_role("button", name="重置", exact=True).click()
        expect(pager.get_by_text("第 1 / 8 页")).to_be_visible()
        self.assertNotIn("skillKind", queries[-1])
        pager.get_by_label("每页条数").select_option("20")
        expect(pager.get_by_text("第 1 / 4 页")).to_be_visible()
        self.assertEqual((queries[-1]["pageNo"], queries[-1]["pageSize"]), (["1"], ["20"]))
        expect(pager.get_by_role("button", name="上一页")).to_be_disabled()
        expect(page.get_by_role("link", name="查看技能候选")).to_be_visible()
        page.get_by_role("button", name="＋ 新增技能").click()
        form = page.get_by_role("dialog", name="新增技能")
        form.get_by_label("标准名称").fill("合成现场工艺")
        form.get_by_label("技能类别").select_option("SKILL")
        form.get_by_label("释义").fill("用于验证表结构字段写入")
        form.get_by_label("别名（每行一个）").fill("工艺代称")
        form.get_by_role("button", name="新增并启用").click()
        expect(form).to_have_count(0)
        self.assertEqual(creates[0]["term"]["label"], "合成现场工艺")
        self.assertEqual(creates[0]["attributes"], {"description": "用于验证表结构字段写入"})
        self.assertEqual(creates[0]["aliases"], ["工艺代称"])

        page.goto(origin + "/knowledge/management")
        page.get_by_role("button", name="专业", exact=True).click(timeout=5000)
        table = page.get_by_role("table", name="专业词条")
        expect(page.get_by_role("heading", name="专业词条", exact=True)).to_have_count(0)
        expect(page.get_by_role("button", name="列设置", exact=True)).to_have_count(0)
        columns = table.get_by_role("columnheader")
        self.assertEqual(columns.all_text_contents(),
                         ["标准词条 / 编码", "别名", "属性", "词条关系", "词条来源", "状态"])
        expect(table.get_by_role("button", name="合成院校4", exact=True)).to_be_visible()
        expect(table.get_by_role("button", name="合成院校5", exact=True)).to_have_count(0)
        table.get_by_role("button", name="展开合成专业的开设院校（共5项）").click()
        expect(table.get_by_role("button", name="合成院校5", exact=True)).to_be_visible()

        relation = table.locator("th[data-column=relations]")
        resizer = relation.get_by_role("separator", name="调整词条关系列宽")
        width = int(resizer.get_attribute("aria-valuenow"))
        resizer.focus()
        page.keyboard.press("ArrowRight")
        assert int(resizer.get_attribute("aria-valuenow")) > width
        saved_width = resizer.get_attribute("aria-valuenow")
        alias = table.locator("th[data-column=aliases]")
        relation.drag_to(alias, target_position={"x": 5, "y": 8}, timeout=5000)
        assert columns.evaluate_all("nodes => nodes.map(node => node.dataset.column)")[:4] == [
            "term", "relations", "aliases", "attributes"
        ]

        page.set_viewport_size({"width": 490, "height": 720})
        viewport = page.get_by_label("专业词条表格滚动区域")
        assert viewport.evaluate("el => el.scrollWidth > el.clientWidth")
        assert table.evaluate("el => getComputedStyle(el).display") == "table"
        viewport.evaluate("el => el.scrollLeft = 120")
        assert viewport.evaluate("el => el.scrollLeft") > 0
        cell = table.locator("td[data-column=relations]")
        assert cell.evaluate("el => getComputedStyle(el).overflowX") != "auto"

        page.set_viewport_size({"width": 1280, "height": 720})
        page.reload()
        page.get_by_role("button", name="专业", exact=True).click()
        expect(table.get_by_role("button", name="合成专业", exact=True)).to_be_visible()
        expect(resizer).to_have_attribute("aria-valuenow", saved_width)
        assert columns.evaluate_all("nodes => nodes.map(node => node.dataset.column)")[1] == "relations"


        # Each directory has the same draggable/resizable header, but its own column layout.
        for name in ["岗位", "技能", "行业", "职能", "企业", "证书", "语言", "地区", "学校"]:
            page.locator("aside").get_by_role("button", name=re.compile(rf"^{name}(?:[\s\d,]+)?$")).click(timeout=5000)
            shown = page.get_by_role("table", name=f"{name}词条")
            expect(shown).to_be_visible()
            headers = shown.get_by_role("columnheader")
            assert headers.count() >= 4
            assert shown.locator("th[draggable=true]").count() == headers.count()
            assert shown.get_by_role("separator").count() == headers.count()
            if name == "行业":
                self.assertEqual(headers.all_text_contents(),
                                 ["标准词条 / 编码", "别名", "词条关系", "词条来源", "状态", "描述"])
                expect(shown.get_by_text("其他", exact=True)).to_be_visible()
                expect(shown.get_by_text("合成行业描述", exact=True)).to_be_visible()
                expect(shown.get_by_text("100", exact=True)).to_have_count(0)
            expect(page.get_by_role("button", name="列设置", exact=True)).to_have_count(0)
            expect(page.get_by_role("checkbox", name="未被引用")).to_have_count(0)
            self.assertAlmostEqual(search_box.bounding_box()["width"], 300, delta=1)


        page.locator("aside").get_by_role("button", name=re.compile(r"^技能(?:[\s\d,]+)?$")).click(timeout=5000)
        page.get_by_role("link", name="查看技能候选", exact=True).click(timeout=5000)
        expect(page.get_by_role("heading", name="技能候选审核")).to_have_count(0)
        candidate = page.get_by_role("row").filter(has_text="无来源的合成技能候选")
        expect(candidate.get_by_text("暂无当前画像来源")).to_be_visible()
        self.assertTrue(any(q.get("includeUnlinked") == ["1"] for q in queries))
        only_manual = page.get_by_role("checkbox", name="仅显示有待人工审核来源的词条")
        only_manual.check()
        expect(candidate).to_have_count(0)
        expect(page.get_by_text("暂无带待人工审核来源的技能词条。", exact=False)).to_be_visible()
        only_manual.uncheck()
        candidate.get_by_role("button", name="审核", exact=True).click()
        page.get_by_role("button", name="确认审核", exact=True).click()
        expect(candidate).to_have_count(0)
        self.assertTrue(skill_candidate_processed)
