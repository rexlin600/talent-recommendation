"""Run the knowledge mapping API against an isolated MySQL and MinIO fixture."""

import json
import os
import unittest
from concurrent.futures import ThreadPoolExecutor
from uuid import uuid4

from app.common.enums.resume_enums import ResumeStatus
from app.models.knowledge import (
    RESUME_MAPPING_SUBJECT,
    kb_mapping_occurrence,
    kb_mapping_review,
)
from app.models.resume import resume_skill
from sqlalchemy import select, text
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

        occurrences = kb_mapping_occurrence.c
        with self.engine.connect() as connection:
            self.assertIsNone(
                connection.scalar(
                    select(occurrences.id).where(
                        occurrences.subject_type == RESUME_MAPPING_SUBJECT,
                        occurrences.subject_id == int(later["id"]),
                    )
                )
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

    def test_legacy_automatic_match_is_hidden_and_retired_on_save(self):
        code, label = self.seed_skill()
        (draft,) = self.create_resumes(label)
        with self.engine.begin() as connection:
            occurrence_id = connection.execute(
                kb_mapping_occurrence.insert().values(
                    subject_type=RESUME_MAPPING_SUBJECT,
                    subject_id=int(draft["id"]),
                    path="skills.0.conceptCode",
                    source_field="skills.0.skillName",
                    catalog="skill",
                    original=label,
                    term_key=label.casefold(),
                    context="",
                    qualifiers=["METHOD", "SKILL"],
                    status="mapped",
                    reference=code,
                )
            ).inserted_primary_key[0]

        for resource in ("groups", "occurrences"):
            page = self.page(resource, resumeId=draft["id"], status="all")
            self.assertEqual(page["total"], 0)
        saved = self.save(draft["id"], draft["revision"], draft["profile"])
        self.assertEqual(self.skill_reference(saved), code)
        occurrences = kb_mapping_occurrence.c
        with self.engine.connect() as connection:
            self.assertEqual(
                connection.execute(
                    select(occurrences.is_active, occurrences.reference).where(
                        occurrences.id == occurrence_id,
                    )
                ).one(),
                (False, code),
            )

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
                    select(kb_mapping_review.c.result).where(
                        kb_mapping_review.c.request_key == request["requestKey"]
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
                    select(kb_mapping_occurrence).where(
                        kb_mapping_occurrence.c.id == int(previous["id"])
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
