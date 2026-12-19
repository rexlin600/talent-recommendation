"""Cited, complete and current evidence is required for every supported item."""

from datetime import date
from types import SimpleNamespace
from unittest import TestCase

from app.common.evidence_checks import disclosed_values, has_class
from app.common.util.search_document import Redactor
from app.services.recommendation import parallel_verification, plan
from app.services.recommendation.evidence_rules import EventChecks
from app.services.talent.search.events import extract
from app.services.talent.search.passages import projection


class EvidenceChecks(TestCase):
    def guard(self, part, section, text, state="supported", **spec):
        if part in {"accepted", "max_days"}:
            claims = parallel_verification._intent_text(part, spec, text)
            ok = section == "intent" and claims == {state == "supported"}
        else:
            scope = "1/resume_work_experience/1"
            p = {
                "passage_id": "p",
                "scope_key": scope,
                "section": section,
                "source_ref": scope + "/work_content",
                "text": text,
                "revision": 1,
            }
            row = {"scope_id": scope, "kind": section, "events": list(extract(p))}
            person = {
                "resume_sources": [{"resume_id": 1, "revision": 1}],
                "experiences": [row],
                "evidence_passages": [p],
                "evidence_coverage": {section: {"records": 1}},
            }
            rules = {
                "label": "偏好",
                "kind": "other",
                "sections": [section],
                "predicates": [{"part": part, **spec}],
            }
            result = EventChecks(person, date.today()).check(rules, None)
            ok = result["state"] == state and bool(result["evidence_refs"])
        return None if ok else "未通过核实"

    def test_driving_is_neither_a_license_nor_fleet_management(self):
        for quote in [
            "持有 C1 驾照",
            "管理驾驶员和车辆",
            "由司机开车",
            "司机驾驶车辆，本人负责送货",
            "公司要求熟练驾驶",
            "无实际驾驶经验",
            "不会开车",
        ]:
            self.assertTrue(self.guard("driving", "work", quote), quote)
        self.assertTrue(self.guard("driving", "credential", "本人实际驾驶货车"))
        self.assertIsNone(self.guard("driving", "work", "本人实际驾驶货车运送货物"))
        self.assertIsNone(
            self.guard("driving", "work", "本人无实际驾驶经验", state="gap")
        )

    def test_monthly_availability_needs_an_applicable_explicit_intent(self):
        params = {"operator": "in", "values": ["true"]}
        for msg in [
            "曾经可以出差",
            "上份工作经常出差",
            "无法接受出差",
            "不接受出差",
            "可以出差。不接受出差",
        ]:
            self.assertTrue(self.guard("accepted", "intent", msg, **params), msg)
        self.assertTrue(self.guard("accepted", "work", "可接受出差", **params))
        self.assertIsNone(self.guard("accepted", "intent", "可接受出差", **params))
        self.assertIsNone(self.guard("accepted", "intent", "不能出差", "gap", **params))
        params = {"operator": "range", "minimum": 4}
        self.assertIsNone(
            self.guard("max_days", "intent", "本人每月可接受出差五天", **params)
        )
        self.assertTrue(
            self.guard("max_days", "intent", "本人每年可接受出差五天", **params)
        )
        self.assertTrue(
            self.guard("max_days", "intent", "本人每月可接受出差3天", **params)
        )
        self.assertIsNone(
            self.guard("max_days", "intent", "本人每月可接受出差3天", "gap", **params)
        )
        self.assertFalse(disclosed_values("max_days", "每月可接受出差 3-5 天"))

    def test_only_explicit_direct_simultaneous_personal_store_counts_qualify(self):
        spec = {"operator": "range", "minimum": 8, "maximum": 12}
        for msg in [
            "累计管理8家门店",
            "所在团队同期直接管理8家门店",
            "同期直接管理5家门店",
            "同期直接管理12家门店，累计超过30家",
            "同期管理8家门店",
            "直接管理8家门店",
            "参与同期直接管理8家门店",
            "同期直接管理8家门店。同期直接管理6家门店",
        ]:
            self.assertTrue(self.guard("direct_stores", "work", msg, **spec), msg)
        for msg in [
            "本人同期直接管理８家门店",
            "同时直接管理十二家分店",
            "同一时期直管10家门店",
        ]:
            self.assertIsNone(self.guard("direct_stores", "work", msg, **spec), msg)
        # One episode below the threshold does not exclude other periods.
        self.assertTrue(
            self.guard("direct_stores", "work", "同期直接管理6家门店", "gap", **spec)
        )

    def test_credential_generic_projection_needs_same_adopted_and_valid_source(self):
        data = {
            "archive": {
                "resume_certificate": [
                    {
                        "id": 55,
                        "resume_id": 82,
                        "source_revision": 6,
                        "certificate_name": "机动车驾驶证",
                        "credential_scope": "准驾车型 C1",
                        "credential_no": "private",
                    }
                ]
            }
        }
        source = {
            "resume_id": "82",
            "source_type": "resume_certificate",
            "record_id": "55",
            "revision": 6,
        }
        item = {
            "source": source,
            "family": "driver_license",
            "license_classes": ["C1", "C2"],
            "validity_status": "valid",
            "valid_until": "2099-01-01",
            "possession_status": "reported",
        }
        doc = {"active": True, "facts": {"occupational_facts": {"credentials": [item]}}}

        def read():
            return projection(doc, data, Redactor([]))

        full = read()
        (record,) = full["match_scopes"]
        (value,) = record["values"]
        self.assertEqual(value["value_code"], "C1")
        self.assertEqual(value["valid_to"], item["valid_until"])
        self.assertFalse(has_class("准驾车型C10", "C1"))
        self.assertNotIn("private", str(full))
        self.assertIn(
            value["evidence_ref"], {p["passage_id"] for p in full["evidence_passages"]}
        )
        p = plan._spec_predicate(
            {"fact_code": "CRED.CERTIFICATE", "part": "license_class", "values": ["C1"]}
        )
        self.assertIn("match_scopes", p["path"])
        rule = {
            "predicates": [p],
            "fully_structured": True,
            "same_record": True,
            "sections": ["credential"],
            "operator": "all",
        }
        credential = SimpleNamespace(
            source=SimpleNamespace(**source),
            possession_status="reported",
            validity_status="valid",
            issued_on=None,
            valid_from=None,
            valid_until=date(2099, 1, 1),
        )
        facts = SimpleNamespace(
            occupational_facts=SimpleNamespace(credentials=[credential])
        )

        def match():
            return parallel_verification._structured(
                full,
                facts,
                {},
                date(2026, 1, 1),
                rule,
                {x["passage_id"]: x for x in full["evidence_passages"]},
            )

        self.assertEqual(match()["state"], "supported")
        credential.validity_status = "revoked"
        self.assertIsNone(match())
        source["revision"] = 7
        self.assertFalse(read()["match_scopes"])
        source["revision"] = 6
        for status in ("revoked", "unknown", "expired", "suspended"):
            item["validity_status"] = status
            self.assertFalse(read()["match_scopes"])

    def test_education_group_and_major_cannot_cross_records(self):
        person = {
            "resume_sources": [{"resume_id": 7, "revision": 2}],
            "educations": [
                {"id": 1, "resume_id": 7, "school_id": 5, "major_concept_code": "A"},
                {"id": 2, "resume_id": 7, "school_id": 6, "major_concept_code": "B"},
            ],
        }
        rule = {
            "predicates": [
                {"path": "educations", "key": "school_id", "values": [5]},
                {"path": "educations", "key": "major_concept_code", "values": ["B"]},
            ],
            "fully_structured": True,
            "same_record": True,
            "sections": ["education"],
            "operator": "all",
        }

        def match():
            return parallel_verification._structured(
                person, None, {}, date(2026, 1, 1), rule, {}
            )

        self.assertEqual(match()["state"], "unknown")
        person["educations"][0]["major_concept_code"] = "B"
        answer = match()
        self.assertEqual(answer["state"], "supported")
        self.assertEqual(
            {x["scope_key"] for x in answer["evidence_refs"]}, {"7/resume_education/1"}
        )
