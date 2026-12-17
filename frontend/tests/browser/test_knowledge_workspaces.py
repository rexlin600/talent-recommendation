"""Check knowledge management and operations through the two sidebar entries."""

import re
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from threading import Thread
from unittest import TestCase
from urllib.parse import parse_qs, urlsplit

from playwright.sync_api import Error as PlaywrightError, expect, sync_playwright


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
        pair_changes = []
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
            if path == operations + "/pairs":
                if route.request.method == "POST":
                    pair_changes.append(route.request.post_data_json)
                    data = {"resolved": "11"}
                else:
                    data = {"total": 1, "list": [{
                        "id": "11", "catalog": "major", "reason": "名称相似",
                        "left": {"reference": "MA1", "label": "合成专业甲"},
                        "right": {"reference": "MA2", "label": "合成专业乙"},
                    }]}
                route.fulfill(json={"status": "ok", "data": data})
                return
            if path == management + "/candidates/batch-decisions":
                skill_candidate_processed = True
                self.assertEqual(route.request.post_data_json["action"], "approve")
                self.assertEqual(route.request.post_data_json["references"], ["skill3"])
                route.fulfill(json={"status": "ok", "data": {"applied": 1, "skipped": 0, "conflicts": []}})
                return
            if path == management + "/directory" and route.request.method == "POST":
                creates.append(route.request.post_data_json)
                route.fulfill(json={"status": "ok", "data": {"reference": "SYNTH", "version": 1}})
                return
            if path == operations + "/mappings/decisions" and route.request.method == "POST":
                decisions.append(route.request.post_data_json)
                if decisions[-1].get("group"):
                    bulk_completed = decisions[-1]["action"] == "bind" or bulk_completed
                group = decisions[-1].get("group")
                applied = (25 - len(group.get("excludeIds", [])) if group["sense"] == "same-sense" else 1) if group else len(decisions[-1]["items"])
                route.fulfill(json={"status": "ok", "data": {"applied": applied, "conflicts": []}})
                return
            if path == operations + "/sources" and queries[-1].get("status") == ["manual"]:
                if "sense" in queries[-1]:
                    rows = [{"same-sense": source, "other-sense": {**source, "sense": "other-sense", "termKey": "other", "id": "63", "catalog": "position"}}[queries[-1]["sense"][0]]]
                    if queries[-1]["sense"] == ["same-sense"]:
                        rows += [{**source, "id": "62", "subjectId": "19"}]
                    total = 25 if queries[-1]["sense"] == ["same-sense"] else 1
                elif queries[-1].get("grouped") == ["1"]:
                    other = {**source, "original": "合成岗位待核", "sense": "other-sense", "termKey": "other",
                             "id": "63", "catalog": "position", "groupCount": 1, "groupToken": "fake-other"}
                    rows = [other] if bulk_completed else [source, other]
                    total = len(rows)
                else:
                    rows = [{**source, "id": "62", "subjectId": "19"}]
                    if queries[-1].get("q") == ["跨库合成"]:
                        rows = [
                            {**rows[0], "original": "跨库合成技能"},
                            {**rows[0], "id": "63", "catalog": "position", "original": "跨库合成岗位"},
                            {**rows[0], "id": "64", "catalog": "skill", "original": "另一条同库技能"},
                            {**rows[0], "id": "65", "catalog": "region", "original": "跨库未选地区"},
                        ]
                    total = len(rows)
                if queries[-1].get("catalog") == ["certificate"]:
                    rows = [{**source, "catalog": "certificate", "original": "合成资格证书",
                             "sense": "certificate-sense", "groupCount": 1, "groupToken": "fake-cert",
                             "qualifiers": [], "suggestion": None}]
                    total = 1
                catalog_scope = queries[-1].get("catalogs", queries[-1].get("catalog", []))
                if catalog_scope:
                    allowed = catalog_scope[0].split(",")
                    rows = [row for row in rows if row["catalog"] in allowed]
                    if "sense" not in queries[-1]:
                        total = len(rows)
                route.fulfill(json={"status": "ok", "data": {"total": total, "list": rows}})
                return
            if path == operations + "/sources" and queries[-1].get("method") == ["judge"]:
                mapped = {**source, "catalog": "position", "reference": "ZW000001",
                          "label": "合成岗位词条", "status": "mapped", "method": "judge",
                          "aliases": ["合成标准别名"], "sourceCounts": {"job": 2, "resume": 1}}
                rows = [
                    {**mapped, "id": "61", "subjectType": "job", "subjectId": "18", "owner": "合成来源岗位"},
                    {**mapped, "id": "62", "subjectType": "talent", "subjectId": "19", "owner": "合成来源人才"},
                    {**mapped, "id": "63", "subjectType": "resume", "subjectId": "20", "owner": "合成来源简历.pdf"},
                ]
                route.fulfill(json={"status": "ok", "data": {"total": 3, "list": rows}})
                return
            if path == management + "/directory" and queries[-1].get("state") and not queries[-1].get("parentCode"):
                state = int(queries[-1]["state"][0])
                catalog = queries[-1].get("catalog", [None])[0]
                counts = {1: {"position": 1500, "skill": 6}, 2: {"position": 0, "skill": 2},
                          3: {"position": 12, "skill": 4}}
                status = "启用" if state == 1 else "停用" if state == 2 else "待确认"
                matching = [catalog] if catalog else ["position", "skill"]
                rows = [{**entry, "catalog": kind, "reference": kind + str(state),
                         "label": status + ("岗位" if kind == "position" else "技能"),
                         "state": state, "childCount": 0, "relations": {},
                         "fields": {"skill_kind": "SKILL"} if kind == "skill" else {}}
                        for kind in matching if counts[state].get(kind, 0) > 0]
                if catalog == "skill" and state == 3 and (skill_candidate_processed or queries[-1].get("evidence") == ["present"]):
                    rows = []
                    counts[3]["skill"] = 0
                state_counts = {str(key): sum(counts[key].get(kind, 0) for kind in matching)
                                for key in counts}
                route.fulfill(json={"status": "ok", "data": {
                    "list": rows, "total": state_counts[str(state)], "catalogs": counts[state],
                    "stateCounts": state_counts, "skillKindCounts": {"SKILL": counts[state]["skill"]},
                }})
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
            if path == management + "/terms" and queries[-1].get("catalog") == ["position"]:
                positions = [{"label": f"岗位族 {n}", "reference": f"ZW{n:010}"} for n in range(1, 31)]
                q = queries[-1].get("q", [""])[0]
                matches = [term for term in positions if q in term["label"] or q in term["reference"]]
                size = int(queries[-1]["pageSize"][0])
                start = (int(queries[-1].get("pageNo", ["1"])[0]) - 1) * size
                route.fulfill(json={"status": "ok", "data": {"list": matches[start:start + size], "total": len(matches)}})
                return
            if path == management + "/terms" and queries[-1].get("catalog") == ["industry"]:
                result = [
                    {"reference": f"HY{n:010}", "label": f"合成关联行业 {n}",
                     "description": "用于验证行业分页和滚动加载的行业范围说明。" * 3}
                    for n in range(1, 7)
                ]
                q = queries[-1].get("q", [""])[0]
                if q:
                    result = [term for term in result if q in term["label"] or q == term["reference"]]
                size = int(queries[-1].get("pageSize", ["5"])[0])
                offset = (int(queries[-1].get("pageNo", ["1"])[0]) - 1) * size
                route.fulfill(json={"status": "ok", "data": {"list": result[offset:offset + size], "total": len(result)}})
                return
            if path == management + "/terms" and queries[-1].get("catalog") == ["skill"]:
                result = [{"reference": "SK001", "label": "候选合成工艺", "qualifier": "SKILL",
                           "description": "合成标准词条描述"}] + [
                    {"reference": f"SK{n:03}", "label": f"分页词条 {n}", "qualifier": "SKILL",
                     "description": "用于验证标准词条分页和滚动加载的说明文字。" * 3}
                    for n in range(2, 7)
                ]
                q = queries[-1].get("q", [""])[0]
                if q:
                    result = [term for term in result if q in term["label"] or q == term["reference"]]
                size = int(queries[-1].get("pageSize", ["5"])[0])
                offset = (int(queries[-1].get("pageNo", ["1"])[0]) - 1) * size
                route.fulfill(json={"status": "ok", "data": {"list": result[offset:offset + size], "total": len(result)}})
                return
            data = {
                management + "/directory": {
                    "list": [entry], "total": 1, "catalogs": {},
                    "stateCounts": {"1": 1500, "2": 0, "3": 12},
                },
                management + "/entry": entry,
                management + "/terms": {"list": [{"reference": "SK001", "label": "候选合成工艺", "qualifier": "SKILL", "description": "合成标准词条描述"}], "total": 1},
                management + "/entry/history": [{
                    "action": "create", "at": "2026-12-15", "by": "测试员",
                    "method": "manual", "reason": "合成操作记录", "scope": "catalog",
                }],
                operations + "/overview": {
                    "judgeMappedOccurrences": 8, "directMappedOccurrences": 5,
                    "status": {
                        "manual": {"occurrences": 25}, "pending": {"occurrences": 7},
                        "mapped": {"occurrences": 15}, "ignored": {"occurrences": 0},
                    },
                    "catalogs": [
                        {"catalog": "skill", "sourceCounts": {
                            "manual": 25, "pending": 3, "mapped": 10, "ignored": 0,
                            "judge": 6, "direct": 3,
                        }},
                        {"catalog": "position", "sourceCounts": {
                            "manual": 0, "pending": 4, "mapped": 5, "ignored": 0,
                            "judge": 2, "direct": 2,
                        }},
                    ],
                },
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
        add_position = page.get_by_role("button", name="新增岗位", exact=True)
        expect(add_position).to_be_visible()
        expect(add_position.locator("svg")).to_be_visible()
        toolbar = page.locator("form.kb-toolbar").filter(has=add_position).bounding_box()
        add_bounds = add_position.bounding_box()
        self.assertLessEqual(toolbar["x"] + toolbar["width"] - add_bounds["x"] - add_bounds["width"], 18)
        self.assertEqual(knowledge_calls(), [management + "/directory"])
        status_cards = page.get_by_role("group", name="按启用状态筛选")
        all_card = status_cards.get_by_role("button", name="全部", exact=True)
        expect(status_cards.get_by_role("button").first).to_have_attribute("aria-label", "全部")
        expect(all_card).to_have_attribute("aria-pressed", "true")
        expect(all_card.locator("strong")).to_have_text("1,512")
        self.assertNotIn("state", queries[-1])
        expect(status_cards.get_by_role("button", name="启用", exact=True).locator("strong")).to_have_text("1,500")
        expect(status_cards.get_by_role("button", name="停用", exact=True).locator("strong")).to_have_text("0")
        pending_card = status_cards.get_by_role("button", name="待确认", exact=True)
        expect(pending_card.locator("strong")).to_have_text("12")
        pending_card.click()
        expect(pending_card).to_have_attribute("aria-pressed", "true")
        expect(page.get_by_label("词条状态", exact=True)).to_have_value("3")
        expect(pending_card.locator("strong")).to_have_text("12")
        self.assertEqual(queries[-1]["state"], ["3"])
        expect(status_cards.get_by_role("button", name="启用", exact=True).locator("strong")).to_have_text("1,500")
        status_catalogs = page.get_by_role("complementary", name="知识库分类")
        all_status = status_catalogs.locator(".directory-catalog-total")
        expect(all_status).to_contain_text("全部知识库")
        expect(status_catalogs.get_by_role("button", name="全部知识库", exact=True)).to_have_count(0)
        position_status = status_catalogs.get_by_role("button", name="岗位", exact=True)
        skill_status = status_catalogs.get_by_role("button", name="技能", exact=True)
        expect(all_status.locator(".catalog-count")).to_have_text("16")
        expect(position_status.locator(".catalog-count")).to_have_text("12")
        expect(skill_status.locator(".catalog-count")).to_have_text("4")
        expect(page.get_by_role("button", name="待确认岗位", exact=True)).to_be_visible()
        skill_status.click()
        expect(page.get_by_role("button", name="待确认技能", exact=True)).to_be_visible()
        expect(page.get_by_label("词条状态", exact=True)).to_have_value("3")
        expect(pending_card.locator("strong")).to_have_text("4")
        self.assertEqual((queries[-1]["state"], queries[-1]["catalog"]), (["3"], ["skill"]))
        disabled_card = status_cards.get_by_role("button", name="停用", exact=True)
        disabled_card.click()
        expect(page.get_by_role("button", name="停用技能", exact=True)).to_be_visible()
        expect(position_status.locator(".catalog-count")).to_have_text("0")
        expect(skill_status.locator(".catalog-count")).to_have_text("2")
        position_status.click()
        expect(page.get_by_text("没有匹配的词条，请调整筛选条件。")).to_be_visible()
        expect(page.get_by_label("词条状态", exact=True)).to_have_value("2")
        before_click = knowledge_calls()
        all_status.click()
        self.assertEqual(knowledge_calls(), before_click)
        expect(position_status).to_have_attribute("aria-pressed", "true")
        expect(page.get_by_label("词条状态", exact=True)).to_have_value("2")
        expect(all_status.locator(".catalog-count")).to_have_text("2")
        all_card.click()
        expect(all_card).to_have_attribute("aria-pressed", "true")
        expect(page.get_by_label("词条状态", exact=True)).to_have_value("")
        expect(pending_card.locator("strong")).to_have_text("12")
        self.assertNotIn("state", queries[-1])
        # Keep the remaining request isolation checks scoped to the original flow.
        calls[:] = [management + "/directory"]

        page.get_by_role("button", name="新增岗位").click()
        create_drawer = page.get_by_role("dialog")
        expect(create_drawer.get_by_role("textbox", name="编码")).to_have_count(0)
        expect(create_drawer.get_by_text("保存时自动生成词条编码")).to_be_visible()
        expect(create_drawer.locator("form").get_by_text("其他", exact=True)).to_be_visible()
        expect(create_drawer.get_by_role("combobox", name="职位来源")).to_be_editable()
        level = create_drawer.get_by_role("combobox", name="职位层级")
        expect(level.locator("option")).to_have_text(["一级 · 职位族", "二级 · 具体职位"])
        expect(level).to_have_value("1")
        expect(create_drawer.get_by_role("button", name="新增并启用")).to_be_in_viewport()
        self.assertTrue(create_drawer.locator(".drawer-body").evaluate("el => el.scrollHeight <= el.clientHeight"))
        create_drawer.get_by_role("button", name="关闭面板").click()
        expect(create_drawer).to_have_count(0)

        table = page.get_by_role("region", name="知识库词条列表")
        expect(table.locator("thead th[data-column]")).to_have_text(
            ["标准词条", "别名", "词条关系", "词条来源", "状态", "描述"]
        )
        expect(page.get_by_role("button", name="列设置", exact=True)).to_have_count(0)
        assert table.get_by_role("columnheader").first.bounding_box()["height"] >= 35
        assert table.locator("th[draggable=true]").count() == 6
        assert table.get_by_role("separator").count() == 6
        term_cell = table.locator('tbody td[data-column=term]').first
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
        expect(table.locator('tbody td[data-column=term]').first.get_by_text("ZW000002", exact=True)).to_be_visible()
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
        expect(drawer.get_by_role("heading", name="基本信息")).to_be_visible()
        expect(drawer.get_by_text("别名", exact=True)).to_be_visible()
        expect(drawer.get_by_role("button", name="归一合并")).to_have_count(0)
        expect(drawer.get_by_role("heading", name="词条关系")).to_be_visible()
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
        expect(drawer).to_be_visible()
        drawer.get_by_role("button", name="关闭面板").click()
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
        self.assertEqual(function_table.locator("thead th[data-column]").all_text_contents(),
                         ["标准词条 / 编码", "别名", "词条关系", "词条来源", "状态", "描述"])
        expect(table.get_by_role("columnheader", name="层级", exact=True)).to_have_count(0)

        directory_nav = page.get_by_role("complementary", name="知识库分类")
        directory_nav.get_by_role("button", name="企业", exact=True).click()
        expect(table.get_by_role("columnheader", name="属性")).to_have_count(0)
        company_table = page.get_by_role("table", name="企业词条")
        self.assertEqual(company_table.locator("thead th[data-column]").all_text_contents(),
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
        self.assertEqual(certificate_table.locator("thead th[data-column]").all_text_contents(),
                         ["标准词条 / 编码", "证书类型 / 颁发机构", "有效期", "别名", "词条关系", "词条来源", "状态", "描述"])
        directory_nav.get_by_role("button", name="语言", exact=True).click()
        expect(table.get_by_role("button", name="合成语言", exact=True)).to_be_visible()
        language_table = page.get_by_role("table", name="语言词条")
        self.assertEqual(language_table.locator("thead th[data-column]").all_text_contents(),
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
        self.assertEqual(region_table.locator("thead th[data-column]").all_text_contents(),
                         ["标准词条 / 编码", "行政区划级别", "省", "市", "区", "别名", "词条关系", "状态"])
        expect(region_table.get_by_text("990101", exact=True)).to_be_visible()
        expect(region_table.get_by_text("更新时间", exact=True)).to_have_count(0)
        expect(region_table.get_by_text("状态与来源", exact=True)).to_have_count(0)
        expect(page.get_by_role("combobox", name="知识来源")).to_have_count(0)
        self.assertNotIn("origin", queries[-1])
        directory_nav.get_by_role("button", name="学校", exact=True).click()
        school = page.get_by_role("table", name="学校词条")
        expect(school.get_by_role("button", name="合成院校", exact=True)).to_be_visible()
        self.assertEqual(school.locator("thead th[data-column]").all_text_contents(),
                         ["标准词条 / 编码", "别名", "属性", "院校类别", "办学层次",
                          "是否 985", "是否 211", "是否双一流", "词条来源", "状态"])
        for value in ("SCH-CODE", "普通高校", "本科", "是", "否", "公开标准"):
            expect(school.get_by_text(value, exact=True)).to_be_visible()
        expect(school.locator('tbody td[data-column=is_double]').first).to_have_text("—")

        calls.clear()

        page.get_by_role("link", name="前往知识库运营 →").click()
        expect(page.get_by_role("columnheader", name="原词 / 知识库", exact=True)).to_be_visible()
        expect(page.get_by_role("columnheader", name="操作", exact=True)).to_have_count(0)
        expect(page.get_by_role("region", name="当前词条决策")).to_have_count(0)
        sidebar = page.get_by_role("navigation", name="选择知识库")
        skill_link = sidebar.get_by_role("button", name="技能", exact=True)
        all_link = sidebar.locator(".catalog-all")
        expect(sidebar.get_by_role("button", name="全部知识库", exact=True)).to_have_count(0)
        expect(skill_link.locator("svg")).to_be_visible()
        expect(all_link.locator("svg")).to_be_visible()
        expect(sidebar.get_by_text("来源数", exact=True)).to_have_count(0)
        expect(sidebar.locator(".catalog-option").first).to_have_text(re.compile(r"^全部知识库"))
        expect(sidebar.get_by_role("button", name="岗位", exact=True)).to_have_attribute("aria-pressed", "true")
        expect(sidebar.locator(".catalog-option.selected")).to_have_count(1)
        self.assertIsNone(all_link.get_attribute("aria-pressed"))
        decision_table = page.get_by_role("region", name="待决词条列表").get_by_role("table")
        first_header = decision_table.get_by_role("columnheader").first
        word_header = decision_table.get_by_role("columnheader", name="原词 / 知识库")
        self.assertLessEqual(first_header.bounding_box()["width"], 46)
        self.assertLessEqual(word_header.bounding_box()["x"] - decision_table.bounding_box()["x"], 46)
        self.assertIn(word_header.evaluate("el => getComputedStyle(el).textAlign"), ("left", "start"))
        if decision_table.get_by_role("cell").count() > 1:
            self.assertIn(decision_table.get_by_role("cell").nth(1).evaluate("el => getComputedStyle(el).textAlign"), ("left", "start"))
        batch_button = page.get_by_role("group", name="批量处理").get_by_role("button", name="绑定现有")
        expect(batch_button.locator("svg")).to_be_visible()
        self.assertGreaterEqual(batch_button.bounding_box()["height"], 34)
        expect(skill_link.locator(".catalog-count")).to_have_text("25")
        expect(all_link.locator(".catalog-count")).to_have_text("25")
        expect(sidebar.get_by_role("button", name="岗位", exact=True).locator(".catalog-count")).to_have_text("0")
        left = sidebar.bounding_box()
        right = page.locator("#governance-content").bounding_box()
        pager = page.locator('[aria-label="决策列表分页"]').bounding_box()
        search = page.get_by_role("searchbox", name="搜索原词或来源").locator("..")
        self.assertAlmostEqual(left["y"] + left["height"], right["y"] + right["height"], delta=2)
        self.assertAlmostEqual(pager["y"] + pager["height"], right["y"] + right["height"], delta=2)
        self.assertAlmostEqual(right["y"] + right["height"], page.viewport_size["height"] - 22, delta=2)
        self.assertGreater(search.bounding_box()["width"], 260)
        def check_search_order(search_field):
            toggle = page.get_by_role("group", name="列表视图").bounding_box()
            box = search_field.locator("..").bounding_box()
            query_button = page.get_by_role("button", name="查询", exact=True).bounding_box()
            self.assertLessEqual(toggle["x"] + toggle["width"], box["x"])
            self.assertLessEqual(box["x"] + box["width"], query_button["x"])
            self.assertAlmostEqual(toggle["y"] + toggle["height"] / 2, box["y"] + box["height"] / 2, delta=2)
            self.assertAlmostEqual(query_button["y"] + query_button["height"] / 2, box["y"] + box["height"] / 2, delta=2)
        check_search_order(page.get_by_role("searchbox", name="搜索原词或来源", exact=True))
        self.assertEqual(search.evaluate("el => getComputedStyle(el).borderTopStyle"), "solid")
        expect(page.get_by_role("group", name="列表视图").get_by_role("button", name="按词条")).to_have_attribute("aria-pressed", "true")
        self.assertIn(operations + "/overview", knowledge_calls())
        self.assertFalse(any(q.get("groupMembers") == ["1"] for q in queries))
        calls.clear()
        page.get_by_role("link", name="待自动处理", exact=True).click()
        expect(page.get_by_text("暂无待自动处理词条。")).to_be_visible()
        check_search_order(page.get_by_role("searchbox", name="搜索原词", exact=True))
        expect(skill_link.locator(".catalog-count")).to_have_text("3")
        expect(all_link.locator(".catalog-count")).to_have_text("7")
        self.assertEqual(knowledge_calls(), [operations + "/sources"])
        self.assertEqual(queries[-1]["status"], ["pending"])
        self.assertEqual(queries[-1]["termSummary"], ["1"])
        page.get_by_role("button", name="按来源", exact=True).click()
        expect(page.get_by_label("来源类型")).to_be_visible()
        expect(page.get_by_text("暂无待自动处理词条。")).to_be_visible()
        self.assertNotIn("termSummary", queries[-1])
        expect(page.get_by_label("业务编号", exact=True)).to_have_count(0)
        source_search = page.get_by_role("searchbox", name="原词或来源", exact=True)
        source_search.fill("#19")
        page.get_by_role("button", name="查询", exact=True).click()
        knowledge_calls()
        self.assertEqual(queries[-1].get("q"), ["#19"])
        self.assertNotIn("subjectId", queries[-1])
        source_search.fill("")
        page.get_by_role("button", name="查询", exact=True).click()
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
        job_source = page.get_by_role("link", name="合成来源岗位", exact=True)
        expect(job_source).to_have_attribute("href", "/jobs?id=18")
        expect(page.get_by_role("link", name="合成来源人才", exact=True)).to_have_attribute("href", "/talents?id=19")
        expect(page.get_by_role("link", name="合成来源简历.pdf", exact=True)).to_have_attribute("href", "/resumes?id=20")
        expect(page.get_by_role("link", name=re.compile(r"^(岗位|人才画像|简历) #"))).to_have_count(0)
        mapped_job_row = page.get_by_role("row").filter(has=job_source)
        expect(mapped_job_row.get_by_role("button", name="合成岗位词条")).to_be_visible()
        expect(mapped_job_row.get_by_text("别名：合成标准别名", exact=True)).to_be_visible()
        expect(mapped_job_row.get_by_text("岗位 2 处、简历 1 处", exact=True)).to_be_visible()
        self.assertEqual(knowledge_calls(), [operations + "/sources"])
        self.assertEqual((queries[-1]["status"], queries[-1]["method"]), (["mapped"], ["judge"]))

        calls.clear()
        mapped_job_row.get_by_role("button", name="合成岗位词条").click()
        expect(drawer.get_by_role("button", name="业务来源")).to_be_visible()
        expect(drawer.get_by_role("heading", name="基本信息")).to_be_visible()
        expect(drawer.get_by_role("button", name="编辑词条")).to_have_count(0)
        self.assertEqual(knowledge_calls(), [management + "/entry"])
        calls.clear()
        drawer.get_by_role("button", name="业务来源").click()
        self.assertEqual(knowledge_calls(), [operations + "/sources"])
        self.assertEqual(queries[-1]["reference"], ["ZW000001"])
        page.keyboard.press("Escape")
        expect(drawer).to_be_visible()
        drawer.get_by_role("button", name="关闭面板").click()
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
        expect(skill_link.locator(".catalog-count")).to_have_text("0")
        expect(all_link.locator(".catalog-count")).to_have_text("0")
        self.assertEqual(knowledge_calls(), [operations + "/sources"])
        self.assertEqual(queries[-1]["status"], ["ignored"])

        calls.clear()
        page.get_by_role("link", name="待人工决策", exact=True).click()
        expect(page.get_by_role("button", name="按词条", exact=True)).to_be_visible()
        catalog_bar = page.get_by_role("navigation", name="选择知识库")
        skill_catalog = catalog_bar.get_by_role("button", name="技能", exact=True)
        position_catalog = catalog_bar.get_by_role("button", name="岗位", exact=True)
        every_catalog = catalog_bar.locator(".catalog-all")
        skill_catalog.click()
        expect(skill_catalog).to_have_attribute("aria-pressed", "true")
        expect(position_catalog).to_have_attribute("aria-pressed", "false")
        self.assertIsNone(every_catalog.get_attribute("aria-pressed"))
        expect(catalog_bar.get_by_role("checkbox")).to_have_count(0)
        position_catalog.click()
        expect(position_catalog).to_have_attribute("aria-pressed", "true")
        expect(skill_catalog).to_have_attribute("aria-pressed", "false")
        knowledge_calls()
        self.assertEqual(queries[-1]["catalog"], ["position"])
        self.assertNotIn("catalogs", queries[-1])
        actions = page.get_by_role("group", name="批量处理")
        for caption in ("新增", "绑定现有", "忽略"):
            expect(actions.get_by_role("button", name=caption, exact=True)).to_be_disabled()
        before_total_click = knowledge_calls()
        every_catalog.click()
        self.assertEqual(knowledge_calls(), before_total_click)
        expect(position_catalog).to_have_attribute("aria-pressed", "true")
        page.goto(origin + "/knowledge/operations")
        expect(catalog_bar.locator("button[aria-pressed=true]")).to_have_count(1)
        expect(position_catalog).to_have_attribute("aria-pressed", "true")
        expect(page.get_by_role("checkbox", name="全选当前页")).to_be_enabled()
        position_row = page.get_by_role("row").filter(has_text="合成岗位待核")
        position_check = position_row.get_by_role("checkbox", name="选择 合成岗位待核", exact=True)
        position_row.get_by_role("cell").nth(2).click()
        expect(position_check).to_be_checked()
        position_row.get_by_role("cell").nth(1).click()
        expect(position_check).not_to_be_checked()
        position_check.click()
        expect(position_check).to_be_checked()
        incompatible_check = page.get_by_role("checkbox", name="选择 合成工艺", exact=True)
        expect(incompatible_check).to_have_count(0)
        actions.get_by_role("button", name="新增", exact=True).click()
        position_dialog = page.get_by_role("dialog", name="新增并绑定")
        dialog_title_size = position_dialog.get_by_role("heading", level=2).evaluate("el => getComputedStyle(el).fontSize")
        self.assertLess(float(dialog_title_size.removesuffix("px")), 22)
        left_fields = position_dialog.get_by_role("region", name="待新增词条")
        expect(left_fields.get_by_text("岗位词库", exact=True)).to_be_visible()
        expect(left_fields.get_by_label("标准名称")).to_have_value("合成岗位待核")
        expect(left_fields.get_by_label("词条编码")).to_have_count(0)
        expect(left_fields.locator(".entry-context dd").last).to_have_text("合成岗位待核")
        top_fields = left_fields.locator(".entry-context dd")
        expect(top_fields).to_have_count(2)
        self.assertAlmostEqual(top_fields.nth(0).bounding_box()["y"], top_fields.nth(1).bounding_box()["y"], delta=2)
        expect(position_dialog.get_by_text(re.compile(r"本次处理"))).to_have_count(0)
        expect(position_dialog.get_by_role("button", name="核对来源", exact=True)).to_have_count(0)
        expect(left_fields.get_by_label(re.compile("^别名"))).to_be_visible()
        # Read the two rects in the same frame; the drawer translates while opening.
        full_name, alias_field = left_fields.evaluate("""root => {
            return ["标准名称", "别名"].map(text => {
                const label = Array.from(root.querySelectorAll('label')).find(node =>
                    node.textContent.trim().startsWith(text) && node.querySelector('input,textarea')
                )
                const { x, width } = label.querySelector('input,textarea').getBoundingClientRect()
                return { x, width }
            })
        }""")
        self.assertAlmostEqual(full_name["x"], alias_field["x"], delta=2)
        self.assertAlmostEqual(full_name["width"], alias_field["width"], delta=2)
        submit = position_dialog.get_by_role("button", name="新增并绑定 · 1 处", exact=True)
        expect(submit).to_be_disabled()
        position_dialog.get_by_label("职位层级").select_option("2")
        position_dialog.get_by_role("combobox", name="职位来源").fill("boss")
        position_dialog.get_by_role("option", name="BOSS 直聘").click()
        position_dialog.get_by_role("combobox", name="直接上级").locator("xpath=ancestor::div[contains(@class,'el-select__wrapper')]").click()
        position_dialog.get_by_role("searchbox", name="搜索直接上级").fill("岗位族 28")
        position_dialog.get_by_role("option", name="岗位族 28").click()
        position_dialog.get_by_label("岗位描述").fill("合成岗位说明")
        position_dialog.get_by_label("操作说明").fill("核对原词后新增")
        position_dialog.get_by_role("combobox", name="关联行业").locator("xpath=ancestor::div[contains(@class,'el-select__wrapper')]").click()
        industry = position_dialog.get_by_role("searchbox", name="搜索关联行业")
        for n in [1, 6, 2]:
            industry.fill(f"行业 {n}")
            options = position_dialog.get_by_role("listbox", name="关联行业").get_by_role("option")
            expect(options).to_have_count(1)
            options.filter(has_text=f"合成关联行业 {n}").click()
        industry.press("Escape")
        expect(submit).to_be_enabled()
        position_dialog.locator(".el-tag").filter(has_text="合成关联行业 6").locator(".el-tag__close").click()
        expect(position_dialog.locator(".el-tag")).to_have_text(["合成关联行业 1", "合成关联行业 2"])
        submit.click()
        expect(position_dialog).to_have_count(0)
        industry_decision = decisions.pop()
        self.assertEqual(industry_decision["reason"], "核对原词后新增")
        self.assertEqual(industry_decision["attributes"], {"source": 10, "level_no": 2, "description": "合成岗位说明"})
        self.assertEqual(industry_decision["relations"], {"parent_code": ["ZW0000000028"]})
        self.assertEqual(industry_decision["newTerm"]["industryCodes"], ["HY0000000001", "HY0000000002"])
        self.assertNotIn("industryCode", industry_decision["newTerm"])
        self.assertNotIn("code", industry_decision["newTerm"])

        # An old catalog picker can be in flight when the user closes it and
        # changes catalog. A response arriving last must not restore that scope.
        held_picker = []
        page.route("**/v1/knowledge/management/terms?**", lambda route: held_picker.append(route), times=1)
        page.get_by_role("checkbox", name="选择 合成岗位待核", exact=True).check()
        with page.expect_request(lambda req: "/management/terms?" in req.url and "catalog=position" in req.url):
            actions.get_by_role("button", name="绑定现有", exact=True).click()
        old_picker = page.get_by_role("dialog", name="绑定现有")
        expect(old_picker.get_by_text("正在读取词条…")).to_be_visible()
        page.keyboard.press("Escape")
        expect(old_picker).to_be_visible()
        old_picker.get_by_role("button", name="关闭面板").click()
        expect(old_picker).to_have_count(0)
        skill_catalog.click()
        expect(skill_catalog).to_have_attribute("aria-pressed", "true")
        expect(position_catalog).to_have_attribute("aria-pressed", "false")
        expect(actions.get_by_text("已选 0 组")).to_be_visible()
        expect(actions.get_by_role("button", name="绑定现有", exact=True)).to_be_disabled()
        self.assertEqual(len(held_picker), 1)
        try:
            held_picker[0].fulfill(json={"status": "ok", "data": {"list": [
                {"reference": "ZW-STALE", "label": "旧库迟到词条"},
            ], "total": 1}})
        except PlaywrightError as error:
            # Aborting the navigation request can discard the interception first.
            self.assertRegex(str(error).lower(), r"aborted|invalid interception|already handled")
        expect(page.get_by_role("dialog", name="绑定现有")).to_have_count(0)
        expect(page.get_by_text("旧库迟到词条", exact=True)).to_have_count(0)
        self.assertEqual(decisions, [])
        skill_row = page.get_by_role("row").filter(has_text="候选合成工艺").filter(has_text="技能")
        expect(skill_row.get_by_text("别名：候选工艺别名", exact=True)).to_be_visible()
        expect(skill_row.get_by_role("button", name="忽略", exact=True)).to_have_count(0)
        skill_row.get_by_role("checkbox").check()
        actions.get_by_role("button", name="新增", exact=True).click()
        create_dialog = page.get_by_role("dialog", name="新增并绑定")
        expect(create_dialog.get_by_label("标准名称")).to_have_value("合成工艺")
        expect(create_dialog.get_by_label(re.compile("^别名"))).to_be_visible()
        create_dialog.get_by_role("button", name="取消", exact=True).click()
        actions.get_by_role("button", name="绑定现有", exact=True).click()
        action_panel = page.get_by_role("region", name="当前词条决策")
        bind_dialog = page.get_by_role("dialog", name="绑定现有")
        expect(bind_dialog).to_be_visible()
        self.assertEqual(bind_dialog.get_by_role("heading", level=2).evaluate("el => getComputedStyle(el).fontSize"), dialog_title_size)
        binding_rows = bind_dialog.get_by_role("table", name="相关知识库词条")
        expect(binding_rows.get_by_role("columnheader", name="别名 / 描述")).to_be_visible()
        expect(binding_rows.get_by_text("别名：候选工艺别名", exact=True)).to_be_visible()
        expect(binding_rows.get_by_role("radio", name="候选合成工艺", exact=False)).to_be_checked()
        expect(bind_dialog.get_by_role("button", name="移除词条 候选合成工艺", exact=True)).to_be_visible()
        expect(bind_dialog.get_by_role("checkbox", name="将当前词条作为别名")).not_to_be_checked()
        expect(bind_dialog.get_by_role("button", name="确认绑定现有 · 25 处")).to_be_enabled()
        bind_dialog.get_by_role("button", name="浏览全部词条", exact=True).click()
        expect(binding_rows.get_by_role("columnheader", name="描述")).to_be_visible()
        expect(binding_rows.get_by_text("合成标准词条描述")).to_be_visible()
        expect(action_panel.get_by_label("标准名称")).to_have_count(0)
        expect(bind_dialog.get_by_text("本次处理 25 处")).to_have_count(0)
        expect(bind_dialog.get_by_role("button", name="核对来源", exact=True)).to_have_count(0)
        context = bind_dialog.get_by_role("region", name="当前词条", exact=True)
        expect(context.get_by_text("合成工艺", exact=True)).to_be_visible()
        self.assertLess(context.bounding_box()["y"], binding_rows.bounding_box()["y"])
        alias_option = bind_dialog.get_by_role("checkbox", name="将当前词条作为别名")
        expect(alias_option).not_to_be_checked()
        alias_option.check()
        expect(binding_rows.locator("tbody tr")).to_have_count(5)
        knowledge_calls()
        self.assertTrue(any(q.get("catalog") == ["skill"] and q.get("status") == ["manual"] for q in queries))
        self.assertEqual(queries[-1].get("pageSize"), ["5"])
        self.assertNotIn("q", queries[-1])
        results = bind_dialog.get_by_role("region", name="标准词条搜索结果")
        with page.expect_request(lambda request: "/management/terms?" in request.url and "pageNo=2" in request.url):
            results.evaluate("(el) => { el.scrollTop = el.scrollHeight }")
        expect(binding_rows.locator("tbody tr")).to_have_count(6)
        sixth_row = binding_rows.get_by_role("row").filter(has_text="分页词条 6")
        sixth_row.get_by_role("cell", name="SK006", exact=True).click()
        expect(sixth_row.get_by_role("radio")).to_be_checked()
        selected_binding = bind_dialog.get_by_role("button", name="移除词条 分页词条 6", exact=True)
        expect(selected_binding).to_be_visible()
        view_box = results.bounding_box()
        self.assertGreaterEqual(selected_binding.bounding_box()["y"], view_box["y"] + view_box["height"])
        search = bind_dialog.get_by_role("searchbox", name="搜索标准词条")
        search.fill("合成工艺")
        search.press("Enter")
        expect(binding_rows.locator("tbody tr")).to_have_count(1)
        self.assertEqual(queries[-1].get("pageNo"), ["1"])
        self.assertEqual(queries[-1].get("q"), ["合成工艺"])
        expect(selected_binding).to_be_visible()
        selected_binding.click()
        expect(bind_dialog.get_by_role("button", name="确认绑定现有 · 25 处")).to_be_disabled()
        expect(alias_option).to_be_checked()
        url = page.url
        expect(bind_dialog.get_by_role("radio", name="暂缓", exact=True)).to_have_count(0)
        binding_rows.get_by_text("合成标准词条描述", exact=True).click()
        expect(binding_rows.get_by_role("radio", name="候选合成工艺", exact=False)).to_be_checked()
        expect(search).to_have_value("合成工艺")
        expect(alias_option).to_be_checked()
        self.assertEqual(decisions, [])
        bind_dialog.get_by_role("button", name="确认绑定现有 · 25 处").click()
        expect(page.get_by_text("已处理 25 处。")).to_be_visible()
        expect(page.get_by_role("region", name="当前词条决策")).to_have_count(0)
        expect(page.get_by_role("dialog")).to_have_count(0)
        self.assertEqual(page.url, url)
        self.assertEqual(decisions[0]["action"], "bind")
        self.assertTrue(decisions[0]["publishAlias"])
        self.assertEqual(decisions[0]["items"], [])
        self.assertEqual(decisions[0]["group"], {"sense": "same-sense", "token": "fake-token", "excludeIds": []})
        self.assertTrue(decisions[0]["selectedOnly"])

        page.get_by_role("button", name="按来源", exact=True).click()
        expect(page.get_by_label("来源编号", exact=True)).to_have_count(0)
        page.get_by_label("来源类型").select_option("resume")
        page.get_by_role("searchbox", name="搜索原词或来源", exact=True).fill("合成来源")
        page.get_by_role("button", name="查询", exact=True).click()
        expect(page.get_by_label("来源类型")).to_have_value("resume")
        source_item = page.get_by_role("row").filter(has=page.get_by_role("checkbox", name="选择 合成工艺", exact=True))
        source_item.get_by_role("cell").nth(2).click()
        expect(source_item.get_by_role("checkbox")).to_be_checked()
        actions.get_by_role("button", name="忽略", exact=True).click()
        expect(page.get_by_text("本次处理 1 处")).to_be_visible()
        knowledge_calls()
        self.assertTrue(any(q.get("subjectType") == ["resume"] and q.get("q") == ["合成来源"] and "subjectId" not in q for q in queries))
        page.get_by_role("button", name="确认忽略 · 1 处").click()
        expect(page.get_by_text("已处理 1 处。")).to_be_visible()
        self.assertEqual(decisions[1]["items"], [{"id": "62", "revision": 3, "sense": "same-sense"}])
        self.assertNotIn("group", decisions[1])

        # Cross-catalog rows are not loaded into the current catalog selection.
        page.goto(origin + "/knowledge/operations")
        expect(position_catalog).to_have_attribute("aria-pressed", "true")
        skill_catalog.click()
        expect(skill_catalog).to_have_attribute("aria-pressed", "true")
        page.get_by_role("button", name="按来源", exact=True).click()
        page.get_by_label("来源类型").select_option("resume")
        page.get_by_role("searchbox", name="搜索原词或来源", exact=True).fill("跨库合成")
        page.get_by_role("button", name="查询", exact=True).click()
        page.get_by_role("checkbox", name="选择 跨库合成技能").check()
        expect(page.get_by_role("checkbox", name="选择 跨库合成岗位")).to_have_count(0)
        expect(page.get_by_role("checkbox", name="选择 跨库未选地区")).to_have_count(0)
        page.get_by_role("checkbox", name="全选当前页").check()
        expect(page.get_by_role("checkbox", name="选择 另一条同库技能")).to_be_checked()
        expect(actions.get_by_role("button", name="新增", exact=True)).to_be_disabled()
        actions.get_by_role("button", name="忽略", exact=True).click()
        ignore_dialog = page.get_by_role("dialog", name="确认忽略")
        expect(ignore_dialog.get_by_text("本次处理 2 处")).to_be_visible()
        self.assertEqual(ignore_dialog.get_by_role("heading", level=2).evaluate("el => getComputedStyle(el).fontSize"), dialog_title_size)
        expect(ignore_dialog.get_by_text("跨库合成岗位")).to_have_count(0)
        expect(ignore_dialog.get_by_text("跨库未选地区")).to_have_count(0)
        ignore_dialog.get_by_role("button", name="确认忽略 · 2 处").click()
        expect(page.get_by_text("已处理 2 处。")).to_be_visible()
        self.assertEqual(decisions[2]["catalog"], "skill")
        self.assertEqual({item["id"] for item in decisions[2]["items"]}, {"62", "64"})
        self.assertTrue(decisions[2]["selectedOnly"])

        page.get_by_role("checkbox", name="选择 跨库合成技能").check()
        actions.get_by_role("button", name="新增", exact=True).click()
        create_dialog = page.get_by_role("dialog", name="新增并绑定")
        create_dialog.get_by_label(re.compile("^别名")).fill("合成别名甲\n合成别名乙")
        create_dialog.get_by_label("技能类别").select_option("SKILL")
        create_dialog.get_by_role("button", name="新增并绑定 · 1 处").click()
        expect(page.get_by_text("已处理 1 处。")).to_be_visible()
        self.assertEqual(decisions[3]["newTerm"]["aliases"], ["合成别名甲", "合成别名乙"])
        self.assertEqual(decisions[3]["items"][0]["id"], "62")

        calls.clear()
        expect(page.get_by_text("更多审核", exact=True)).to_have_count(0)
        ops_pager = page.get_by_label("决策列表分页")
        expect(ops_pager.get_by_label("每页条数")).to_have_value("10")
        self.assertEqual(ops_pager.get_by_label("每页条数").locator("option").evaluate_all("nodes => nodes.map(node => node.value)"), ["5", "10", "20", "50"])
        ops_pager.get_by_label("每页条数").select_option("5")
        expect(ops_pager.get_by_label("每页条数")).to_have_value("5")
        knowledge_calls()
        self.assertTrue(any(q.get("pageSize") == ["5"] and q.get("status") == ["manual"] for q in queries))

        page.goto(origin + "/knowledge/operations?catalog=certificate")
        for mode, field, count in (("", None, None), ("permanent", "validityMonths", 0),
                                   ("months", "validityMonths", 24), ("days", "validityDays", 7)):
            page.get_by_role("checkbox", name="选择 合成资格证书", exact=True).check()
            page.get_by_role("group", name="批量处理").get_by_role("button", name="新增", exact=True).click()
            cert = page.get_by_role("dialog", name="新增并绑定")
            cert.get_by_label("颁发机构").fill("合成机构")
            cert.get_by_label("证书类型").select_option("2")
            validity = cert.get_by_role("spinbutton", name="有效期")
            expect(validity).to_have_value("")
            self.assertFalse(validity.evaluate("el => el.required"))
            if mode == "days":
                cert.get_by_label("有效期单位").select_option("validity_days")
            if count is not None:
                validity.fill(str(count))
            cert.get_by_role("button", name="新增并绑定 · 1 处").click()
            expect(cert).to_have_count(0)
            body = decisions[-1]["newTerm"]
            self.assertEqual({k: v for k, v in body.items() if k.startswith("validity")}, {field: count} if field else {})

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
        row = table.get_by_role("row").filter(has_text="技能第1页 0")
        expect(row.locator('td[data-column="skill_kind"]')).to_have_text("专业技能")
        expect(row.locator('td[data-column="term"]').get_by_text("专业技能", exact=True)).to_have_count(0)
        expect(row.get_by_role("button", name="技能上级", exact=True)).to_be_visible()
        expect(row.get_by_text("关联", exact=True)).to_be_visible()
        expect(row.get_by_role("button", name="合成关联技能", exact=True)).to_be_visible()
        expect(row.get_by_text("下级", exact=True)).to_be_visible()
        row.get_by_role("button", name="查看技能第1页 0的1个下级技能").click()
        expect(table.get_by_role("button", name="合成下级技能", exact=True)).to_be_visible()
        self.assertEqual(queries[-1].get("parentCode"), ["SKILL0"])
        page.get_by_role("button", name="返回上一级", exact=False).click()
        expect(table.get_by_role("button", name="技能第1页 0", exact=True)).to_be_visible()
        self.assertEqual(table.locator("thead th[data-column]").all_text_contents(),
                         ["标准词条 / 编码", "别名", "技能子类", "词条关系", "词条来源", "状态", "描述"])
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
        expect(table.locator('tbody td[data-column="skill_kind"]').first).to_have_text("经验")
        expect(table.locator('tbody td[data-column="term"]').get_by_text("经验", exact=True)).to_have_count(0)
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
        # Existing resized/reordered layouts introduce the new field after 别名.
        page.evaluate("""() => localStorage.setItem('recruitment-table-knowledge-skill', JSON.stringify({
            order: ['term', 'state', 'aliases', 'relations', 'source', 'description'],
            widths: { aliases: 182 }, hidden: []
        }))""")
        page.reload()
        expect(table.locator("thead th[data-column]")).to_have_text(
            ["标准词条 / 编码", "状态", "别名", "技能子类", "词条关系", "词条来源", "描述"]
        )
        expect(table.get_by_role("separator", name="调整别名列宽")).to_have_attribute("aria-valuenow", "182")
        page.evaluate("localStorage.removeItem('recruitment-table-knowledge-skill')")
        expect(page.get_by_role("button", name="查看技能候选", exact=True)).to_have_count(0)
        page.get_by_role("button", name="新增技能").click()
        form = page.get_by_role("dialog", name="新增技能")
        form.get_by_label("标准名称").fill("合成现场工艺")
        form.get_by_label("技能类别").select_option("SKILL")
        form.get_by_label("释义").fill("用于验证表结构字段写入")
        form.get_by_label("别名（每行一个）").fill("工艺代称")
        for field, refs in [("蕴含技能", [2, 4]), ("相关词条", [3, 5])]:
            picker = form.get_by_role("combobox", name=field)
            picker.click()
            picker_query = form.get_by_role("searchbox", name="搜索" + field)
            expect(picker_query).to_have_value("")
            options = form.get_by_role("listbox", name=field).get_by_role("option")
            before = sum(q.get("q") == ["分页词条"] for q in queries)
            picker_query.fill("分页词条")
            expect(options).to_have_count(5)
            for n in refs:
                if n == 2:
                    picker_query.press("ArrowDown")
                    picker_query.press("Enter")
                    expect(options.filter(has_text="分页词条 2")).to_have_attribute("aria-selected", "true")
                else:
                    options.filter(has_text=f"分页词条 {n}").click()
                expect(picker_query).to_have_value("分页词条")
                expect(options).to_have_count(5)
            form.locator(".el-tag").filter(has_text=f"分页词条 {refs[0]}").locator(".el-tag__close").click()
            expect(picker_query).to_have_value("分页词条")
            options.filter(has_text=f"分页词条 {refs[0]}").click()
            picker_query.press("Escape")
            picker.locator("xpath=ancestor::div[contains(@class,'el-select__wrapper')]").click()
            expect(picker_query).to_have_value("分页词条")
            expect(options).to_have_count(5)
            self.assertEqual(sum(q.get("q") == ["分页词条"] for q in queries), before + 1)
            picker_query.press("Escape")
            for n in refs:
                expect(form.locator(".el-tag").get_by_text(f"分页词条 {n}", exact=True)).to_be_visible()
        form.get_by_role("button", name="新增并启用").click()
        expect(form).to_have_count(0)
        self.assertEqual(creates[0]["term"], {"label": "合成现场工艺", "qualifier": "SKILL"})
        self.assertEqual(creates[0]["attributes"], {"description": "用于验证表结构字段写入"})
        self.assertEqual(creates[0]["aliases"], ["工艺代称"])
        self.assertEqual(creates[0]["relations"], {
            "implies_json": ["SK004", "SK002"], "related_json": ["SK005", "SK003"],
        })
        self.verify_position_and_school_creation(page, origin, creates)
        self.verify_entry_editor(page, origin)

        page.goto(origin + "/knowledge/management")
        page.get_by_role("button", name="专业", exact=True).click(timeout=5000)
        table = page.get_by_role("table", name="专业词条")
        expect(page.get_by_role("heading", name="专业词条", exact=True)).to_have_count(0)
        expect(page.get_by_role("button", name="列设置", exact=True)).to_have_count(0)
        columns = table.locator("thead th[data-column]")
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
            headers = shown.locator("thead th[data-column]")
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
        page.get_by_role("button", name="待确认", exact=True).click(timeout=5000)
        expect(page.get_by_role("heading", name="知识库管理")).to_be_visible()
        candidate = page.get_by_role("row").filter(has_text="待确认技能")
        expect(candidate).to_be_visible()
        evidence = page.get_by_label("候选原文")
        evidence.select_option("present")
        expect(candidate).to_have_count(0)
        evidence.select_option("")
        candidate.get_by_role("checkbox", name="选择 待确认技能").check()
        page.get_by_role("button", name="采纳", exact=True).click()
        page.get_by_role("button", name="确认采纳", exact=True).click()
        expect(candidate).to_have_count(0)
        self.assertTrue(skill_candidate_processed)

        page.goto(origin + "/knowledge/operations?tab=pairs&catalog=major")
        expect(page.get_by_role("heading", name="知识库管理")).to_be_visible()
        pair_review = page.get_by_role("dialog", name="归一合并", exact=True)
        pair_row = page.get_by_role("row").filter(has_text="合成专业甲")
        pair_row.get_by_role("cell").nth(4).click()
        expect(pair_row.get_by_role("checkbox")).to_be_checked()
        pair_row.get_by_role("cell").nth(4).click()
        expect(pair_row.get_by_role("checkbox")).not_to_be_checked()
        page.get_by_role("button", name="归一到 B").click()
        expect(pair_review.locator(".pair dd")).to_have_text(["合成专业甲", "合成专业乙"])
        page.keyboard.press("Escape")
        expect(pair_review.get_by_label("操作说明")).to_be_visible()
        pair_review.get_by_role("button", name="取消", exact=True).click()
        self.assertEqual(pair_changes, [])
        page.get_by_role("button", name="归一到 A").click()
        expect(pair_review.locator(".pair dd")).to_have_text(["合成专业乙", "合成专业甲"])
        pair_review.get_by_label("操作说明").fill("核对专业目录")
        pair_review.get_by_role("button", name="确认归一合并").click()
        expect(pair_review).to_have_count(0)
        self.assertTrue(pair_changes[0]["reverse"])
        self.assertEqual(pair_changes[0]["reason"], "核对专业目录")

    def verify_entry_editor(self, page, origin):
        changes = []
        detail = {}

        def entry_route(route):
            if route.request.method == "POST":
                changes.append(route.request.post_data_json)
                data = {"version": 2, "source": detail["reference"], "before": {}, "after": {}}
            else:
                data = detail
            route.fulfill(json={"status": "ok", "data": data})

        pattern = "**/knowledge/management/entry*"
        page.route(pattern, entry_route)
        drawer = page.get_by_role("dialog")
        edit = drawer.get_by_role("button", name="编辑词条")
        review = drawer.get_by_role("button", name="核对变更")
        for name in ["岗位", "技能", "学校", "专业", "证书", "企业", "行业", "职能", "语言", "地区"]:
            with page.expect_response("**/knowledge/management/directory?*") as response:
                if name == "岗位":
                    page.goto(origin + "/knowledge/management")
                else:
                    page.get_by_role("complementary", name="知识库分类").get_by_role(
                        "button", name=name, exact=True,
                    ).click()
            records = response.value.json()["data"]["list"]
            detail = records[1 if name == "证书" else 0]
            if name == "职能":
                detail["relations"]["related_json"] = {
                    "catalog": "function", "refs": [f"FN{i}" for i in range(7)],
                    "labels": [f"关联职能{i}" for i in range(7)],
                }
            page.get_by_role("table", name=name + "词条").get_by_role(
                "button", name=detail["label"], exact=True,
            ).click()
            overview = drawer.get_by_role("region", name="基本信息")
            expect(overview.get_by_text("别名", exact=True)).to_be_visible()
            expect(drawer.get_by_role("heading", name=detail["label"], exact=True)).to_be_visible()
            expect(drawer.get_by_text("知识来源", exact=True)).to_be_visible()
            expect(drawer.get_by_text("更新时间", exact=True)).to_be_visible()
            if name == "学校":
                expect(drawer.get_by_role("heading", name="学校信息")).to_be_visible()
            if name == "岗位":
                expect(drawer.get_by_text("岗位描述", exact=True)).to_be_visible()
                expect(drawer.get_by_text("关联行业", exact=True)).to_be_visible()
                drawer.get_by_role("button", name="全屏查看").click()
                drawer.get_by_role("button", name="恢复侧栏").click()
            if name == "职能":
                seventh = drawer.get_by_role("button", name="关联职能6")
                expect(seventh).to_have_count(0)
                drawer.get_by_role("button", name="展开全部 7 项").click()
                expect(seventh).to_be_visible()
                drawer.get_by_role("button", name="收起", exact=True).click()
                expect(seventh).to_have_count(0)
            overview_width = drawer.bounding_box()["width"]
            self.assertTrue(drawer.locator(".drawer-body").evaluate("el => el.scrollWidth <= el.clientWidth"))
            if detail["state"] == 3:
                expect(drawer.get_by_role("link", name="查看待确认词条")).to_be_visible()
                expect(edit).to_have_count(0)
                drawer.get_by_role("button", name="关闭面板").click()
                detail = {**detail, "state": 1, "reference": "SK002"}
                page.get_by_role("button", name=detail["label"], exact=True).click()
            edit.click()
            expect(drawer).to_have_accessible_name("编辑" + name)
            self.assertAlmostEqual(drawer.bounding_box()["width"], overview_width, delta=1)
            expect(drawer.get_by_label("标准名称")).to_have_value(detail["label"])
            expect(drawer.get_by_role("textbox", name="编码")).to_have_count(0)
            expect(review).to_be_disabled()
            if name == "岗位":
                expect(drawer.get_by_label("岗位描述")).to_have_value("合成岗位职责说明")
                expect(drawer.locator(".el-tag")).to_have_text("合成行业")
                drawer.get_by_label("职位层级").select_option("2")
                drawer.get_by_role("combobox", name="职位来源").fill("boss")
                drawer.get_by_role("option", name="BOSS 直聘").click()
                drawer.get_by_role("combobox", name="直接上级").locator("xpath=ancestor::div[contains(@class,'el-select__wrapper')]").click()
                drawer.get_by_role("searchbox", name="搜索直接上级").fill("岗位族 28")
                drawer.get_by_role("option", name="岗位族 28").click()
                drawer.get_by_role("combobox", name="关联行业").locator("xpath=ancestor::div[contains(@class,'el-select__wrapper')]").click()
                industry = drawer.get_by_role("searchbox", name="搜索关联行业")
                industry.fill("行业 3")
                drawer.get_by_role("option", name="合成关联行业 3").click()
                industry.press("Escape")
                review.click()
                table = drawer.get_by_role("table", name="变更明细")
                expect(table.get_by_text("其他", exact=True)).to_be_visible()
                expect(table.get_by_text("BOSS 直聘", exact=True)).to_be_visible()
                drawer.get_by_role("button", name="修改", exact=True).click()
                expect(drawer.locator(".el-tag")).to_have_text(["合成行业", "合成关联行业 3"])
                expect(drawer.get_by_text("岗位族 28", exact=True)).to_be_visible()
            elif name == "技能":
                drawer.get_by_role("combobox", name="相关词条").locator("xpath=ancestor::div[contains(@class,'el-select__wrapper')]").click()
                related = drawer.get_by_role("searchbox", name="搜索相关词条")
                related.fill("分页词条")
                expect(drawer.get_by_role("option", name="分页词条 3")).to_be_visible()
                expect(drawer.get_by_role("option", name="分页词条 2")).to_have_count(0)
                related.press("Escape")
                drawer.locator(".el-tag__close").click()
            elif name == "学校":
                expect(drawer.get_by_text("归一目标")).to_have_count(0)
                expect(drawer.get_by_label("211")).to_have_value("0")
                page.set_viewport_size({"width": 375, "height": 640})
                expect(review).to_be_in_viewport()
                self.assertTrue(drawer.locator(".drawer-body").evaluate("el => el.scrollWidth <= el.clientWidth"))
                drawer.get_by_label("985").select_option(index=0)
            elif name == "专业":
                drawer.get_by_role("button", name="展开全部 5 项").click()
                expect(drawer.locator(".el-tag")).to_have_count(5)
                drawer.locator(".el-tag__close").last.click()
            elif name == "证书":
                expect(drawer.get_by_role("spinbutton", name="有效期")).to_have_value("36")
                drawer.get_by_label("有效期单位").select_option("validity_days")
            else:
                if name == "企业":
                    expect(drawer.get_by_label("统一社会信用代码")).not_to_be_editable()
                if name == "语言":
                    expect(drawer.get_by_label("语种")).to_be_disabled()
                drawer.get_by_label("标准名称").fill("取消测试")
                drawer.get_by_role("button", name="取消").click()
                expect(edit).to_be_visible()
                drawer.get_by_role("button", name="关闭面板").click()
                continue
            review.click()
            drawer.get_by_role("button", name="确认编辑").click()
            expect(edit).to_be_visible()
            drawer.get_by_role("button", name="关闭面板").click()
            page.set_viewport_size({"width": 1280, "height": 720})
            change = changes[-1]
            self.assertEqual(change["action"], "edit")
            for key in ("catalog", "reference", "revision", "version"):
                self.assertEqual(change[key], detail[key])
            for key in ("label", "aliases", "description"):
                self.assertNotIn(key, change)
        page.unroute(pattern, entry_route)
        self.assertEqual(len(changes), 5)
        self.assertEqual(changes[0]["attributes"], {"level_no": 2, "source": 10})
        self.assertEqual(changes[0]["relations"], {
            "parent_code": ["ZW0000000028"], "industry_json": ["HY000001", "HY0000000003"],
        })
        self.assertEqual(changes[1]["relations"], {"related_json": []})
        self.assertEqual(changes[2]["attributes"], {"is_985": None})
        self.assertEqual(changes[3]["relations"], {"school_json": ["1", "2", "3", "4"]})
        self.assertEqual(changes[4]["attributes"], {"validity_months": None, "validity_days": 36})

    def verify_position_and_school_creation(self, page, origin, creates):
        page.goto(origin + "/knowledge/management")
        page.get_by_role("button", name="新增岗位", exact=True).click()
        form = page.get_by_role("dialog", name="新增岗位")
        form.get_by_label("标准名称").fill("新岗位")
        form.get_by_role("combobox", name="职位层级").select_option("2")
        submit = form.get_by_role("button", name="新增并启用")
        submit.click()
        expect(form.get_by_role("alert")).to_have_text("请至少选择一个关联行业")

        source = form.get_by_role("combobox", name="职位来源")
        source.fill("boss")
        form.get_by_role("option", name="BOSS 直聘").click()
        parent = form.get_by_role("combobox", name="直接上级")
        parent.locator("xpath=ancestor::div[contains(@class,'el-select__wrapper')]").click()
        parents = form.get_by_role("listbox", name="直接上级")
        expect(parents.get_by_role("option").first).to_be_visible()
        parents.locator("..").evaluate("el => el.scrollTop = el.scrollHeight")
        expect(parents.get_by_text("岗位族 30", exact=True)).to_have_count(1)
        parent_query = form.get_by_role("searchbox", name="搜索直接上级")
        parent_query.fill("岗位族 28")
        expect(parents.get_by_role("option")).to_have_count(1)
        parents.get_by_text("岗位族 28", exact=True).click()
        expect(parent).to_have_attribute("aria-expanded", "false")
        parent.locator("xpath=ancestor::div[contains(@class,'el-select__wrapper')]").click()
        expect(parent_query).to_have_value("岗位族 28")
        expect(parents.get_by_role("option")).to_have_count(1)
        parent_query.press("Escape")

        form.get_by_role("combobox", name="关联行业").locator("xpath=ancestor::div[contains(@class,'el-select__wrapper')]").click()
        industry = form.get_by_role("searchbox", name="搜索关联行业")
        for n in [3, 1, 2]:
            industry.fill(f"行业 {n}")
            options = form.get_by_role("listbox", name="关联行业").get_by_role("option")
            expect(options).to_have_count(1)
            options.filter(has_text=f"合成关联行业 {n}").click()
        industry.press("Escape")
        expect(form.get_by_role("alert")).to_have_count(0)
        form.locator(".el-tag").filter(has_text="合成关联行业 1").locator(".el-tag__close").click()
        submit.click()
        expect(form).to_have_count(0)
        self.assertEqual(creates[-1]["term"], {"label": "新岗位"})
        self.assertEqual(creates[-1]["attributes"], {"source": 10, "level_no": 2})
        self.assertEqual(creates[-1]["relations"], {
            "parent_code": ["ZW0000000028"], "industry_json": ["HY0000000003", "HY0000000002"],
        })
        page.get_by_role("button", name="关闭面板").click()
        page.get_by_role("complementary", name="知识库分类").get_by_role("button", name="学校").click()
        page.get_by_role("button", name="新增学校").click()
        school = page.get_by_role("dialog", name="新增学校")
        expect(school.get_by_text(re.compile("归一目标|相关词条"))).to_have_count(0)
        page.set_viewport_size({"width": 375, "height": 640})
        self.assertTrue(school.locator(".drawer-body").evaluate("el => el.scrollWidth <= el.clientWidth"))
        expect(school.get_by_role("button", name="新增并启用")).to_be_in_viewport()
        school.get_by_label("标准名称").fill("合成新院校")
        school.get_by_label("985").select_option("0")
        school.get_by_label("双一流").select_option("1")
        school.get_by_role("button", name="新增并启用").click()
        expect(school).to_have_count(0)
        self.assertEqual(creates[-1]["term"], {"label": "合成新院校"})
        self.assertEqual(creates[-1]["attributes"], {"is_985": 0, "is_double": 1})
        self.assertEqual(creates[-1]["relations"], {})
        page.set_viewport_size({"width": 1280, "height": 720})
