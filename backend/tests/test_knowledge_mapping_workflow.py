"""Run the knowledge mapping API against an isolated MySQL and MinIO fixture."""

import json
import os
import unittest
from concurrent.futures import ThreadPoolExecutor
from unittest.mock import patch
from uuid import uuid4

import httpx
from pydantic import SecretStr
from sqlalchemy import select, text

from app.cli.bailian_cli import BailianClient
from app.common.enums.resume_enums import ResumeStatus
from app.models.knowledge import (
    RESUME_MAPPING_SUBJECT,
    ops_kb_mapping_occurrence,
    ops_kb_mapping_review_event,
)
from app.models.resume import resume_skill
from app.services.knowledge.ops_occurrence import sync as sync_operations
from tests import test_resume_workflow

RESUMES = "/v1/resumes"
MAPPINGS = "/v1/knowledge/operations/mappings"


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
    upload_profile = fixture.upload_profile
    parse = fixture.parse
    wait_for = fixture.wait_for
    detail = fixture.detail
    confirm = fixture.confirm
    save = fixture.save

    def create_resumes(self, original, count=1):
        ids = []
        for _ in range(count):
            key = uuid4().hex
            receipt = self.upload_profile(
                f"mapping-review-{key}",
                {
                    "basic": {"name": f"词条流程合成候选人 {key}"},
                    "skills": [{"skillName": original, "skillType": 1}],
                },
            )
            ids.append(receipt["resumeId"])
        drafts = self.parse(ids)
        for draft in drafts:
            self.assertEqual(draft["status"], ResumeStatus.PARSED)
            self.assertIsNotNone(draft["confirmedAt"])
        return drafts

    def page(self, resource, **query):
        base = "/v1/knowledge/management" if resource == "terms" else MAPPINGS
        return self.envelope(self.client.get(f"{base}/{resource}", params=query))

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
        code = f"SK{suffix[:10].upper()}"
        # Numeric runs in random UUIDs correctly trigger contact masking.
        label = suffix.translate(str.maketrans("0123456789", "ghijklmnop"))
        name = f"合成标准词 {label}"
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

    def test_fillers_never_create_review_work_or_replace_source_text(self):
        from app.services.knowledge.operations import review

        (pause,) = self.create_resumes("嗯嗯")
        self.assertEqual(self.active_skill(pause["id"]).skill_name, "嗯嗯")
        for status in ("pending", "manual"):
            page = self.page(
                "occurrences", status=status, catalog="skill", resumeId=pause["id"]
            )
            self.assertEqual(page["total"], 0)

        code, name = self.seed_skill()
        original = f"那个{name}啊"
        (draft,) = self.create_resumes(original)
        settings = self.settings.model_copy(
            update={
                "knowledge_governance_mode": "live",
                "knowledge_model_review_enabled": False,
            }
        )
        outcome = review(self.engine, settings, catalog="skill", terms=[original])
        self.assertEqual(outcome["mapped"], 1)
        self.assertEqual(self.occurrence(draft, original, "mapped")["reference"], code)
        self.assertEqual(tuple(self.active_skill(draft["id"])), (original, code))
        self.assertEqual(self.aliases(code), [])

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

    def test_scope_recheck_withdraws_only_machine_added_specialties(self):
        from app.services.knowledge.scope_review import recheck

        word = "合成付款审核" + "".join(chr(65 + b % 26) for b in uuid4().bytes[:5])
        machine, manual, protected = self.create_resumes(word, 3)
        code, _ = self.seed_skill()
        with self.engine.begin() as c:
            c.execute(
                text(
                    "UPDATE kb_skill SET concept_name=:label WHERE concept_code=:code"
                ),
                {"label": "网银" + word, "code": code},
            )
            for record, method in (
                (machine, "judge"),
                (manual, "manual"),
                (protected, "judge"),
            ):
                args = {"owner": record["id"], "code": code, "method": method}
                c.execute(
                    text(
                        "UPDATE resume_skill SET concept_code=:code WHERE resume_id=:owner AND is_deleted=0"
                    ),
                    args,
                )
                c.execute(
                    text("""UPDATE ops_kb_mapping_occurrence SET reference=:code,status='mapped',
                    decision_source=:method,mapping_method=:method,decision_action='bind',auto_revision=9
                    WHERE subject_id=:owner AND subject_type='resume' AND catalog='skill'
                    AND path='skills.0.conceptCode' AND is_active=1"""),
                    args,
                )
            c.execute(
                text("""UPDATE resume_archive_state SET manual_profile_protection=JSON_OBJECT('basic',true)
                              WHERE resume_id=:owner"""),
                {"owner": protected["id"]},
            )
        settings = self.settings.model_copy(
            update={"knowledge_governance_mode": "live"}
        )
        with patch.object(
            BailianClient, "chat_json", side_effect=AssertionError("local repair only")
        ):
            self.assertEqual(
                recheck(
                    self.engine, settings, catalog="skill", terms=[word], batch_size=1
                )["selected"],
                1,
            )
            self.assertEqual(self.active_skill(machine["id"]).concept_code, code)
            result = recheck(
                self.engine,
                settings,
                apply=True,
                catalog="skill",
                terms=[word],
                batch_size=1,
            )
            self.assertEqual(result["requeued"], 1)
            self.assertEqual(
                recheck(self.engine, settings, catalog="skill", terms=[word])[
                    "selected"
                ],
                0,
            )
        self.assertIsNone(self.active_skill(machine["id"]).concept_code)
        self.assertEqual(self.active_skill(machine["id"]).skill_name, word)
        self.assertEqual(self.occurrence(machine, word)["status"], "pending")
        for untouched in (manual, protected):
            self.assertEqual(self.active_skill(untouched["id"]).concept_code, code)

    def test_new_alias_rebinds_old_machine_abstention_but_never_a_manual_edit(self):
        from app.services.knowledge.operations import review

        name = "归一复查" + uuid4().hex[:10].translate(
            str.maketrans("0123456789", "ghijklmnop")
        )
        first, second = [self.confirm(r) for r in self.create_resumes(name, 2)]
        code, _ = self.seed_skill()
        with self.engine.begin() as c:
            for record, method in [(first, "judge"), (second, "manual")]:
                c.execute(
                    text("""UPDATE ops_kb_mapping_occurrence
                    SET status='manual', mapping_method=:method,
                        suggestion_json=JSON_OBJECT('reviewPolicy',3)
                    WHERE is_active AND subject_id=:owner AND subject_type='resume' AND original=:name"""),
                    {"owner": record["id"], "method": method, "name": name},
                )
            c.execute(
                text(
                    "UPDATE kb_skill SET aliases=JSON_ARRAY(:name) WHERE concept_code=:code"
                ),
                {"code": code, "name": name},
            )
        settings = self.settings.model_copy(
            update={
                "knowledge_governance_mode": "live",
                "knowledge_model_review_enabled": True,
            }
        )
        with patch.object(
            BailianClient, "chat_json", side_effect=AssertionError("must stay local")
        ):

            def repeat(**args):
                return review(
                    self.engine,
                    settings,
                    10,
                    terms=[name],
                    catalog="skill",
                    known_only=True,
                    **args,
                )

            self.assertEqual(repeat(shadow=True)["proposed_bind"], 1)
            self.assertEqual(repeat()["mapped"], 1)
            self.assertEqual(repeat()["selected"], 0)
        self.assertEqual(self.active_skill(first["id"]).concept_code, code)
        self.assertIsNone(self.active_skill(second["id"]).concept_code)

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

    def test_manually_protected_source_is_reviewable_but_not_a_judge_failure(self):
        from app.models.resume import resume_archive_state
        from app.services.knowledge.operations import review
        from app.services.knowledge.source_review_routing import PROTECTED_REASON

        original = "人工保护合成词 " + "".join(chr(65 + b % 26) for b in uuid4().bytes)
        protected, other = self.create_resumes(original, count=2)
        selected = self.occurrence(protected, original)
        edited_profile = protected["profile"]
        edited_profile["basic"]["workStartYear"] = 2021
        edited = self.save(protected["id"], protected["revision"], edited_profile)
        source_path = "/v1/knowledge/operations/sources"
        common = {"occurrenceId": selected["id"], "catalog": "skill"}
        manual = self.envelope(
            self.client.get(source_path, params={**common, "status": "manual"})
        )
        self.assertEqual(manual["total"], 1)
        self.assertEqual(manual["list"][0]["reason"], PROTECTED_REASON)
        self.assertIsNone(manual["list"][0].get("method"))
        self.assertEqual(
            self.envelope(
                self.client.get(
                    source_path,
                    params={**common, "status": "pending"},
                )
            )["total"],
            0,
        )
        source = self.occurrence(edited, original, "manual")
        self.assertEqual(source["decisionReason"], PROTECTED_REASON)
        o = ops_kb_mapping_occurrence.c
        with self.engine.connect() as c:
            self.assertEqual(
                c.scalar(select(o.status).where(o.id == int(source["id"]))), "pending"
            )
        s = self.settings.model_copy(
            update={
                "knowledge_governance_mode": "live",
                "knowledge_model_review_enabled": False,
            }
        )
        from app.services.knowledge.judge import prepare

        with patch(
            "app.services.knowledge.operations.prepare", wraps=prepare
        ) as prepare_term:
            self.assertEqual(
                review(self.engine, s, catalog="skill", terms=[original])["selected"], 1
            )
            prepare_term.assert_called_once()
            rows = prepare_term.call_args.args[1].rows
            self.assertNotIn(int(source["id"]), [row.id for row in rows])

        code, _ = self.seed_skill()
        grouped = self.envelope(
            self.client.get(
                source_path,
                params={
                    "catalog": "skill",
                    "status": "manual",
                    "grouped": True,
                    "q": original,
                },
            )
        )
        (group,) = grouped["list"]
        self.assertEqual(group["groupCount"], 1)
        bound = self.decide(
            self.request(
                "bind",
                targetReference=code,
                group={"sense": group["sense"], "token": group["groupToken"]},
            )
        )
        self.assertEqual(bound["applied"], 1)
        self.assertEqual(tuple(self.active_skill(edited["id"])), (original, code))
        self.assertEqual(tuple(self.active_skill(other["id"])), (original, None))
        a = resume_archive_state.c
        with self.engine.connect() as c:
            guard = c.scalar(
                select(a.manual_profile_protection).where(
                    a.resume_id == int(edited["id"])
                )
            )
            self.assertTrue(guard)
            self.assertTrue(guard["workStartEdited"])

    def model_settings(self):
        return self.settings.model_copy(
            update={
                "knowledge_governance_mode": "live",
                "knowledge_model_review_enabled": True,
                "dashscope_api_key": SecretStr("synthetic"),
                "knowledge_web_search_enabled": False,
                "knowledge_review_model": "primary",
                "knowledge_verify_model": "independent",
            }
        )

    def test_successful_uncertainty_routes_manual_but_http_retry_stays_pending(self):
        from app.services.knowledge.operations import review

        s = self.model_settings()
        reason = "候选含义尚需人工确认"
        suffix = "".join(chr(65 + b % 26) for b in uuid4().bytes[:6])
        uncertain_term = "模型待确认 " + suffix
        retry_term = "网络重试 " + suffix
        (uncertain_source,) = self.create_resumes(uncertain_term)
        (retry_source,) = self.create_resumes(retry_term)

        def simulate(messages, **_):
            data = json.loads(messages[1]["content"])
            if "repair" in data:
                req = httpx.Request("POST", "https://synthetic.invalid")
                raise httpx.HTTPStatusError(
                    "synthetic", request=req, response=httpx.Response(503, request=req)
                )
            # The incomplete batch requires a retry only for the missing answer.
            group = next(g for g in data["groups"] if g["label"] == uncertain_term)
            return json.dumps(
                {
                    "decisions": [
                        {
                            "group": group["group"],
                            "action": "UNCERTAIN",
                            "need": "SOURCE",
                            "reason": reason,
                        }
                    ]
                }
            ), "stop"

        with patch.object(BailianClient, "chat_json", side_effect=simulate) as model:
            outcome = review(
                self.engine, s, catalog="skill", terms=[uncertain_term, retry_term]
            )
            self.assertEqual(model.call_count, 2)
            repair = json.loads(model.call_args.args[0][1]["content"])
            self.assertEqual([g["label"] for g in repair["groups"]], [retry_term])
        self.assertEqual((outcome["manual"], outcome["retry"]), (1, 1))
        manual = self.occurrence(uncertain_source, uncertain_term, "manual")
        pending = self.occurrence(retry_source, retry_term)
        self.assertEqual(manual["decisionReason"], reason)
        ops_path = "/v1/knowledge/operations/sources"

        def page(id_, status):
            return self.envelope(
                self.client.get(
                    ops_path,
                    params={
                        "occurrenceId": id_,
                        "catalog": "skill",
                        "status": status,
                    },
                )
            )["list"]

        self.assertEqual(page(manual["id"], "manual")[0]["method"], "judge")
        self.assertEqual(page(pending["id"], "manual"), [])
        (pending_result,) = page(pending["id"], "pending")
        (attempt,) = pending_result["automaticReview"]
        self.assertEqual(
            (attempt["code"], attempt["httpStatus"]), ("request_http", 503)
        )

    def test_batch_normalization_uses_one_call_and_only_rechecks_one_ambiguity(self):
        from app.services.knowledge.operations import review

        seed = uuid4().bytes
        suffix = "".join(chr(65 + b % 26) for b in seed[:2])
        # Give every run independent bigrams. Previously seeded candidates
        # would otherwise turn the 50 simple comparisons into ambiguous ones.
        words = [
            "".join(chr(0x5200 + 0x1000 * j + 10 * seed[2 + j] + i) for j in range(4))
            + suffix
            for i in range(50)
        ]
        codes = {word: "SK" + uuid4().hex[:10].upper() for word in words}
        receipt = self.upload_profile(
            "knowledge-batch-" + uuid4().hex,
            {
                "basic": {"name": "合成批量归一候选人" + suffix},
                "skills": [{"skillName": word, "skillType": 1} for word in words],
            },
        )
        (record,) = self.parse([receipt["resumeId"]])
        with self.engine.begin() as c:
            c.execute(
                text(
                    "INSERT INTO kb_skill (concept_code, concept_name, skill_kind, aliases) "
                    "VALUES (:code, :name, 'SKILL', JSON_ARRAY())"
                ),
                [{"name": word + "能力", "code": code} for word, code in codes.items()],
            )

        def simulate(messages, **kwargs):
            groups = json.loads(messages[1]["content"])["groups"]
            decisions = []
            for g in reversed(groups):
                if kwargs["operation"] == "judge" and g["label"] == ambiguous:
                    decisions.append(
                        {
                            "group": g["group"],
                            "action": "UNCERTAIN",
                            "need": "AMBIGUOUS",
                            "reason": "需复核候选的适用范围",
                        }
                    )
                else:
                    ref = next(
                        o["ref"]
                        for o in g["options"]
                        if o["label"] == g["label"] + "能力"
                    )
                    decisions.append(
                        {
                            "group": g["group"],
                            "action": "BIND",
                            "target": ref,
                            "reason": "同一技能",
                        }
                    )
            return json.dumps({"decisions": decisions}), "stop"

        def process(**kwargs):
            return review(
                self.engine,
                self.model_settings(),
                catalog="skill",
                terms=words,
                limit=50,
                **kwargs,
            )

        with patch.object(BailianClient, "chat_json", side_effect=simulate) as model:
            ambiguous = None
            preview = process(shadow=True)
            self.assertEqual(preview.get("proposed_bind"), 50, preview)
            model.assert_called_once()
            first = json.loads(model.call_args.args[0][1]["content"])
            self.assertEqual({g["label"] for g in first["groups"]}, set(words))
            self.assertEqual(first["catalog"], "skill")
            self.occurrence(record, words[0])
            model.reset_mock()

            ambiguous = words[17]
            outcome = process()
            self.assertEqual(outcome.get("mapped"), 50, outcome)
            self.assertEqual(process()["selected"], 0)
            self.assertEqual(
                [c.kwargs["operation"] for c in model.call_args_list],
                ["judge", "verify"],
            )
            check = json.loads(model.call_args.args[0][1]["content"])
            self.assertEqual([g["label"] for g in check["groups"]], [ambiguous])
            self.assertEqual(
                self.occurrence(record, ambiguous, "mapped")["reference"],
                codes[ambiguous],
            )
        with self.engine.connect() as c:
            skills = resume_skill.c
            actual = c.execute(
                select(skills.skill_name, skills.concept_code).where(
                    skills.resume_id == int(record["id"]),
                    skills.is_deleted == 0,
                )
            ).all()
        self.assertEqual(dict(actual), codes)

    def test_v3_reopens_only_retired_guard_results_and_binds_once(self):
        from app.services.knowledge.operations import review

        uid = uuid4().hex
        exam = "全国大学英语四级考试(CET4)"
        rank = "会计初级职称"
        unrelated = "其他合成岗位"
        reasons = {
            exam: "实体或发证机构尚未唯一确定",
            rank: "实体或发证机构尚未唯一确定",
            unrelated: "需补充职责对象",
        }
        receipt = self.upload_profile(
            "repair-" + uid,
            {
                "basic": {"name": "合成审核候选人" + uid},
                "intents": [{"expectedTitle": name} for name in (unrelated,)],
                "certificates": [{"certificateName": name} for name in (exam, rank)],
            },
        )
        (record,) = self.parse([receipt["resumeId"]])
        o = ops_kb_mapping_occurrence.c
        scope = (
            o.subject_id == int(record["id"]),
            o.subject_type == "resume",
            o.is_active.is_(True),
        )
        with self.engine.begin() as c:
            for name, aliases in (
                ("大学英语四级", ["全国大学英语四级考试", "CET4"]),
                ("初级会计师证书", ["初级会计职称"]),
            ):
                c.execute(
                    text(
                        "INSERT INTO kb_certificate (concept_code,certificate_name,certificate_type,issuer_name,aliases)"
                        " VALUES (:code,:name,3,'合成颁发机构',:aliases)"
                    ),
                    {
                        "code": "CE" + uuid4().hex[:10].upper(),
                        "name": name,
                        "aliases": json.dumps(aliases),
                    },
                )
            for name, reason in reasons.items():
                changed = c.execute(
                    ops_kb_mapping_occurrence.update()
                    .where(*scope, o.original == name)
                    .values(
                        status="manual",
                        mapping_method="judge",
                        review_note=reason,
                        suggestion_json={
                            "reviewPolicy": 3,
                            "candidates": [],
                            "action": "check",
                        },
                    )
                )
                self.assertEqual(changed.rowcount, 1, name)

        with patch.object(BailianClient, "chat_json") as model:
            settings = self.model_settings()
            outcome = review(self.engine, settings, terms=list(reasons))
            self.assertEqual(outcome.get("mapped"), 2, outcome)
            model.assert_not_called()
            self.assertEqual(
                review(self.engine, settings, terms=list(reasons))["selected"], 0
            )
        with self.engine.connect() as c:
            results = {
                n: (st, r)
                for n, st, r in c.execute(
                    select(o.original, o.status, o.reference).where(*scope)
                )
            }
            self.assertEqual(results[unrelated], ("manual", None))
            for name, canonical in ((exam, "大学英语四级"), (rank, "初级会计师证书")):
                self.assertEqual(
                    c.scalar(
                        text(
                            "SELECT certificate_name FROM kb_certificate WHERE id=:id"
                        ),
                        {"id": results[name][1]},
                    ),
                    canonical,
                )
        certs = self.detail(record["id"])["profile"]["certificates"]
        self.assertEqual([item["certificateName"] for item in certs], [exam, rank])
        self.assertTrue(all(not item.get("issuerName") for item in certs))

    def test_v3_rechecks_v2_but_preserves_human_decisions_for_the_same_word(self):
        from app.services.knowledge.operations import review

        word = "合成同词复查" + "".join(chr(65 + b % 26) for b in uuid4().bytes[:8])
        records = self.create_resumes(word, count=5)
        machine, historical, bound, ignored, deferred = [
            self.occurrence(record, word) for record in records
        ]
        target, _ = self.seed_skill()
        for action, item, extra in (
            ("bind", bound, {"targetReference": target}),
            ("ignore", ignored, {}),
            ("defer", deferred, {}),
        ):
            self.assertEqual(
                self.decide(self.request(action, item, **extra))["applied"], 1
            )

        o = ops_kb_mapping_occurrence.c
        with self.engine.begin() as c:
            # Two v2 rows, one with a legacy human decision snapshot.
            c.execute(
                ops_kb_mapping_occurrence.update()
                .where(o.id.in_([int(machine["id"]), int(historical["id"])]))
                .values(
                    status="manual",
                    mapping_method="rule",
                    suggestion_json={
                        "reviewPolicy": 2,
                        "candidates": [],
                        "action": "check",
                    },
                )
            )
            c.execute(
                ops_kb_mapping_occurrence.update()
                .where(o.id == int(historical["id"]))
                .values(decision_source="manual")
            )

        def snapshots():
            with self.engine.connect() as c:
                return c.execute(
                    select(ops_kb_mapping_occurrence)
                    .where(
                        o.id.in_(
                            [
                                int(row["id"])
                                for row in (historical, bound, ignored, deferred)
                            ]
                        )
                    )
                    .order_by(o.id)
                ).all()

        before = snapshots()
        self.assertEqual(len(before), 4)
        settings = self.model_settings()

        def process():
            return review(self.engine, settings, catalog="skill", terms=[word])

        def unresolved(messages, **_):
            (group,) = json.loads(messages[1]["content"])["groups"]
            return json.dumps(
                {
                    "decisions": [
                        {
                            "group": group["group"],
                            "action": "UNCERTAIN",
                            "need": "SOURCE",
                            "reason": "缺少适用对象",
                        }
                    ]
                }
            ), "stop"

        with patch.object(BailianClient, "chat_json", side_effect=unresolved) as model:
            outcome = process()
            self.assertEqual((outcome["selected_manual"], outcome["manual"]), (1, 1))
            self.assertEqual(process()["selected"], 0)
            model.assert_called_once()
        with self.engine.connect() as c:
            saved = c.scalar(
                select(o.suggestion_json).where(o.id == int(machine["id"]))
            )
        self.assertEqual(saved["reviewPolicy"], 3)
        self.assertEqual(snapshots(), before)
        self.assertEqual(self.active_skill(records[2]["id"]).concept_code, target)

    def test_v3_rechecks_human_decisions_made_during_inference_before_writing(self):
        from app.services.knowledge import operations

        word = "审核时人工暂缓" + "".join(chr(65 + b % 26) for b in uuid4().bytes[:8])
        automatic, edited = self.create_resumes(word, count=2)
        code, _ = self.seed_skill()
        o = ops_kb_mapping_occurrence.c
        with self.engine.begin() as c:
            c.execute(
                text("UPDATE kb_skill SET concept_name=:word WHERE concept_code=:code"),
                {"word": word, "code": code},
            )
            c.execute(
                ops_kb_mapping_occurrence.update()
                .where(
                    o.subject_type == "resume",
                    o.original == word,
                    o.is_active.is_(True),
                )
                .values(
                    status="manual",
                    mapping_method="judge",
                    suggestion_json={
                        "reviewPolicy": 2,
                        "candidates": [],
                        "action": "check",
                    },
                )
            )
        request = self.request("defer", self.occurrence(edited, word, "manual"))
        apply = operations.apply

        def defer_before_write(*args, **kwargs):
            self.assertEqual(self.decide(request)["applied"], 1)
            return apply(*args, **kwargs)

        def process():
            return operations.review(
                self.engine, self.model_settings(), catalog="skill", terms=[word]
            )

        with patch.object(operations, "apply", side_effect=defer_before_write):
            self.assertEqual(process()["stale"], 1)
        self.occurrence(automatic, word, "manual")
        deferred = self.occurrence(edited, word, "deferred")
        self.assertEqual(process()["mapped"], 1)
        self.assertEqual(self.occurrence(automatic, word, "mapped")["reference"], code)
        self.assertEqual(self.occurrence(edited, word, "deferred"), deferred)
        self.assertIsNone(self.active_skill(edited["id"]).concept_code)
        self.assertEqual(process()["selected"], 0)

    def test_recheck_old_abstentions_uses_only_the_same_episode_and_runs_once(self):
        from app.services.knowledge.operations import review

        spelling = "前台" + "".join(chr(65 + b % 26) for b in uuid4().bytes[:6])
        key = uuid4().hex
        receipt = self.upload_profile(
            f"knowledge-senses-{key}",
            {
                "basic": {"name": "合成候选人" + key},
                "work": [
                    {
                        "positionTitle": spelling,
                        "companyName": f"私有单位{i}",
                        "workContent": duty,
                    }
                    for i, duty in enumerate(
                        (
                            "办理宾客入住和退房。内部资料不可外传",
                            "负责访客登记及总机转接",
                            "未负责酒店入住，其他未披露",
                        )
                    )
                ],
            },
        )
        (record,) = self.parse([receipt["resumeId"]])
        codes = {
            name: "ZW" + uuid4().hex[:10].upper() for name in ("酒店前台", "行政前台")
        }
        with self.engine.begin() as c:
            for name, code in codes.items():
                c.execute(
                    text(
                        "INSERT INTO kb_position (concept_code,concept_name,aliases,industry_json) "
                        "VALUES (:code,:name,JSON_ARRAY(:alias),JSON_ARRAY())"
                    ),
                    {"code": code, "name": name, "alias": spelling},
                )
            old = c.execute(
                text(
                    "UPDATE ops_kb_mapping_occurrence SET status='manual', mapping_method='judge', "
                    "review_note='旧判断', suggestion_json=JSON_OBJECT('candidates',JSON_ARRAY()) "
                    "WHERE subject_type='resume' AND subject_id=:id AND original=:name AND is_active"
                ),
                {"id": record["id"], "name": spelling},
            )
            self.assertEqual(old.rowcount, 3)

        def page(status):
            return self.envelope(
                self.client.get(
                    "/v1/knowledge/operations/sources",
                    params={
                        "catalog": "position",
                        "subjectId": record["id"],
                        "subjectType": "resume",
                        "status": status,
                        "q": spelling,
                    },
                )
            )["list"]

        def counts():
            data = self.envelope(self.client.get("/v1/knowledge/operations/overview"))
            return next(
                x["sourceCounts"]
                for x in data["catalogs"]
                if x["catalog"] == "position"
            )

        self.assertEqual(len(page("manual")), 3)
        before = counts()
        settings = self.model_settings()

        def simulate(messages, **_):
            groups = json.loads(messages[1]["content"])["groups"]
            decisions = []
            for group in groups:
                signals = group["signals"]
                label = (
                    "酒店前台"
                    if "入住" in signals
                    else "行政前台"
                    if "总机" in signals
                    else None
                )
                ref = next(
                    (o["ref"] for o in group["options"] if o["label"] == label), None
                )
                decisions.append(
                    {
                        "group": group["group"],
                        "action": "BIND" if ref else "UNCERTAIN",
                        "target": ref,
                        "reason": "职责限定接待场所"
                        if ref
                        else "缺少区分酒店与行政的职责",
                    }
                )
            return json.dumps({"decisions": decisions}), "stop"

        with patch.object(BailianClient, "chat_json", side_effect=simulate) as model:

            def process(**kwargs):
                return review(
                    self.engine,
                    settings,
                    catalog="position",
                    terms=[spelling],
                    **kwargs,
                )

            self.assertEqual(process(shadow=True)["proposed_bind"], 2)
            self.assertEqual(len(page("manual")), 3)
            outcome = process()
            self.assertEqual(
                (outcome["selected_manual"], outcome["mapped"], outcome["manual"]),
                (1, 2, 1),
            )
            self.assertEqual(process()["selected"], 0)
            self.assertEqual(
                [c.kwargs["operation"] for c in model.call_args_list],
                ["judge", "verify", "judge", "verify"],
            )
            for value in (key, "私有单位", "内部资料", *codes.values()):
                self.assertNotIn(value, repr(model.call_args_list))
        mapped = page("mapped")
        self.assertEqual({r["reference"] for r in mapped}, set(codes.values()))
        self.assertTrue(
            all(r["method"] == "judge" and r["autoRevision"] for r in mapped)
        )
        (manual,) = page("manual")
        self.assertNotIn("reviewPolicy", manual["suggestion"])
        with self.engine.connect() as c:
            o = ops_kb_mapping_occurrence.c
            saved = c.scalar(
                select(o.suggestion_json).where(
                    o.subject_id == int(record["id"]),
                    o.subject_type == "resume",
                    o.original == spelling,
                    o.is_active.is_(True),
                    o.status == "manual",
                )
            )
        self.assertEqual(saved["reviewPolicy"], 4)
        self.assertEqual(manual["reason"], "缺少区分酒店与行政的职责")
        after = counts()
        self.assertEqual(
            (after["mapped"] - before["mapped"], after["manual"] - before["manual"]),
            (2, -2),
        )
        work = self.detail(record["id"])["profile"]["work"]
        self.assertEqual([r["positionTitle"] for r in work], [spelling] * 3)
        self.assertEqual(
            [r.get("positionConceptCode") for r in work], [*codes.values(), None]
        )

    def test_results_are_aggregates_without_personal_evidence(self):
        base = "/v1/knowledge/operations"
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
        receipt = self.upload_profile(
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
        remaining = self.page(
            "occurrences", catalog="region", resumeId=draft["id"], status="manual"
        )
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
        later_receipt = self.upload_profile(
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
            source = self.upload_profile(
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
                    self.client.get(f"/v1/talent-portraits/{resume['talentId']}")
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
        self.assertTrue(selected["confirmed"])
        self.assertIsNone(self.skill_reference(first))

        result = self.decide(self.request("bind", selected, targetReference=code))
        self.assertEqual(
            (result["applied"], result["resumeCount"], result["reference"]),
            (1, 1, code),
            result["conflicts"],
        )
        self.assertEqual(result["conflicts"], [])
        patched = self.detail(first["id"])
        self.assertEqual(patched["status"], ResumeStatus.PARSED)
        self.assertIsNotNone(patched["confirmedAt"])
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
        source_url = f"/v1/parsing/records/resume/{draft['id']}/attempts/{selected['parseTaskId']}/source"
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

        occurrences = ops_kb_mapping_occurrence.c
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
                "/v1/knowledge/operations/sources",
                params={
                    "catalog": "skill",
                    "subjectType": "resume",
                    "subjectId": resume_id,
                },
            )
        )["list"]

    def test_judge_queue_filters_actual_method_and_groups_repeated_terms(self):
        overview = "/v1/knowledge/operations/overview"
        before = self.envelope(self.client.get(overview))
        code, _ = self.seed_skill()
        original = "模型队列合成词 " + uuid4().hex
        records = self.create_resumes(original, count=4)
        rows = [self.occurrence(record, original) for record in records]
        o = ops_kb_mapping_occurrence
        with self.engine.begin() as connection:
            connection.execute(
                text(
                    "UPDATE kb_skill SET aliases = JSON_ARRAY('合成别名') WHERE concept_code = :code"
                ),
                {"code": code},
            )
            for row, method in zip(rows[:3], ["judge", "judge", "rule"], strict=True):
                connection.execute(
                    o.update()
                    .where(o.c.id == int(row["id"]))
                    .values(
                        status="mapped",
                        mapping_method=method,
                        reference=code,
                        auto_revision=9,
                    )
                )
            sync_operations(connection, ids=[int(row["id"]) for row in rows])
        base = "/v1/knowledge/operations/sources"
        params = {"termSummary": True, "catalog": "skill", "q": original}
        result = self.envelope(
            self.client.get(
                base, params={**params, "status": "mapped", "method": "judge"}
            )
        )
        self.assertEqual(result["total"], 1)
        (item,) = result["list"]
        self.assertEqual(
            (item["count"], item["method"], item["reference"]), (2, "judge", code)
        )
        self.assertEqual(item["aliases"], ["合成别名"])
        self.assertEqual(item["sourceCounts"], {"resume": 2})
        direct = self.envelope(
            self.client.get(
                base, params={**params, "status": "mapped", "method": "direct"}
            )
        )
        self.assertEqual(direct["total"], 1)
        self.assertEqual(
            (direct["list"][0]["count"], direct["list"][0]["method"]), (1, "rule")
        )
        pending = self.envelope(
            self.client.get(base, params={**params, "status": "pending"})
        )
        self.assertEqual(pending["total"], 1)
        self.assertEqual(pending["list"][0]["count"], 1)
        self.assertEqual(pending["list"][0]["sourceCounts"], {"resume": 1})
        self.assertEqual(pending["list"][0]["aliases"], [])
        after = self.envelope(self.client.get(overview))
        self.assertEqual(
            after["status"]["mapped"]["automatic"]
            - before["status"].get("mapped", {}).get("automatic", 0),
            3,
        )
        self.assertEqual(
            after["judgeMappedOccurrences"] - before["judgeMappedOccurrences"], 2
        )
        self.assertEqual(
            after["directMappedOccurrences"] - before["directMappedOccurrences"], 1
        )

    def test_term_detail_does_not_load_history_until_requested(self):
        base = "/v1/knowledge/management"
        result = self.envelope(
            self.client.post(
                base + "/directory",
                json={
                    "requestKey": str(uuid4()),
                    "catalog": "skill",
                    "term": {
                        "label": "合成日志词 " + uuid4().hex,
                        "qualifier": "SKILL",
                    },
                    "reason": "回归验证独立操作记录",
                },
            )
        )
        params = {"catalog": "skill", "reference": result["reference"]}
        detail = self.envelope(self.client.get(base + "/entry", params=params))
        self.assertNotIn("history", detail)
        history = self.envelope(self.client.get(base + "/entry/history", params=params))
        self.assertEqual(history[0]["action"], "create")
        self.assertEqual(history[0]["reason"], "回归验证独立操作记录")
        self.assertEqual(
            self.client.get(
                base + "/entry/history", params={**params, "reference": "不存在"}
            ).status_code,
            404,
        )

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
                "/v1/knowledge/management/entry",
                params={"catalog": "skill", "reference": code},
            )
        )
        self.assertEqual(detail["counts"]["resume"], 1)

    def test_bulk_decision_is_scoped_to_visible_sense_and_explicit_sources(self):
        code, _ = self.seed_skill()
        original = "分组核对 " + uuid4().hex
        records = self.create_resumes(original, count=3)
        rows = [self.occurrence(record, original) for record in records]
        o = ops_kb_mapping_occurrence
        with self.engine.begin() as c:
            c.execute(
                o.update()
                .where(o.c.id.in_([int(row["id"]) for row in rows]))
                .values(status="manual", issue_type="synonym", sense_key="a" * 64)
            )
            sync_operations(c, ids=[int(row["id"]) for row in rows])
        page = self.envelope(
            self.client.get(
                "/v1/knowledge/operations/sources",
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

    def test_whole_group_resolves_all_pages_except_exclusions_with_stale_guard(self):
        original = "整组审核合成词 " + uuid4().hex
        records = self.create_resumes(original, count=4)
        rows = [self.occurrence(record, original) for record in records]
        sense, unrelated = uuid4().hex * 2, uuid4().hex * 2
        o = ops_kb_mapping_occurrence
        with self.engine.begin() as c:
            c.execute(
                o.update()
                .where(o.c.id.in_([int(row["id"]) for row in rows[:3]]))
                .values(status="manual", issue_type="synonym", sense_key=sense)
            )
            c.execute(
                o.update()
                .where(o.c.id == int(rows[3]["id"]))
                .values(status="manual", issue_type="synonym", sense_key=unrelated)
            )
            sync_operations(c, ids=[int(row["id"]) for row in rows])
        path = "/v1/knowledge/operations/sources"
        params = {"catalog": "skill", "sense": sense, "status": "manual", "pageSize": 1}
        page = self.envelope(
            self.client.get(path, params={**params, "groupMembers": True})
        )
        self.assertEqual((page["total"], len(page["list"])), (3, 1))

        def summary():
            page = self.envelope(
                self.client.get(
                    path,
                    params={
                        **params,
                        "grouped": True,
                        "subjectId": records[0]["id"],
                    },
                )
            )
            self.assertEqual(len(page["list"]), 1)
            return page["list"][0]

        first = summary()
        self.assertEqual((first["count"], first["groupCount"]), (1, 3))
        body = self.request(
            "ignore",
            group={
                "sense": sense,
                "token": first["groupToken"],
                "excludeIds": [rows[1]["id"]],
            },
        )
        with self.engine.begin() as c:
            c.execute(
                o.update()
                .where(o.c.id == int(rows[2]["id"]))
                .values(context="已变更的合成上下文")
            )
        self.assertEqual(
            self.client.post(f"{MAPPINGS}/decisions", json=body).status_code, 409
        )
        token = summary()["groupToken"]
        self.assertNotEqual(token, first["groupToken"])
        invalid = self.request(
            "ignore",
            group={
                "sense": sense,
                "token": token,
                "excludeIds": [rows[3]["id"]],
            },
        )
        self.assertEqual(
            self.client.post(f"{MAPPINGS}/decisions", json=invalid).status_code, 409
        )

        body["group"]["token"] = token
        done = self.decide(body)
        self.assertEqual(done["applied"], 2)
        self.assertEqual(self.decide(body), done)
        self.assertEqual(
            [self.sources(record["id"])[0]["status"] for record in records],
            ["ignored", "manual", "ignored", "manual"],
        )

    def test_same_spelling_in_two_catalogs_is_reviewed_independently(self):
        original = "同名导购 " + uuid4().hex
        records = self.create_resumes(original, count=2)
        rows = [self.occurrence(record, original) for record in records]
        sense = uuid4().hex * 2
        o = ops_kb_mapping_occurrence
        with self.engine.begin() as c:
            for row, catalog in zip(rows, ("skill", "position"), strict=True):
                c.execute(
                    o.update()
                    .where(o.c.id == int(row["id"]))
                    .values(
                        catalog=catalog,
                        status="manual",
                        issue_type="synonym",
                        sense_key=sense,
                    )
                )
            sync_operations(c, ids=[int(row["id"]) for row in rows])
        path = "/v1/knowledge/operations/sources"

        def groups():
            page = self.envelope(
                self.client.get(
                    path, params={"q": original, "grouped": 1, "status": "manual"}
                )
            )
            return {row["catalog"]: row for row in page["list"]}

        both = groups()
        self.assertEqual(set(both), {"skill", "position"})
        self.assertNotEqual(both["skill"]["groupToken"], both["position"]["groupToken"])
        for catalog in ("skill", "position"):
            self.assertEqual(
                self.decide(
                    self.request(
                        "ignore",
                        catalog=catalog,
                        group={"sense": sense, "token": both[catalog]["groupToken"]},
                    )
                )["applied"],
                1,
            )
            self.assertNotIn(catalog, groups())
        self.assertEqual(groups(), {})

    def test_stale_revision_isolated_from_reopened_ignored_and_deferred_occurrences(
        self,
    ):
        # A numeric run in a random hex UUID can be mistaken for a phone number.
        letters = uuid4().hex.translate(str.maketrans("0123456789", "ghijklmnop"))
        original = f"合成可重新处理词 {letters}"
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
            self.assertEqual(after["status"], ResumeStatus.PARSED)
            self.assertIsNotNone(after["confirmedAt"])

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
            self.assertEqual(latest["status"], ResumeStatus.PARSED)
            self.assertEqual(self.skill_reference(latest), code)
        untouched = self.detail(third["id"])
        self.assertEqual(untouched["revision"], new_third["revision"])
        self.assertIsNone(self.skill_reference(untouched))
        self.occurrence(untouched, original, "manual")
        with self.engine.connect() as connection:
            for request, receipt in previous_decisions:
                audit = connection.scalar(
                    select(ops_kb_mapping_review_event.c.result).where(
                        ops_kb_mapping_review_event.c.request_key
                        == request["requestKey"]
                    )
                )
                self.assertEqual(audit["selection"], request["items"])
                self.assertEqual(audit["receipt"], receipt)

    def test_creating_term_and_attaching_source_publishes_once(self):
        original = f"合成新词 {uuid4().hex}"
        (draft,) = self.create_resumes(original)
        selected = self.occurrence(draft, original)
        parent, _ = self.seed_skill()
        related, _ = self.seed_skill()
        request = self.request(
            "create",
            selected,
            newTerm={"label": original, "qualifier": "SKILL"},
            attributes={"level_no": 2, "description": "测试技能释义"},
            relations={"parent_code": [parent], "related_json": [related]},
        )
        invalid = {
            **request,
            "requestKey": str(uuid4()),
            "relations": {"parent_code": ["SKMISSING000"]},
        }
        response = self.client.post(f"{MAPPINGS}/decisions", json=invalid)
        self.assertGreaterEqual(response.status_code, 400)
        self.assertLess(response.status_code, 500)
        self.assertEqual(self.page("terms", catalog="skill", q=original)["total"], 0)
        initial = self.decide(request)
        self.assertEqual((initial["applied"], initial["resumeCount"]), (1, 1))
        self.assertEqual(initial["conflicts"], [])
        code = initial["reference"]
        self.assertTrue(code)
        self.assertEqual(self.decide(request), initial)
        entry = self.envelope(
            self.client.get(
                "/v1/knowledge/management/entry",
                params={"catalog": "skill", "reference": code},
            )
        )
        self.assertEqual(entry["fields"]["description"], "测试技能释义")
        self.assertEqual(entry["fields"]["level_no"], 2)
        self.assertEqual(entry["relations"]["parent_code"]["refs"], [parent])
        self.assertEqual(entry["relations"]["related_json"]["refs"], [related])
        changed = {**request, "attributes": {"level_no": 1}}
        response = self.client.post(f"{MAPPINGS}/decisions", json=changed)
        self.assertEqual(response.status_code, 409)
        result = self.page("terms", catalog="skill", q=original)
        self.assertEqual(result["total"], 1)
        self.assertEqual(result["list"][0]["reference"], code)
        latest = self.detail(draft["id"])
        self.assertEqual(latest["status"], ResumeStatus.PARSED)
        self.assertIsNotNone(latest["confirmedAt"])
        self.assertEqual(self.skill_reference(latest), code)

    def test_operational_row_keeps_alias_choice_and_target_name_snapshot(self):
        original = f"运营原词 {uuid4().hex}"
        (draft,) = self.create_resumes(original)
        selected = self.occurrence(draft, original)
        target, saved_label = self.seed_skill()
        initial = self.request(
            "bind",
            selected,
            targetReference=target,
            selectedOnly=True,
            publishAlias=True,
        )
        self.assertEqual(self.decide(initial)["applied"], 1)
        self.assertEqual(self.aliases(target), [original])
        with self.engine.begin() as c:
            row = (
                c.execute(
                    select(ops_kb_mapping_occurrence).where(
                        ops_kb_mapping_occurrence.c.id == int(selected["id"])
                    )
                )
                .mappings()
                .one()
            )
            self.assertEqual(
                (row["status"], row["decision_action"], row["decision_source"]),
                ("mapped", "bind", "manual"),
            )
            self.assertEqual(
                (
                    row["reference"],
                    row["target_name_snapshot"],
                    row["publish_alias"],
                ),
                (target, saved_label, 1),
            )
            self.assertIsNotNone(row["effective_review_id"])
            self.assertEqual(row["effective_review_id"], row["review_id"])
            c.execute(
                text("UPDATE kb_skill SET concept_name=:new WHERE concept_code=:ref"),
                {"new": f"已改名 {uuid4().hex}", "ref": target},
            )
            sync_operations(c, ids=[int(selected["id"])])
        result = self.envelope(
            self.client.get(
                "/v1/knowledge/operations/sources",
                params={"q": original, "status": "mapped"},
            )
        )
        self.assertEqual(
            [(item["targetName"], item["publishedAlias"]) for item in result["list"]],
            [(saved_label, True)],
        )
        self.assertEqual(self.decide(initial)["applied"], 1)
        self.assertEqual(self.aliases(target), [original])

    def test_alias_conflict_rolls_back_the_binding_and_receipt(self):
        original = f"合成冲突别名 {uuid4().hex}"
        (draft,) = self.create_resumes(original)
        selected = self.occurrence(draft, original)
        existing, _ = self.seed_skill()
        target, _ = self.seed_skill()
        with self.engine.begin() as c:
            c.execute(
                text(
                    "UPDATE kb_skill SET aliases=JSON_ARRAY(:alias) WHERE concept_code=:code"
                ),
                {"alias": original, "code": existing},
            )
        request = self.request(
            "bind",
            selected,
            targetReference=target,
            selectedOnly=True,
            publishAlias=True,
        )
        reply = self.client.post(f"{MAPPINGS}/decisions", json=request)
        self.assertEqual(reply.status_code, 409, reply.json())
        with self.engine.connect() as c:
            tracked = (
                c.execute(
                    select(ops_kb_mapping_occurrence).where(
                        ops_kb_mapping_occurrence.c.id == int(selected["id"])
                    )
                )
                .mappings()
                .one()
            )
            self.assertEqual(
                (tracked["status"], tracked["reference"], tracked["publish_alias"]),
                ("pending", None, 0),
            )
            self.assertIsNone(
                c.scalar(
                    select(ops_kb_mapping_review_event.c.id).where(
                        ops_kb_mapping_review_event.c.request_key
                        == request["requestKey"]
                    )
                )
            )
        self.assertEqual(self.aliases(target), [])

    def test_ignored_summary_has_no_target(self):
        original = f"运营可忽略词 {uuid4().hex}"
        (draft,) = self.create_resumes(original)
        selected = self.occurrence(draft, original)
        self.assertEqual(self.decide(self.request("ignore", selected))["applied"], 1)
        page = self.envelope(
            self.client.get(
                "/v1/knowledge/operations/sources",
                params={"q": original, "status": "ignored", "termSummary": True},
            )
        )
        (row,) = page["list"]
        self.assertEqual(
            (
                row["decisionAction"],
                row["targetTable"],
                row["reference"],
                row["publishedAlias"],
            ),
            ("ignore", None, None, False),
        )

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
        revised = self.occurrence(updated, replacement, "manual")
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
                    select(ops_kb_mapping_occurrence).where(
                        ops_kb_mapping_occurrence.c.id == int(previous["id"])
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

    def test_draft_retirement_respects_human_edits_and_reopens_for_new_evidence(self):
        from app.common.util.knowledge_code import concept_code
        from app.common.util.resume_text_util import resume_lookup_key
        from app.services.knowledge.skill_candidates import (
            CLOSED_DRAFT,
            Observation,
            publish_skill_candidates,
        )
        from app.services.knowledge.skill_cleanup import _candidates

        names = [
            "合成工具"
            + uuid4().hex.translate(str.maketrans("0123456789", "ghijklmnop"))[:12]
            for _ in range(3)
        ]
        codes = tuple(concept_code("skill", resume_lookup_key(name)) for name in names)
        with self.engine.connect() as conn:
            # Exercise real metadata locks but roll the fixture back on exit.
            conn.execute(
                text("""
                INSERT INTO kb_skill (concept_code,concept_name,skill_kind,state,origin,created_by,updated_by)
                VALUES (:code,:word,'TOOL',3,3,'extract',:actor)
            """),
                [
                    {"code": code, "word": word, "actor": actor}
                    for code, word, actor in zip(
                        codes, names, ["extract", "curator", "extract"], strict=True
                    )
                ],
            )
            self.assertEqual(_candidates(conn, codes), {})
            self.assertEqual(
                _candidates(conn, codes, include_unlinked=True),
                {codes[0]: "unlinked", codes[2]: "unlinked"},
            )
            conn.execute(
                text(
                    "UPDATE kb_skill SET state=2,updated_by=:actor WHERE concept_code=:code"
                ),
                [
                    {"code": codes[0], "actor": CLOSED_DRAFT},
                    {"code": codes[1], "actor": "curator"},
                ],
            )
            publish_skill_candidates(
                conn,
                "talent",
                int(uuid4().hex[:12], 16),
                [Observation(word, "TOOL", "work", word) for word in names],
                "extract",
            )
            states = dict(
                conn.execute(
                    text(
                        "SELECT concept_code,state FROM kb_skill WHERE concept_code IN :codes"
                    ),
                    {"codes": codes},
                ).all()
            )
            self.assertEqual(states, {codes[0]: 3, codes[1]: 2, codes[2]: 3})
            self.assertFalse(_candidates(conn, codes, include_unlinked=True))

    def test_portrait_extracted_tool_enters_review_and_published_alias_is_reused(self):
        from app.models.talent import talent_portrait, talent_portrait_signal
        from app.services.talent.profile.worker import ProfileWorker
        from tests.test_profile_worker_workflow import ProfileLifecycleTests

        # Random decimal runs can look like a real phone number and trigger
        # the résumé redactor. Use unique, purely alphabetic fixture labels.
        letters = str.maketrans("0123456789", "ghijklmnop")
        token = "TestSuite" + uuid4().hex[:12].translate(letters)
        standard = "合成软件 " + uuid4().hex.translate(letters)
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
        code = f"SK{uuid4().hex[:10].upper()}"
        with self.engine.begin() as connection:
            connection.execute(
                text(
                    "INSERT INTO kb_skill (concept_code, concept_name, skill_kind, aliases) "
                    "VALUES (:code, :name, 'TOOL', JSON_ARRAY())"
                ),
                {"code": code, "name": standard},
            )
        decision = self.request("bind", item, publishAlias=True, targetReference=code)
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
                self.client.get(f"/v1/talent-portraits/{doc['talentId']}")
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
                f"/v1/talent-portraits/{first['talentId']}/rebuild",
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
        replacement = self.occurrence(first, raw, "manual")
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
