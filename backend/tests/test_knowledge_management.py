"""Management and model-boundary tests use only an isolated workflow schema."""

import json
import os
import unittest
from types import SimpleNamespace
from unittest.mock import patch
from uuid import uuid4

from sqlalchemy import create_engine, literal, select, text

from app.dao.knowledge.directory import detail, directory, sources
from app.exception.errors import BusinessError
from app.schemas.knowledge.directory import (
    ChangedTerm,
    CreatedTerm,
    DirectoryDetail,
    DirectoryResult,
    DirectorySources,
    GovernanceOverview,
    PairReceipt,
    PendingPairs,
)
from app.schemas.knowledge.management import (
    ChangeTerm,
    CreateEntry,
    DirectoryQuery,
    PairQuery,
    ResolvePair,
    SourcesQuery,
)
from app.services.knowledge import catalog_review as pairs
from app.services.knowledge.management import change, create
from app.services.knowledge.mapping_catalog import catalog_transaction
from app.services.knowledge.monitor import current_sources, overview
from app.services.knowledge.relations import lookup


class PairModelTests(unittest.TestCase):
    def test_independent_check_and_gate(self):
        pair = {
            "catalog": "skill",
            "left": {"label": "Java", "parent": None},
            "right": {"label": "Java 语言", "parent": None},
        }
        s = SimpleNamespace(
            dashscope_timeout_seconds=5,
            knowledge_review_model="one",
            knowledge_verify_model="two",
        )

        def answers(*items):
            return json.dumps(
                {
                    "opinions": [
                        {"pair": i, "action": action, "reason": "测试判断"}
                        for i, action in items
                    ]
                }
            ), "stop"

        with patch.object(pairs, "BailianClient") as client:
            calls = client.return_value.chat_json
            calls.side_effect = [
                answers((4, "keep"), (1, "merge"), (2, "related"), (3, "related")),
                answers((3, "related"), (2, "keep")),
            ]
            result = pairs.adjudicate(s, [pair] * 4)
            self.assertEqual(
                [result[i][0] for i in range(1, 5)],
                ["uncertain", "uncertain", "related", "keep"],
            )
            self.assertEqual(
                [c.kwargs["model"] for c in calls.call_args_list], ["one", "two"]
            )
            sent = [
                json.loads(call.args[0][1]["content"])["pairs"]
                for call in calls.call_args_list
            ]
            self.assertEqual(
                [[p["pair"] for p in group] for group in sent], [[1, 2, 3, 4], [2, 3]]
            )
        with patch.object(pairs, "BailianClient") as client:
            client.return_value.chat_json.side_effect = [
                answers((1, "related")),
                answers((1, "related")),
            ]
            self.assertEqual(
                pairs.adjudicate(s, [pair | {"catalog": "function"}])[1][0], "uncertain"
            )
        pair["left"]["label"] = "联系人电话"
        with patch.object(pairs, "BailianClient") as client:
            self.assertEqual(pairs.adjudicate(s, [pair])[1][0], "uncertain")
            client.assert_not_called()


@unittest.skipUnless(os.environ.get("RESUME_WORKFLOW_TEST_URL"), "Needs isolated MySQL")
class ManagementTests(unittest.TestCase):
    def setUp(self):
        self.engine = create_engine(os.environ["RESUME_WORKFLOW_TEST_URL"])
        self.addCleanup(self.engine.dispose)
        self.actor = "test-directory"
        self.prefix = uuid4().hex

    def assert_response(self, model, data):
        # The documented response must preserve field names, nulls and optional keys.
        payload = model.model_validate(data).model_dump(
            mode="json", by_alias=True, exclude_unset=True
        )
        self.assertEqual(payload, data)

    def test_directory_operating_statistics(self):
        settings = SimpleNamespace(
            knowledge_governance_mode="off", knowledge_model_review_enabled=False
        )
        with self.engine.connect() as c:
            totals = overview(c, settings)
            self.assert_response(GovernanceOverview, totals)
            for state in ("manual", "pending", "mapped", "ignored"):
                self.assertEqual(
                    sum(row["sourceCounts"][state] for row in totals["catalogs"]),
                    totals["status"].get(state, {}).get("occurrences", 0),
                )
            for kind in ("judge", "direct"):
                self.assertEqual(
                    sum(row["sourceCounts"][kind] for row in totals["catalogs"]),
                    totals[f"{kind}MappedOccurrences"],
                )
            self.assert_response(
                DirectorySources, sources(c, SourcesQuery(), current_sources(c))
            )

    def test_mapping_source_uses_canonical_lifecycle_and_keeps_outcome_snapshot(self):
        industry = self.new("行业", "industry")
        ref = self.new("岗位", "position", relations={"industry_json": [industry]})
        with self.engine.begin() as c:
            occurrence_id = c.execute(text(
                "INSERT INTO ops_kb_mapping_occurrence "
                "(subject_type,subject_id,path,source_field,catalog,original,term_key,qualifiers,"
                "context,status,reference,is_active) VALUES "
                "('job',1,:path,'title','position','合成来源',:key,JSON_ARRAY(),"
                "'','mapped',:reference,1)"
            ), {"path": "test.source." + self.prefix, "key": self.prefix, "reference": ref}).lastrowid
            c.execute(text(
                "UPDATE ops_kb_mapping_occurrence SET target_name_snapshot='决策时历史名称', "
                "decision_action='bind', decision_source='manual' WHERE id=:id"
            ), {"id": occurrence_id})
            eligible_ids = select(
                literal(occurrence_id).label("id"), literal("合成岗位").label("owner"),
                literal(True).label("confirmed"), literal(0).label("revision"),
                literal(None).label("source_version"),
            ).cte("synthetic_canonical_source")
            view = sources(c, SourcesQuery(catalog="position", status="mapped"), eligible_ids)
            self.assertEqual(view["total"], 1)
            self.assertEqual(view["list"][0]["reference"], ref)
            self.assertEqual(view["list"][0]["targetTable"], "kb_position")
            self.assertEqual(view["list"][0]["targetName"], "决策时历史名称")
            pending = sources(c, SourcesQuery(catalog="position", status="pending"), eligible_ids)
            self.assertEqual(pending["total"], 0)

    def test_company_search_matches_chinese_names_aliases_and_ascii_codes(self):
        label = "合成企业" + self.prefix
        alias = "公开简称" + self.prefix
        internal = "CO" + self.prefix[:12].upper()
        credit = "91" + self.prefix[:16].upper()
        with self.engine.begin() as c:
            company_id = c.execute(
                text(
                    "INSERT INTO kb_company "
                    "(company_name,company_code,unified_code,aliases,state) "
                    "VALUES (:name,:internal,:credit,JSON_ARRAY(:alias),1)"
                ),
                {"name": label, "internal": internal, "credit": credit, "alias": alias},
            ).lastrowid
            ids = current_sources(c, "company")
            for word in (label, alias, internal, credit, credit.lower(), str(company_id)):
                with self.subTest(word=word):
                    result = directory(c, DirectoryQuery(catalog="company", q=word), ids)
                    # An exact numeric id ranks first. Other companies can also
                    # contain its digits in their names or aliases.
                    if word == str(company_id):
                        self.assertGreaterEqual(result["total"], 1)
                    else:
                        self.assertEqual(result["total"], 1)
                    self.assertEqual(result["list"][0]["reference"], str(company_id))
            missing = directory(c, DirectoryQuery(catalog="company", q="未匹配" + self.prefix), ids)
            self.assertEqual(missing["total"], 0)

    def new(self, letter, catalog="skill", *, term=None, **values):
        body = CreateEntry(
            catalog=catalog,
            request_key=uuid4(),
            term={
                "label": self.prefix + letter,
                **({"qualifier": "SKILL"} if catalog == "skill" else {}),
                **(term or {}),
            },
            reason="管理单测",
            **values,
        )
        with self.engine.connect() as c:
            result = create(c, body, self.actor)
            self.assert_response(CreatedTerm, result)
            self.assertEqual(create(c, body, self.actor), result)
            return result["reference"]

    def read_entry(self, catalog, ref):
        with self.engine.connect() as c:
            item = detail(c, catalog, ref, current_sources(c, catalog))
            self.assert_response(DirectoryDetail, item)
            return item

    def modify(self, ref, action="edit", *, catalog="skill", **values):
        item = self.read_entry(catalog, ref)
        request = ChangeTerm(
            catalog=catalog,
            reference=ref,
            revision=item["revision"],
            version=item["version"],
            action=action,
            reason="管理单测",
            request_key=uuid4(),
            **values,
        )
        with self.engine.connect() as c:
            result = change(c, request, self.actor)
            self.assert_response(ChangedTerm, result)
            self.assertEqual(change(c, request, self.actor), result)
            return request, result

    def test_edit_business_fields_without_replacing_other_values(self):
        industry = self.new("行业", "industry")
        position = self.new(
            "岗位",
            "position",
            relations={"industry_json": [industry]},
            attributes={"description": "原岗位职责"},
        )
        _, result = self.modify(
            position, catalog="position", attributes={"source": 10, "level_no": 2}
        )
        self.assertEqual(result["before"], {"source": 100, "level_no": 1})
        self.assertEqual(result["after"], {"source": 10, "level_no": 2})
        row = self.read_entry("position", position)
        self.assertEqual(row["fields"]["description"], "原岗位职责")
        self.assertEqual(row["relations"]["industry_json"]["refs"], [industry])
        for invalid in (
            {"concept_code": "ZW0000000001"},
            {"source": 99},
            {"level_no": 3},
            {"level_no": None},
            {"school_category": "本科"},
        ):
            with self.subTest(invalid=invalid), self.assertRaises(BusinessError):
                self.modify(position, catalog="position", attributes=invalid)
        with self.assertRaises(BusinessError):
            self.modify(
                position, "disable", catalog="position", attributes={"source": 12}
            )
        self.assertEqual(self.read_entry("position", position), row)

        skill = self.new("技能")
        _, result = self.modify(
            skill, attributes={"skill_kind": "TOOL"}, description="工具说明"
        )
        self.assertEqual(
            result["after"], {"description": "工具说明", "skill_kind": "TOOL"}
        )
        with self.assertRaises(BusinessError):
            self.modify(skill, attributes={"skill_kind": "INVALID"})
        self.modify(skill, description="")
        self.assertNotIn("description", self.read_entry("skill", skill)["fields"])

    def test_edit_school_fields_and_major_school_references(self):
        first = self.new("院校一", "school", attributes={"is_985": 1, "is_211": 1})
        second = self.new("院校二", "school")
        self.modify(first, catalog="school", attributes={"is_985": None, "is_211": 0})
        school = self.read_entry("school", first)
        self.assertNotIn("is_985", school["fields"])
        self.assertEqual(school["fields"]["is_211"], 0)
        with self.assertRaises(BusinessError):
            self.modify(first, catalog="school", attributes={"school_code": "00000"})
        major = self.new(
            "专业",
            "major",
            term={"qualifier": "本科"},
            relations={"school_json": [first]},
        )
        row = self.read_entry("major", major)
        self.assertEqual(row["relations"]["school_json"]["refs"], [first])
        self.assertEqual(
            row["fields"]["school_json"], [school["fields"]["school_code"]]
        )
        self.modify(
            major,
            catalog="major",
            attributes={"catalog_kind": None},
            relations={"school_json": [second, first, second]},
        )
        row = self.read_entry("major", major)
        self.assertNotIn("catalog_kind", row["fields"])
        self.assertEqual(row["relations"]["school_json"]["refs"], [second, first])
        self.assertEqual(
            row["relations"]["school_json"]["labels"],
            [self.prefix + "院校二", self.prefix + "院校一"],
        )
        self.modify(major, catalog="major", relations={"school_json": []})
        self.assertEqual(self.read_entry("major", major)["fields"]["school_json"], [])

    def test_switch_certificate_validity_unit_with_explicit_clear(self):
        ref = self.new(
            "证书",
            "certificate",
            term={"qualifier": "机构甲", "certificate_type": 2},
            attributes={"validity_months": 0},
        )
        for invalid in (
            {"validity_days": 60},
            {"certificate_type": 4},
            {"issuer_name": None},
        ):
            with self.subTest(invalid=invalid), self.assertRaises(BusinessError):
                self.modify(ref, catalog="certificate", attributes=invalid)
        attributes = {
            "validity_months": None,
            "validity_days": 60,
            "usage_scope": 2,
            "issuer_name": "机构乙",
            "certificate_type": 3,
        }
        _, result = self.modify(ref, catalog="certificate", attributes=attributes)
        self.assertEqual(result["before"]["validity_months"], 0)
        self.assertEqual(result["after"], attributes)
        fields = self.read_entry("certificate", ref)["fields"]
        self.assertNotIn("validity_months", fields)
        self.assertEqual(fields["validity_days"], 60)

    def test_alias_relationship_scope_stale_cycle_and_disable(self):
        a, b = self.new("甲"), self.new("乙")
        alias = self.prefix + "简写"
        request, result = self.modify(
            a, aliases=[alias], relations={"parent_code": [b]}
        )
        with self.engine.connect() as c:
            self.assertRaises(
                BusinessError,
                change,
                c,
                request.model_copy(update={"request_key": uuid4()}),
                self.actor,
            )
            self.assertFalse(lookup(c, request.version, [("skill", a)]))
            page = directory(
                c, DirectoryQuery(catalog="skill", q=alias), current_sources(c, "skill")
            )
            self.assert_response(DirectoryResult, page)
            self.assertEqual(
                page["list"][0]["relations"]["parent_code"]["labels"],
                [self.prefix + "乙"],
            )
            self.assertIn(
                ("skill", b, "BROADER", False),
                lookup(c, result["version"], [("skill", a)])["skill", a],
            )
        self.assertRaises(BusinessError, self.modify, b, "disable")
        _, edited = self.modify(a, relations={"related_json": [b]})
        with self.engine.connect() as c:
            links = detail(c, "skill", a, current_sources(c, "skill"))["relations"]
            self.assertEqual(links["related_json"]["refs"], [b])
            self.assertTrue(all(not gate for _, _, _, gate in lookup(
                c, edited["version"], [("skill", a)]
            )["skill", a]))
        self.modify(a, relations={"related_json": []})
        self.assertRaises(BusinessError, self.modify, b, relations={"parent_code": [a]})
        self.modify(a, relations={"parent_code": []})
        self.modify(b, "disable")
        self.modify(b, "enable")

    def test_same_catalog_identity_issue_is_durable_and_resolved_once(self):
        a, b = self.new("甲"), self.new("乙")
        with self.engine.begin() as c:
            c.execute(
                text(
                    "UPDATE kb_skill SET aliases=JSON_ARRAY(:label) WHERE concept_code=:a"
                ),
                {"label": self.prefix + "乙", "a": a},
            )
        with self.engine.connect() as c:
            pair = next(
                x for x in pairs.candidates(c, "skill") if x["left"]["reference"] == a
            )
        with self.engine.connect() as c, catalog_transaction(c, "skill"):
            pairs._save(c, pair, "uncertain", "测试同库问题")
        with self.engine.connect() as c:
            self.assertNotIn(pair, list(pairs.candidates(c, "skill")))
            pending = pairs.pending(c, PairQuery(catalog="skill"))
            self.assert_response(PendingPairs, pending)
            question = next(i for i in pending["list"] if i["left"]["reference"] == a)
        body = ResolvePair(
            request_key=uuid4(), id=question["id"], action="keep", reason="确认独立保留"
        )
        result = pairs.decide_pair(self.engine, body, self.actor)
        self.assert_response(PairReceipt, result)
        self.assertEqual(pairs.decide_pair(self.engine, body, self.actor), result)
        self.assertRaises(
            BusinessError,
            pairs.decide_pair,
            self.engine,
            body.model_copy(update={"request_key": uuid4()}),
            self.actor,
        )
        with self.engine.connect() as c:
            item = detail(c, "skill", a, current_sources(c, "skill"))
            self.assertNotIn("standard_code", item["relations"])
            self.assertNotIn(("skill", b, "EXACT", True), lookup(
                c, item["version"], [("skill", a)]
            ).get(("skill", a), []))
            self.assertNotIn(
                question, pairs.pending(c, PairQuery(catalog="skill"))["list"]
            )
