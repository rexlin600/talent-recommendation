"""Run the knowledge mapping API against an isolated MySQL and MinIO fixture."""

import json
import os
import unittest
from concurrent.futures import ThreadPoolExecutor
from uuid import uuid4

from sqlalchemy import select, text

from app.common.enums.resume_enums import ResumeStatus
from app.models.knowledge import (
    RESUME_MAPPING_SUBJECT,
    audit_kb_mapping_occurrence,
    audit_kb_mapping_review,
)
from app.models.resume import resume_skill
from tests import test_resume_workflow

RESUMES = "/v1/resumes"
MAPPINGS = "/v1/knowledge/mappings"


@unittest.skipUnless(
    os.environ.get("RESUME_WORKFLOW_TEST_URL"),
    "Set RESUME_WORKFLOW_TEST_URL to an isolated, migrated Docker MySQL schema.",
)
class KnowledgeMappingWorkflowTests(unittest.TestCase):
    # Share the stack and request helpers without collecting the parent suite.
    fixture = test_resume_workflow.ResumeWorkflowTests
    setUpClass = classmethod(fixture.setUpClass.__func__)
    delete_test_bucket = classmethod(fixture.delete_test_bucket.__func__)
    setUp = fixture.setUp
    envelope = fixture.envelope
    structured = fixture.structured
    parse = fixture.parse
    wait_for = fixture.wait_for
    detail = fixture.detail
    confirm = fixture.confirm
    save = fixture.save

    def create_resumes(self, original, count=1):
        ids = []
        for _ in range(count):
            key = uuid4().hex
            receipt = self.structured(
                f"mapping-review-{key}",
                {
                    "basic": {"name": f"词条流程合成候选人 {key}"},
                    "skills": [{"skillName": original, "skillType": 1}],
                },
            )
            ids.append(receipt["resumeId"])
        drafts = self.parse(ids)
        for draft in drafts:
            self.assertEqual(draft["status"], ResumeStatus.REVIEW)
            self.assertIsNone(draft["confirmedAt"])
        return drafts

    def page(self, resource, **query):
        return self.envelope(self.client.get(f"{MAPPINGS}/{resource}", params=query))

    def occurrence(self, record, original, status="pending"):
        page = self.page(
            "occurrences",
            status=status,
            catalog="skill",
            resumeId=record["id"],
            q=original,
        )
        self.assertEqual(page["total"], 1)
        (item,) = page["list"]
        self.assertEqual(item["resumeId"], record["id"])
        self.assertEqual(item["original"], original)
        self.assertEqual(item["status"], status)
        self.assertTrue(item["current"])
        return item

    def selection(self, *items):
        return [{"id": item["id"], "revision": item["revision"]} for item in items]

    def request(self, action, *items, **values):
        return {
            "requestKey": str(uuid4()),
            "action": action,
            "catalog": "skill",
            "items": self.selection(*items),
            "reason": "合成样本词条复核",
            **values,
        }

    def decide(self, request):
        response = self.client.post(f"{MAPPINGS}/decisions", json=request)
        self.assertEqual(response.status_code, 200, response.json())
        return self.envelope(response)

    def seed_skill(self):
        suffix = uuid4().hex
        code = f"QA{suffix.upper()}"
        name = f"合成标准词 {suffix}"
        with self.engine.begin() as connection:
            connection.execute(
                text(
                    "INSERT INTO kb_skill (concept_code, concept_name, skill_kind, aliases) "
                    "VALUES (:code, :name, 'SKILL', JSON_ARRAY())"
                ),
                {"code": code, "name": name},
            )
        return code, name

    def aliases(self, code):
        with self.engine.connect() as connection:
            aliases = connection.execute(
                text("SELECT aliases FROM kb_skill WHERE concept_code = :code"),
                {"code": code},
            ).scalar_one()
        return json.loads(aliases) if isinstance(aliases, str) else aliases

    def skill_reference(self, record):
        (skill,) = record["profile"]["skills"]
        return skill["conceptCode"]

    def active_skill(self, resume_id):
        with self.engine.connect() as connection:
            return connection.execute(
                select(resume_skill.c.skill_name, resume_skill.c.concept_code).where(
                    resume_skill.c.resume_id == int(resume_id),
                    resume_skill.c.is_deleted == 0,
                )
            ).one()

    def _approved_automatic_mapping(self):
        from app.services.knowledge.operations import review

        name = "术语回归" + uuid4().hex[:8]
        (draft,) = self.create_resumes(name)
        confirmed = self.confirm(draft)
        code, _ = self.seed_skill()
        with self.engine.begin() as c:
            c.execute(
                text("UPDATE kb_skill SET concept_name=:name WHERE concept_code=:code"),
                {"name": name, "code": code},
            )
        s = self.settings.model_copy(
            update={
                "knowledge_governance_mode": "live",
                "knowledge_model_review_enabled": False,
            }
        )
        self.assertEqual(
            review(self.engine, s, catalog="skill", terms=[name])["mapped"], 1
        )
        self.assertEqual(
            review(self.engine, s, catalog="skill", terms=[name])["selected"], 0
        )
        item = self.occurrence(confirmed, name, "mapped")
        self.assertTrue(item["autoRevision"])
        return confirmed, item

    def test_automatic_mapping_is_idempotent_and_human_correction_wins(self):
        confirmed, item = self._approved_automatic_mapping()
        replacement, _ = self.seed_skill()
        before = self.request("bind", item, targetReference=replacement)
        self.assertEqual(self.decide(before)["applied"], 0)
        body = self.request("bind", item, targetReference=replacement)
        body["items"][0]["autoRevision"] = item["autoRevision"]
        self.assertEqual(self.decide(body)["applied"], 1)
        self.assertEqual(self.aliases(replacement), [])
        self.assertEqual(
            tuple(self.active_skill(confirmed["id"])), (item["original"], replacement)
        )

    def test_results_are_aggregates_without_personal_evidence(self):
        base = "/v1/knowledge/governance"
        result = self.envelope(self.client.get(base + "/overview"))
        self.assertIn("catalogs", result)
        self.assertNotIn("original", str(result))
        self.assertEqual(self.client.get(base + "/cases").status_code, 404)

    def test_region_review_is_scoped_and_preserves_original_across_confirmation(self):
        raw_location = f"合成待复核地区 {uuid4().hex}"
        with self.engine.begin() as connection:
            connection.execute(
                text(
                    "INSERT IGNORE INTO kb_region "
                    "(region_code, region_name, parent_code, level_no) VALUES "
                    "('110000', '北京市', NULL, 1), ('110105', '朝阳区', '110000', 3)"
                )
            )
        receipt = self.structured(
            f"region-review-{uuid4().hex}",
            {
                "basic": {
                    "name": f"地区复核合成候选人 {uuid4().hex}",
                    "currentLocation": raw_location,
                },
                "intents": [{"expectedCity": raw_location}],
            },
        )
        (draft,) = self.parse([receipt["resumeId"]])
        pending = self.page("occurrences", catalog="region", resumeId=draft["id"])
        self.assertEqual(pending["total"], 2)
        selected = next(
            item for item in pending["list"] if item["path"] == "basic.currentCityCode"
        )
        self.assertEqual(selected["sourceField"], "basic.currentLocation")
        self.assertEqual(selected["original"], raw_location)
        options = self.page("terms", catalog="region", q="110105")
        self.assertEqual(
            [(term["reference"], term["label"]) for term in options["list"]],
            [("110105", "北京市/朝阳区")],
        )

        result = self.decide(
            self.request("bind", selected, catalog="region", targetReference="110105")
        )
        self.assertEqual((result["applied"], result["conflicts"]), (1, []))
        confirmed = self.confirm(self.detail(draft["id"]))
        edited = confirmed["profile"]
        edited["basic"]["reportedAge"] = 28
        saved = self.save(confirmed["id"], confirmed["revision"], edited)
        basic = saved["profile"]["basic"]
        self.assertEqual(
            (
                basic["currentLocationRaw"],
                basic["currentLocation"],
                basic["currentCityCode"],
            ),
            (raw_location, "朝阳区", "110105"),
        )
        self.assertEqual(
            saved["dictionaryLabels"]["regionPath"]["110105"], "北京市/朝阳区"
        )
        self.assertIsNone(saved["profile"]["intents"][0]["expectedCityCode"])
        mapped = self.page(
            "occurrences", catalog="region", resumeId=draft["id"], status="mapped"
        )
        self.assertEqual([item["id"] for item in mapped["list"]], [selected["id"]])
        remaining = self.page("occurrences", catalog="region", resumeId=draft["id"])
        (intent,) = remaining["list"]
        self.assertEqual(intent["path"], "intents.0.expectedCityCode")
        self.decide(
            self.request(
                "bind",
                intent,
                catalog="region",
                targetReference="110105",
                publishAlias=True,
            )
        )
        later_receipt = self.structured(
            f"region-alias-{uuid4().hex}",
            {
                "basic": {
                    "name": f"地区别名合成候选人 {uuid4().hex}",
                    "currentLocation": raw_location,
                }
            },
        )
        (later_draft,) = self.parse([later_receipt["resumeId"]])
        self.assertEqual(later_draft["profile"]["basic"]["currentCityCode"], "110105")

    def test_disclosed_ethnicity_uses_enum_without_creating_knowledge_terms(self):
        from app.services.talent.profile.worker import ProfileWorker

        def create_profile(basic):
            source = self.structured(
                f"ethnicity-review-{uuid4().hex}",
                {"basic": {"name": f"民族词条合成候选人 {uuid4().hex}", **basic}},
            )
            (draft,) = self.parse([source["resumeId"]])
            return draft

        def publish(resume):
            worker = ProfileWorker(self.engine, "ethnicity-test")
            for _ in range(10):
                worker.build(30)
                portrait = self.envelope(
                    self.client.get(f"/v1/talents/{resume['talentId']}/profile")
                )
                if portrait["state"] == 2:
                    return portrait
            self.fail("民族资料未发布")

        raw = f"合成待复核资料 {uuid4().hex}"
        draft = create_profile({"ethnicity": raw})
        confirmed = self.confirm(draft)
        self.assertEqual(draft["profile"]["basic"]["ethnicityRaw"], raw)
        self.assertIsNone(draft["profile"]["basic"]["ethnicityCode"])
        self.assertFalse(
            any(
                row["path"] == "basic.ethnicityCode"
                for row in self.page("occurrences", resumeId=draft["id"])["list"]
            )
        )
        before = publish(confirmed)
        self.assertEqual(
            next(t["name"] for t in before["tags"] if t["tagType"] == 16), raw
        )
        named = create_profile({"ethnicity": "汉"})
        self.assertEqual(named["profile"]["basic"]["ethnicityCode"], "HA")
        portrait = publish(self.confirm(named))
        self.assertEqual(
            next(t["name"] for t in portrait["tags"] if t["tagType"] == 16), "汉族"
        )
        absent = create_profile({"nativePlace": "北京"})
        self.assertIsNone(absent["profile"]["basic"]["ethnicityCode"])

    def test_local_binding_survives_confirmation_without_changing_another_resume(self):
        original = f"合成待绑定词 {uuid4().hex}"
        first, second = self.create_resumes(original, count=2)
        code, label = self.seed_skill()
        terms = self.page("terms", catalog="skill", q=label)
        self.assertEqual([term["reference"] for term in terms["list"]], [code])
        for view, total in (("term", 1), ("resume", 2)):
            grouped = self.page("groups", view=view, q=original, catalog="skill")
            self.assertEqual(
                (grouped["total"], grouped["occurrenceCount"], grouped["resumeCount"]),
                (total, 2, 2),
            )
        selected = self.occurrence(first, original)
        self.assertEqual(selected["revision"], first["revision"])
        self.assertEqual(selected["parseTaskId"], first["profileParseTaskId"])
        self.assertFalse(selected["confirmed"])
        self.assertIsNone(self.skill_reference(first))

        result = self.decide(self.request("bind", selected, targetReference=code))
        self.assertEqual(
            (result["applied"], result["resumeCount"], result["reference"]),
            (1, 1, code),
            result["conflicts"],
        )
        self.assertEqual(result["conflicts"], [])
        patched = self.detail(first["id"])
        self.assertEqual(patched["status"], ResumeStatus.REVIEW)
        self.assertIsNone(patched["confirmedAt"])
        self.assertEqual(
            result["resumes"],
            [{"resumeId": first["id"], "revision": patched["revision"]}],
        )
        self.assertGreater(patched["revision"], first["revision"])
        self.assertEqual(self.skill_reference(patched), code)
        self.assertEqual(self.aliases(code), [])
        self.occurrence(second, original)

        confirmed = self.confirm(patched)
        self.assertEqual(confirmed["status"], ResumeStatus.PARSED)
        self.assertEqual(self.skill_reference(confirmed), code)
        self.assertEqual(tuple(self.active_skill(first["id"])), (original, code))
        mapped = self.occurrence(confirmed, original, "mapped")
        self.assertEqual(mapped["reference"], code)
        self.assertEqual(mapped["id"], selected["id"])
        self.assertEqual(mapped["parseTaskId"], selected["parseTaskId"])
        self.assertEqual(mapped["revision"], confirmed["revision"])
        self.assertEqual(self.detail(second["id"])["revision"], second["revision"])
        self.assertIsNone(self.skill_reference(self.detail(second["id"])))

    def test_adding_mapping_to_confirmed_resume_keeps_original_and_talent_binding(
        self,
    ):
        original = f"合成确认版待绑定词 {uuid4().hex}"
        (draft,) = self.create_resumes(original)
        confirmed = self.confirm(draft)
        self.assertIsNone(self.skill_reference(confirmed))
        self.assertEqual(tuple(self.active_skill(confirmed["id"])), (original, None))
        code, _ = self.seed_skill()
        selected = self.occurrence(confirmed, original)
        self.assertTrue(selected["confirmed"])

        result = self.decide(self.request("bind", selected, targetReference=code))
        self.assertEqual(
            (result["applied"], result["resumeCount"]), (1, 1), result["conflicts"]
        )
        self.assertEqual(result["conflicts"], [])
        latest = self.detail(confirmed["id"])
        self.assertEqual(latest["status"], ResumeStatus.PARSED)
        self.assertEqual(latest["talentId"], confirmed["talentId"])
        self.assertIsNotNone(latest["talentId"])
        self.assertEqual(latest["confirmedAt"], confirmed["confirmedAt"])
        self.assertGreater(latest["revision"], confirmed["revision"])
        self.assertEqual(self.skill_reference(latest), code)
        self.assertEqual(tuple(self.active_skill(confirmed["id"])), (original, code))

    def test_publishing_an_alias_rematches_a_later_independent_parse(self):
        original = f"合成别名 {uuid4().hex}"
        draft, other_draft = self.create_resumes(original, count=2)
        code, label = self.seed_skill()
        selected = self.occurrence(draft, original)
        other_selected = self.occurrence(other_draft, original)
        source_url = (
            f"{RESUMES}/{draft['id']}/parse-tasks/{selected['parseTaskId']}/source"
        )
        evidence_before = self.envelope(self.client.get(source_url))
        request = self.request(
            "bind", selected, targetReference=code, publishAlias=True
        )

        with ThreadPoolExecutor(max_workers=2) as pool:
            result, duplicate = pool.map(self.decide, (request, request))
        self.assertEqual(
            (result["applied"], result["resumeCount"]), (1, 1), result["conflicts"]
        )
        self.assertEqual(result["conflicts"], [])
        self.assertEqual(duplicate, result)
        self.assertEqual(self.decide(request), result)
        self.envelope(
            self.client.post(
                f"{MAPPINGS}/decisions",
                json={**request, "reason": "合成样本不同审核决定"},
            ),
            409,
        )
        self.assertEqual(self.aliases(code), [original])
        reviewed = self.detail(draft["id"])
        self.assertEqual(self.skill_reference(reviewed), code)
        self.assertEqual(reviewed["dictionaryLabels"]["skill"][code], label)
        self.assertEqual(tuple(self.active_skill(draft["id"])), (original, code))
        self.assertEqual(
            self.occurrence(reviewed, original, "mapped")["id"], selected["id"]
        )
        self.assertEqual(self.envelope(self.client.get(source_url)), evidence_before)
        self.occurrence(other_draft, original)
        candidate = self.page("terms", catalog="skill", q=original)
        self.assertIn(
            {"reference": code, "label": label},
            [
                {name: term[name] for name in ("reference", "label")}
                for term in candidate["list"]
            ],
        )

        (later,) = self.create_resumes(original)
        self.assertEqual(self.skill_reference(later), code)
        saved = self.save(
            other_draft["id"], other_draft["revision"], other_draft["profile"]
        )
        self.assertEqual(self.skill_reference(saved), code)

        occurrences = audit_kb_mapping_occurrence.c
        with self.engine.connect() as connection:
            self.assertEqual(
                connection.scalar(
                    select(occurrences.reference).where(
                        occurrences.subject_type == RESUME_MAPPING_SUBJECT,
                        occurrences.subject_id == int(later["id"]),
                        occurrences.catalog == "skill",
                        occurrences.is_active.is_(True),
                    )
                ),
                code,
            )
            self.assertFalse(
                connection.scalar(
                    select(occurrences.is_active).where(
                        occurrences.id == int(other_selected["id"]),
                    )
                )
            )
        for record in (later, saved):
            for status in ("all", "mapped"):
                for resource in ("groups", "occurrences"):
                    page = self.page(
                        resource, resumeId=record["id"], catalog="skill", status=status
                    )
                    self.assertEqual(page["total"], 0)

            item = self.sources(record["id"])[0]
            self.assertEqual((item["reference"], item["method"]), (code, "alias"))

    def sources(self, resume_id):
        return self.envelope(
            self.client.get(
                "/v1/knowledge/sources",
                params={
                    "catalog": "skill",
                    "subjectType": "resume",
                    "subjectId": resume_id,
                },
            )
        )["list"]

    def test_direct_match_keeps_locator_outside_review_queue(self):
        code, label = self.seed_skill()
        (draft,) = self.create_resumes(label)
        (item,) = self.sources(draft["id"])
        self.assertEqual((item["reference"], item["method"]), (code, "name"))
        for resource in ("groups", "occurrences"):
            page = self.page(resource, resumeId=draft["id"], status="all")
            self.assertEqual(page["total"], 0)
        saved = self.save(draft["id"], draft["revision"], draft["profile"])
        self.assertEqual(self.skill_reference(saved), code)
        (after,) = self.sources(draft["id"])
        self.assertEqual(after["id"], item["id"])
        detail = self.envelope(
            self.client.get(
                "/v1/knowledge/entry", params={"catalog": "skill", "reference": code}
            )
        )
        self.assertEqual(detail["counts"]["resume"], 1)

    def test_bulk_decision_is_scoped_to_visible_sense_and_explicit_sources(self):
        code, _ = self.seed_skill()
        original = "分组核对 " + uuid4().hex
        records = self.create_resumes(original, count=3)
        rows = [self.occurrence(record, original) for record in records]
        o = audit_kb_mapping_occurrence
        with self.engine.begin() as c:
            c.execute(
                o.update()
                .where(o.c.id.in_([int(row["id"]) for row in rows]))
                .values(status="manual", issue_type="synonym", sense_key="a" * 64)
            )
        page = self.envelope(
            self.client.get(
                "/v1/knowledge/sources",
                params={
                    "grouped": True,
                    "q": original,
                    "issue": "synonym",
                    "catalog": "skill",
                },
            )
        )
        self.assertEqual([x["count"] for x in page["list"]], [3])
        self.assertIsNone(page["list"][0]["method"])
        request = self.request(
            "bind",
            *rows[:2],
            targetReference=code,
            publishAlias=True,
            selectedOnly=True,
        )
        for item in request["items"]:
            item["sense"] = "a" * 64
        with self.engine.begin() as c:
            c.execute(
                o.update()
                .where(o.c.id == int(rows[1]["id"]))
                .values(sense_key="b" * 64)
            )
        result = self.decide(request)
        self.assertEqual(result["applied"], 1)
        self.assertEqual(len(result["conflicts"]), 1)
        for record in records[1:]:
            self.assertEqual(self.sources(record["id"])[0]["status"], "manual")

    def test_stale_revision_isolated_from_reopened_ignored_and_deferred_occurrences(
        self,
    ):
        original = f"合成可重新处理词 {uuid4().hex}"
        first, second, third = self.create_resumes(original, count=3)
        ignored = self.occurrence(first, original)
        deferred = self.occurrence(second, original)
        old_third = self.occurrence(third, original)
        previous_decisions = []
        for action, item in (("ignore", ignored), ("defer", deferred)):
            request = self.request(action, item)
            receipt = self.decide(request)
            previous_decisions.append((request, receipt))
            self.assertEqual((receipt["applied"], receipt["resumeCount"]), (1, 1))
            self.assertEqual(receipt["conflicts"], [])
        reopened = [
            self.occurrence(first, original, "ignored"),
            self.occurrence(second, original, "deferred"),
        ]
        for before in (first, second):
            after = self.detail(before["id"])
            self.assertGreater(after["revision"], before["revision"])
            self.assertEqual(after["status"], ResumeStatus.REVIEW)
            self.assertIsNone(after["confirmedAt"])

        updated_profile = third["profile"]
        updated_profile["basic"]["currentLocation"] = "合成档案新修订"
        new_third = self.save(third["id"], third["revision"], updated_profile)
        code, _ = self.seed_skill()
        request = self.request("bind", old_third, *reopened, targetReference=code)
        receipt = self.decide(request)
        self.assertEqual((receipt["applied"], receipt["resumeCount"]), (2, 2))
        self.assertEqual(
            [conflict["id"] for conflict in receipt["conflicts"]], [old_third["id"]]
        )
        self.assertTrue(receipt["conflicts"][0]["reason"])
        self.assertEqual(self.decide(request), receipt)
        for row in (first, second):
            latest = self.detail(row["id"])
            self.assertEqual(latest["status"], ResumeStatus.REVIEW)
            self.assertEqual(self.skill_reference(latest), code)
        untouched = self.detail(third["id"])
        self.assertEqual(untouched["revision"], new_third["revision"])
        self.assertIsNone(self.skill_reference(untouched))
        self.occurrence(untouched, original)
        with self.engine.connect() as connection:
            for request, receipt in previous_decisions:
                audit = connection.scalar(
                    select(audit_kb_mapping_review.c.result).where(
                        audit_kb_mapping_review.c.request_key == request["requestKey"]
                    )
                )
                self.assertEqual(audit["selection"], request["items"])
                self.assertEqual(audit["receipt"], receipt)

    def test_creating_term_and_attaching_source_publishes_once(self):
        original = f"合成新词 {uuid4().hex}"
        (draft,) = self.create_resumes(original)
        selected = self.occurrence(draft, original)
        request = self.request(
            "create", selected, newTerm={"label": original, "qualifier": "SKILL"}
        )
        initial = self.decide(request)
        self.assertEqual((initial["applied"], initial["resumeCount"]), (1, 1))
        self.assertEqual(initial["conflicts"], [])
        code = initial["reference"]
        self.assertTrue(code)
        self.assertEqual(self.decide(request), initial)
        result = self.page("terms", catalog="skill", q=original)
        self.assertEqual(result["total"], 1)
        self.assertEqual(result["list"][0]["reference"], code)
        latest = self.detail(draft["id"])
        self.assertEqual(latest["status"], ResumeStatus.REVIEW)
        self.assertIsNone(latest["confirmedAt"])
        self.assertEqual(self.skill_reference(latest), code)

    def test_changing_a_source_retires_the_old_occurrence(self):
        suffix = uuid4().hex
        original = f"合成原词 {suffix}"
        replacement = f"合成新原词 {suffix}"
        (draft,) = self.create_resumes(original)
        previous = self.occurrence(draft, original)
        self.decide(self.request("ignore", previous))
        current = self.detail(draft["id"])
        current["profile"]["skills"][0]["skillName"] = replacement
        updated = self.save(draft["id"], current["revision"], current["profile"])
        revised = self.occurrence(updated, replacement)
        self.assertNotEqual(revised["id"], previous["id"])
        self.assertIsNone(revised["parseTaskId"])
        self.assertEqual(
            self.page("occurrences", resumeId=draft["id"], q=original, status="all")[
                "total"
            ],
            0,
        )
        with self.engine.connect() as connection:
            prior = (
                connection.execute(
                    select(audit_kb_mapping_occurrence).where(
                        audit_kb_mapping_occurrence.c.id == int(previous["id"])
                    )
                )
                .mappings()
                .one()
            )
        self.assertFalse(prior["is_active"])
        self.assertEqual(prior["status"], "ignored")
        self.assertIsNotNone(prior["review_id"])

    def test_concurrent_creates_with_distinct_requests_share_the_catalog_lock(self):
        original = f"合成并发新词 {uuid4().hex}"
        drafts = self.create_resumes(original, count=2)
        requests = [
            self.request(
                "create",
                self.occurrence(draft, original),
                newTerm={"label": original, "qualifier": "SKILL"},
            )
            for draft in drafts
        ]
        with ThreadPoolExecutor(max_workers=2) as pool:
            results = list(
                pool.map(
                    lambda request: self.client.post(
                        f"{MAPPINGS}/decisions", json=request
                    ),
                    requests,
                )
            )
        self.assertEqual(
            sorted(response.status_code for response in results),
            [200, 409],
            [response.json() for response in results],
        )
        self.assertEqual(self.page("terms", catalog="skill", q=original)["total"], 1)

    def test_portrait_extracted_tool_enters_review_and_published_alias_is_reused(self):
        from app.models.talent import talent_portrait, talent_portrait_signal
        from app.services.talent.profile.worker import ProfileWorker
        from tests.test_profile_worker_workflow import ProfileLifecycleTests

        token = f"TestSuite{uuid4().hex[:12]}"
        standard = f"合成软件 {uuid4().hex}"
        work = [
            {"companyName": "合成公司", "responsibilities": f"使用{token}整理数据。"}
        ]
        worker = ProfileWorker(self.engine, "portrait-test")

        def publish(owner):
            for _ in range(10):
                worker.build(20)
                with self.engine.connect() as connection:
                    state = connection.scalar(
                        select(talent_portrait.c.state).where(
                            talent_portrait.c.talent_id == owner
                        )
                    )
                if state == 2:
                    return
            self.fail("画像未发布")

        def practiced_tool(owner, label):
            table = talent_portrait_signal.c
            profile = talent_portrait.c
            with self.engine.connect() as connection:
                return connection.scalar(
                    select(table.concept_code)
                    .select_from(
                        talent_portrait_signal.join(
                            talent_portrait,
                            table.profile_id == profile.id,
                        )
                    )
                    .where(
                        profile.talent_id == owner,
                        table.profile_version == profile.profile_version,
                        table.relation_type == "practiced_skill",
                        table.details_json["name"].as_string() == label,
                    )
                )

        rid, owner = ProfileLifecycleTests.intake(self, work)
        publish(owner)
        pending = self.page("occurrences", resumeId=str(rid), q=token)["list"]
        self.assertEqual(len(pending), 1)
        item = pending[0]
        self.assertEqual((item["talentId"], item["original"]), (str(owner), token))
        self.assertIn(token, item["context"])
        before = self.detail(str(rid))["revision"]
        decision = self.request(
            "create",
            item,
            publishAlias=True,
            newTerm={"label": standard, "qualifier": "TOOL"},
        )
        receipt = self.decide(decision)
        self.assertEqual((receipt["applied"], receipt["conflicts"]), (1, []))
        self.assertEqual(self.decide(decision), receipt)
        code = receipt["reference"]
        self.assertTrue(code)
        self.assertEqual(self.detail(str(rid))["revision"], before)
        publish(owner)
        self.assertEqual(practiced_tool(owner, standard), code)
        reviewed = self.page(
            "occurrences", resumeId=str(rid), q=token, status="mapped"
        )["list"]
        self.assertEqual(
            [(row["id"], row["reference"]) for row in reviewed], [(item["id"], code)]
        )
        self.assertIn(token.casefold(), self.aliases(code))
        later_id, later = ProfileLifecycleTests.intake(self, work)
        publish(later)
        self.assertEqual(practiced_tool(later, standard), code)
        self.assertEqual(
            self.page("occurrences", resumeId=str(later_id), q=token)["total"], 0
        )

    def test_structured_portrait_reuses_archive_occurrence_and_freezes_aliases(self):
        from app.services.talent.profile.worker import ProfileWorker

        raw = f"合成技能 {uuid4().hex}"
        first_draft, alias_source = self.create_resumes(raw, count=2)
        first = self.confirm(first_draft)
        worker = ProfileWorker(self.engine, "portrait-snapshot-test")

        def portrait(doc):
            return self.envelope(
                self.client.get(f"/v1/talents/{doc['talentId']}/profile")
            )

        def publish(doc):
            for _ in range(10):
                worker.build(30)
                result = portrait(doc)
                if result["state"] == 2:
                    return result
            self.fail("画像未发布")

        published = publish(first)
        occurrence = self.occurrence(first, raw)
        self.assertIsNone(occurrence["talentId"])
        tag = next(t for t in published["tags"] if t["name"] == raw)
        self.assertIsNone(tag["conceptCode"])
        self.assertEqual(tag["review"]["path"], occurrence["path"])
        self.assertEqual(tag["review"]["resumeId"], first["id"])

        code, name = self.seed_skill()
        self.decide(
            self.request(
                "bind",
                self.occurrence(alias_source, raw),
                targetReference=code,
                publishAlias=True,
            )
        )
        self.assertEqual(portrait(first), published)
        (later_draft,) = self.create_resumes(raw)
        later = self.confirm(later_draft)
        latest = publish(later)
        self.assertIn(
            (name, code), [(t["name"], t["conceptCode"]) for t in latest["tags"]]
        )

        self.decide(self.request("bind", occurrence, targetReference=code))
        rebuilt = publish(first)
        self.assertIn(
            (name, code), [(t["name"], t["conceptCode"]) for t in rebuilt["tags"]]
        )
        with self.engine.begin() as connection:
            connection.execute(
                text("UPDATE kb_skill SET state=2 WHERE concept_code=:code"),
                {"code": code},
            )
        self.assertEqual(portrait(later), latest)
        self.assertEqual(portrait(first), rebuilt)
        (new_draft,) = self.create_resumes(raw)
        newest = self.confirm(new_draft)
        new_profile = publish(newest)
        self.assertIn(
            (raw, None), [(t["name"], t["conceptCode"]) for t in new_profile["tags"]]
        )
        self.assertEqual(self.occurrence(newest, raw)["path"], occurrence["path"])

        # Rebuilding a portrait from the same source must preserve its frozen
        # decision. A new archive revision can observe the disabled target.
        self.envelope(
            self.client.post(
                f"/v1/talents/{first['talentId']}/profile/rebuild",
                json={
                    "expectedTalentVersion": rebuilt["talentVersion"],
                    "expectedProfileVersion": rebuilt["profileVersion"],
                    "reason": "按当前简历档案重建",
                },
            )
        )
        after_disable = publish(first)
        self.assertIn(
            (name, code), [(t["name"], t["conceptCode"]) for t in after_disable["tags"]]
        )
        current = self.detail(first["id"])
        edited = current["profile"]
        edited["basic"]["reportedAge"] = 28
        self.save(first["id"], current["revision"], edited)
        changed_source = publish(first)
        raw_tag = next(t for t in changed_source["tags"] if t["name"] == raw)
        self.assertIsNone(raw_tag["conceptCode"])
        replacement = self.occurrence(first, raw)
        self.assertTrue(replacement["editable"])
        self.assertIsNone(replacement["talentId"])
        self.assertEqual(raw_tag["review"]["path"], replacement["path"])
        new_code, new_name = self.seed_skill()
        self.assertEqual(
            self.decide(self.request("bind", replacement, targetReference=new_code))[
                "applied"
            ],
            1,
        )
        final = publish(first)
        self.assertIn(
            (new_name, new_code), [(t["name"], t["conceptCode"]) for t in final["tags"]]
        )
