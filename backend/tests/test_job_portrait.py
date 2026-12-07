import json
import os
import unittest
from datetime import timedelta
from decimal import Decimal
from hashlib import sha256
from time import monotonic
from uuid import uuid4

from app.common.enums.job_enums import JobQualityStatus, JobStatus
from app.common.util.database_util import database_now
from app.core.config import Settings
from app.core.database.engine import database_engine
from app.dao.job import JobDAO
from app.dao.job_portrait import JobPortraitDAO
from app.exception.errors import BusinessError
from app.models.job import (
    JOB_ARCHIVE_FIELD_TABLES,
    job,
    job_duty,
    job_parse_snapshot,
    job_parse_task,
    job_qualification,
    job_recruiting,
    job_requirement,
)
from app.models.job_portrait import (
    job_portrait_build,
    job_portrait_condition,
    job_profile,
)
from app.schemas.job_portrait import JobPortraitState, JobPortraitView
from app.services.job.portrait import JobPortraitWorker
from app.services.job.portrait_facts import (
    InvalidPortraitOutput,
    PortraitOriginal,
    prepare_portrait_inputs,
    validated_conditions,
)
from sqlalchemy import delete, select, update

_FIELD_SOURCE_IDS = {"job_duty": 19, "job_qualification": 21}


def _response(payload, *, phrase="SQL", tier="required", group="facts", kind="tool"):
    segment = next(row for row in json.loads(payload)[group] if phrase in row["text"])
    return json.dumps(
        {
            "conditions": [
                {
                    "tier": tier,
                    "kind": kind,
                    "label": phrase,
                    "evidence": [{"ref": segment["ref"], "quote": segment["text"]}],
                }
            ]
        },
        ensure_ascii=False,
    )


class JobPortraitEvidenceTests(unittest.TestCase):
    def test_grounded_alternative_replaces_the_quoted_sentence_with_one_rule(self):
        original = PortraitOriginal(
            9, "input_text", "任职要求\n必须持有叉车证或焊工证\n"
        )
        prepared = prepare_portrait_inputs(
            {}, {}, field_source_ids={}, original=original
        )
        segment = json.loads(prepared.model_text())["original"][0]
        candidate = {
            "kind": "certificate",
            "tier": "required",
            "label": "持有叉车证或焊工证",
            "evidence": [{"ref": segment["ref"], "quote": segment["text"]}],
            "rule": {
                "operator": "any",
                "terms": [
                    {"kind": "certificate", "label": "叉车证"},
                    {"kind": "certificate", "label": "焊工证"},
                ],
            },
        }
        conditions = validated_conditions(
            prepared, json.dumps({"conditions": [candidate]})
        )
        self.assertEqual(len(conditions), 1)
        self.assertEqual(conditions[0]["tier"], "required")
        self.assertEqual(conditions[0]["rule"]["operator"], "any")
        self.assertEqual(conditions[0]["evidence"][0]["line_no"], 2)
        candidate["rule"]["operator"] = "all"
        with self.assertRaises(InvalidPortraitOutput):
            validated_conditions(prepared, json.dumps({"conditions": [candidate]}))

    def test_high_school_bucket_generates_a_high_school_minimum(self):
        source = prepare_portrait_inputs(
            {"education_level_min": 1}, {}, field_source_ids=_FIELD_SOURCE_IDS
        )
        conditions = validated_conditions(source, '{"conditions": []}')
        self.assertEqual(
            [(row["tier"], row["label"], row["min_value"]) for row in conditions],
            [("hard", "高中及以上", 1)],
        )

    def test_roles_have_typed_anchors_and_grounded_priority(self):
        source = prepare_portrait_inputs(
            {
                "id": 12,
                "title": "仓储专员",
                "education_level_min": 3,
                "work_years_min": 2,
                "responsibilities": "日常独立编写 SQL 查询。能独立完成仓储调度。",
            },
            {
                "job_qualification": [
                    {"id": 21, "other_requirements": "必须熟练使用 Excel。"}
                ],
            },
            field_source_ids=_FIELD_SOURCE_IDS,
        )
        sql = json.loads(_response(source.model_text(), tier="hard"))["conditions"][0]
        excel = json.loads(_response(source.model_text(), phrase="Excel"))[
            "conditions"
        ][0]
        result = [
            row
            for row in validated_conditions(
                source, json.dumps({"conditions": [sql, excel]})
            )
            if row["kind"] != "function"
        ]
        self.assertEqual(
            [(row["tier"], row["kind"], row["basis"]) for row in result],
            [
                ("hard", "education", "explicit"),
                ("hard", "work_years", "explicit"),
                ("required", "tool", "explicit"),
                ("requirement", "tool", "inferred"),
            ],
        )
        self.assertEqual(result[0]["min_value"], 3)
        self.assertEqual(result[0]["evidence"][0]["source_table"], "job_qualification")
        self.assertEqual(result[0]["evidence"][0]["source_id"], "21")
        self.assertEqual(result[1]["unit"], "year")
        self.assertEqual(result[2]["evidence"][0]["source_id"], "21")
        self.assertEqual(result[3]["evidence"][0]["quote"], "日常独立编写 SQL 查询")
        self.assertEqual(result[3]["evidence"][0]["source_table"], "job_duty")
        self.assertEqual(result[3]["evidence"][0]["source_id"], "19")

    def test_protected_material_is_shielded_and_an_or_clause_never_becomes_mandatory(
        self,
    ):
        source = prepare_portrait_inputs(
            {
                "id": 12,
                "responsibilities": "必须掌握 SQL，或者拥有 Excel 证书。"
                "联系微信号 hr2026。年龄不超过35岁。编号 110101199001011234。",
            },
            {},
            field_source_ids=_FIELD_SOURCE_IDS,
        )
        payload = source.model_text()
        self.assertNotIn("hr2026", payload)
        self.assertNotIn("35岁", payload)
        self.assertNotIn("110101199001011234", payload)
        narrow = _response(payload).replace("，或者拥有 Excel 证书", "")
        self.assertEqual(validated_conditions(source, narrow)[0]["tier"], "requirement")
        invented = narrow.replace("掌握 SQL", "掌握 XYZ")
        with self.assertRaises(InvalidPortraitOutput):
            validated_conditions(source, invented)

    def test_preference_requires_a_qualified_source_and_explicit_bonus_is_preserved(
        self,
    ):
        source = prepare_portrait_inputs(
            {
                "id": 12,
                "responsibilities": "熟悉 SQL 的分析任务。Excel 认证是加分项。",
            },
            {},
            field_source_ids=_FIELD_SOURCE_IDS,
        )
        payload = source.model_text()
        rows = [
            *json.loads(_response(payload, tier="preferred"))["conditions"],
            *json.loads(_response(payload, phrase="Excel", tier="bonus"))["conditions"],
        ]
        result = validated_conditions(source, json.dumps({"conditions": rows}))
        self.assertEqual(
            [(row["tier"], row["basis"]) for row in result],
            [("requirement", "inferred"), ("bonus", "explicit")],
        )

    def test_model_alias_cannot_repeat_or_override_a_typed_condition(self):
        source = prepare_portrait_inputs(
            {"id": 12, "responsibilities": "SQL 日常用于数据清洗。"},
            {
                "job_requirement": [
                    {
                        "id": 25,
                        "requirement_name": "SQL",
                        "requirement_type": 2,
                        "evidence_origin": 1,
                        "evidence_text": "SQL 优先",
                        "min_years": 2,
                        "experience_group": "data",
                    }
                ]
            },
            field_source_ids=_FIELD_SOURCE_IDS,
        )
        proposed = _response(source.model_text(), tier="bonus").replace(
            '"kind": "tool"', '"kind": "skill"'
        )
        result = validated_conditions(source, proposed)
        self.assertEqual(len(result), 1)
        self.assertEqual(
            (result[0]["kind"], result[0]["tier"], result[0]["min_value"]),
            ("tool", "preferred", 2),
        )

    def test_original_is_scoped_and_cannot_promote_a_standalone_gate(self):
        raw = (
            "岗位职责\r\n负责维护 DuckDB 数据查询流程。\r\n熟悉 Grafana 优先。\r\n"
            "联系邮箱 hr@example.test\r\n公开招聘联系方式\r\n张三，渠道 131 2345 6789\r\n"
            "任职要求：必须使用 Polars，或熟悉 Pandas。\r\n年龄 35 岁，硕士及以上。\r\n"
            "Requirements: male candidates only.\r\n学历要求：博士及以上优先。"
        )
        original = PortraitOriginal(35, "input_text", raw)
        fact = {"id": 12, "education_level_min": 3, "title": "仓储专员"}
        source = prepare_portrait_inputs(
            fact, {}, field_source_ids=_FIELD_SOURCE_IDS, original=original
        )
        payload = source.model_text()
        lines = json.loads(payload)["original"]
        self.assertEqual([item["line"] for item in lines], [2, 3, 7, 8, 10])
        self.assertEqual(lines[3]["text"], "硕士及以上")
        self.assertNotIn("hr@example.test", payload)
        self.assertNotIn("131 2345 6789", payload)
        self.assertNotIn("张三", payload)
        self.assertNotIn("35 岁", payload)
        self.assertNotIn("male candidates", payload)

        proposals = []
        for phrase, tier, kind in (
            ("DuckDB", "hard", "tool"),
            ("Grafana", "preferred", "tool"),
            ("Polars", "required", "tool"),
            ("博士", "hard", "education"),
        ):
            proposals += json.loads(
                _response(
                    payload, phrase=phrase, tier=tier, group="original", kind=kind
                )
            )["conditions"]
        result = [
            row
            for row in validated_conditions(
                source, json.dumps({"conditions": proposals})
            )
            if row["kind"] != "function"
        ]
        self.assertEqual(
            [(row["label"], row["tier"], row["basis"]) for row in result],
            [
                ("本科及以上", "hard", "explicit"),
                ("DuckDB", "requirement", "inferred"),
                ("Polars", "requirement", "inferred"),
                ("博士及以上优先", "preferred", "explicit"),
                ("Grafana", "preferred", "explicit"),
            ],
        )
        self.assertEqual(
            result[1]["evidence"][0],
            {
                "source_table": "job_parse_snapshot",
                "source_id": "35",
                "field": "input_text",
                "line_no": 2,
                "quote": "负责维护 DuckDB 数据查询流程。",
            },
        )
        updated = prepare_portrait_inputs(
            fact,
            {},
            field_source_ids=_FIELD_SOURCE_IDS,
            original=PortraitOriginal(35, "input_text", raw.replace("张三", "李四")),
        )
        self.assertEqual(payload, updated.model_text())
        self.assertNotEqual(source.digest("test"), updated.digest("test"))

    def test_confirmed_facts_cover_seven_dimensions_without_invented_constraints(self):
        source = prepare_portrait_inputs(
            {
                "title": "仓储主管",
                "company_name": "远岭物流",
                "industry_concept_code": "HY123456",
                "education_level_min": 3,
                "work_years_min": Decimal("2.0"),
                "work_years_max": Decimal("4.0"),
                "work_city": "苏州市",
                "work_mode": 1,
                "employment_type": 1,
                "salary_min": Decimal("7000.00"),
                "salary_max": Decimal("9000.00"),
                "salary_currency": "CNY",
                "salary_period": 1,
                "responsibilities": "1、带领 8 人仓储团队，优化日清流程。\n2、梳理退货问题，反馈仓库管理。",
            },
            {
                "job_qualification": [
                    {
                        "id": 21,
                        "accepts_self_study": 2,
                        "accepts_interns": None,
                        "related_experience": "有仓储项目实施经验",
                    }
                ],
                "job_work_schedule": [
                    {"id": 22, "schedule_text": "早晚轮班（07:00–15:00，15:00–23:00）"}
                ],
                "job_requirement": [
                    {
                        "id": 25,
                        "requirement_name": "电工证",
                        "requirement_type": 5,
                        "certificate_id": 123,
                        "evidence_origin": 2,
                        "is_must_have": 1,
                    },
                    {
                        "id": 26,
                        "requirement_name": "WMS",
                        "requirement_type": 2,
                        "evidence_origin": 1,
                        "evidence_text": "熟练使用 WMS",
                        "min_proficiency_code": 3,
                    },
                ],
            },
            field_source_ids=_FIELD_SOURCE_IDS
            | {"job_basic": 20, "job_work_address": 23, "job_compensation": 24},
            industry_name="物流与仓储",
        )
        rows = validated_conditions(source, '{"conditions":[]}')
        self.assertEqual(
            {row["dimension"] for row in rows},
            {
                "basic",
                "intent",
                "industry",
                "occupation",
                "experience",
                "credentials",
                "capability",
            },
        )
        self.assertNotIn("education_mode", {row["kind"] for row in rows})
        self.assertNotIn("candidate_stage", {row["kind"] for row in rows})
        by_kind = {row["kind"]: row for row in rows}
        self.assertEqual(by_kind["salary"]["unit"], "CNY/month")
        self.assertEqual(by_kind["salary"]["label"], "7000–9000元/月")
        self.assertEqual(by_kind["work_years"]["max_value"], Decimal("4.0"))
        self.assertEqual(by_kind["certificate"]["certificate_id"], 123)
        self.assertEqual(by_kind["tool"]["min_proficiency_code"], 3)
        self.assertEqual(
            by_kind["responsibility_scope"]["label"], "带领 8 人仓储团队，优化日清流程"
        )
        self.assertEqual(by_kind["function"]["label"], "梳理退货问题，反馈仓库管理")
        self.assertEqual(
            by_kind["work_schedule"]["label"], "早晚轮班（07:00–15:00，15:00–23:00）"
        )

    def test_late_qualification_kept_and_only_complete_alternative_is_necessary(self):
        duties = "\n".join(f"{i + 1}、维护工单流程第 {i + 1} 项" for i in range(165))
        raw = (
            f"岗位职责\n{duties}\n"
            "任职要求\n学历不限，若持外籍身份，联系微信 123abc\n"
            "必须持有焊工证或电工证\n普通话二级甲等优先"
        )
        source = prepare_portrait_inputs(
            {},
            {},
            field_source_ids={},
            original=PortraitOriginal(33, "raw_text", raw),
        )
        payload = source.model_text()
        self.assertNotIn("123abc", payload)
        split = json.loads(
            _response(payload, phrase="焊工证", kind="certificate", group="original")
        )["conditions"]
        rows = validated_conditions(source, json.dumps({"conditions": split}))
        necessary = [row["label"] for row in rows if row["tier"] == "required"]
        self.assertEqual(necessary, ["必须持有焊工证或电工证"])
        self.assertIn("普通话二级甲等优先", {row["label"] for row in rows})
        self.assertNotIn("education", {row["kind"] for row in rows})

    def test_scope_cannot_steal_a_preference_and_schedule_subsets_are_merged(self):
        schedule = "早晚轮班（07:00–15:00，15:00–23:00，含休息一小时"
        source = prepare_portrait_inputs(
            {},
            {
                "job_work_schedule": [{"id": 31, "schedule_text": schedule}],
                "job_qualification": [
                    {
                        "id": 32,
                        "related_experience": "客服经验，有保险客诉经验优先",
                    }
                ],
            },
            field_source_ids={},
        )
        facts = json.loads(source.model_text())["facts"]
        proposals = [
            {
                "tier": "requirement",
                "kind": "work_schedule",
                "label": "早晚轮班（07:00–15:00，15:00–23:00）",
                "evidence": [{"ref": facts[1]["ref"], "quote": schedule}],
            },
            {
                "tier": "preferred",
                "kind": "experience",
                "label": "客服经验优先",
                "evidence": [{"ref": facts[0]["ref"], "quote": facts[0]["text"]}],
            },
        ]
        rows = validated_conditions(source, json.dumps({"conditions": proposals}))
        schedules = [row for row in rows if row["kind"] == "work_schedule"]
        self.assertEqual([row["label"] for row in schedules], [schedule + "）"])
        self.assertEqual(schedules[0]["evidence"][0]["quote"], schedule)
        self.assertEqual(
            [row["label"] for row in rows if row["tier"] == "preferred"],
            ["有保险客诉经验优先"],
        )


@unittest.skipUnless(
    os.getenv("RESUME_WORKFLOW_TEST_URL"), "Needs an isolated MySQL database"
)
class JobPortraitMySQLTests(unittest.TestCase):
    actor = "job-portrait-test"

    def setUp(self):
        self.key = uuid4().hex
        self.settings = Settings(
            database_url=os.environ["RESUME_WORKFLOW_TEST_URL"],
            job_portrait_model_enabled=True,
            job_portrait_model=f"test-{self.key}",
            dashscope_api_key=None,
        )
        url = self.settings.require_database_url()
        self.assertIn(url.host, {"127.0.0.1", "localhost", "::1"})
        self.assertNotEqual(url.database, Settings().require_database_url().database)
        self.engine = database_engine(self.settings)
        self.addCleanup(self.engine.dispose)
        self.addCleanup(self.delete_test_rows)
        self.job_id = None

    def delete_test_rows(self):
        if self.job_id is None:
            return
        with self.engine.begin() as connection:
            owned_profiles = select(job_profile.c.id).where(
                job_profile.c.job_id == self.job_id
            )
            connection.execute(
                delete(job_portrait_condition).where(
                    job_portrait_condition.c.job_profile_id.in_(owned_profiles)
                )
            )
            connection.execute(
                delete(job_portrait_build).where(
                    job_portrait_build.c.job_profile_id.in_(owned_profiles)
                )
            )
            connection.execute(
                delete(job_profile).where(job_profile.c.job_id == self.job_id)
            )
            for table in dict.fromkeys(
                (*JOB_ARCHIVE_FIELD_TABLES.values(), job_recruiting, job_requirement)
            ):
                connection.execute(delete(table).where(table.c.job_id == self.job_id))
            batches = connection.scalars(
                select(job_parse_snapshot.c.parse_task_id).where(
                    job_parse_snapshot.c.job_id == self.job_id
                )
            ).all()
            connection.execute(
                delete(job_parse_snapshot).where(
                    job_parse_snapshot.c.job_id == self.job_id
                )
            )
            connection.execute(
                delete(job_parse_task).where(job_parse_task.c.id.in_(batches))
            )
            connection.execute(delete(job).where(job.c.id == self.job_id))

    def set_status(self, dao, status):
        head = dao.get(self.job_id)
        dao.update_recruiting(
            self.job_id,
            head.change_token,
            self.actor,
            status=status,
            open_headcount=head.open_headcount,
        )

    def prepare_fact(self, details=None, *, education_level_min=3, published=True):
        with self.engine.begin() as connection:
            parsed_source = (
                "岗位职责\n日常独立编写 SQL 查询。\n负责维护 DuckDB 数据查询流程。"
            )
            dao = JobDAO(connection)
            receipt = dao.ingest(
                "portrait-test",
                self.key,
                "1",
                sha256(parsed_source.encode()).hexdigest(),
                1,
                "job-parse-test",
                self.actor,
                jd_text=parsed_source,
            )
            self.job_id = receipt["job_id"]
            now = database_now(connection)
            self.assertTrue(
                dao.claim_task(
                    receipt["task_id"], self.actor, now, now + timedelta(minutes=1)
                )
            )
            self.assertTrue(
                dao.finish_task(
                    receipt["task_id"],
                    self.actor,
                    now,
                    parsed_json={"fields": {}},
                    quality_status=JobQualityStatus.PASSED,
                    raw_text="日常独立编写 SQL 查询。",
                )
            )
            dao.materialize_current(
                self.job_id,
                receipt["task_id"],
                self.actor,
                fields={
                    "title": "数据审核员",
                    "responsibilities": "日常独立编写 SQL 查询。",
                    "education_level_min": education_level_min,
                },
                details=details,
            )
            if published:
                self.set_status(dao, JobStatus.RECRUITING)
            return receipt["task_id"]

    def enqueue(self):
        with self.engine.begin() as connection:
            return JobPortraitDAO(connection).enqueue(
                self.job_id,
                JobDAO(connection).get(self.job_id).facts_token,
                self.settings.job_portrait_model,
                self.actor,
            )

    def test_backfill_queues_published_jobs_only(self):
        self.prepare_fact(published=False)
        with self.assertRaisesRegex(BusinessError, "先发布"):
            self.enqueue()
        with self.engine.begin() as connection:
            portraits = JobPortraitDAO(connection)
            model = self.settings.job_portrait_model
            self.assertEqual(portraits.seed_current(model, self.actor, 1), 0)
            self.set_status(JobDAO(connection), JobStatus.RECRUITING)
            self.assertEqual(portraits.seed_current(model, self.actor, 1), 1)

    def test_independent_chain_failure_retry_and_publication(self):
        self.prepare_fact(education_level_min=1)
        item = self.enqueue()
        self.assertEqual(item["id"], self.enqueue()["id"])
        self.assertEqual(
            JobPortraitWorker(self.engine, self.settings).dispatch(1)["unavailable"], 1
        )

        calls = []

        def bad_provider(*args):
            calls.append(args)
            return "not JSON"

        self.assertEqual(
            JobPortraitWorker(
                self.engine, self.settings, generate=bad_provider
            ).dispatch(1)["failed"],
            1,
        )
        self.assertEqual(len(calls), 2)
        with self.engine.begin() as connection:
            dao = JobPortraitDAO(connection)
            failed = dao.current(self.job_id)
            self.assertEqual(failed["state"], JobPortraitState.FAILED)
            self.assertEqual(failed["failure_code"], "PORTRAIT_EVIDENCE_INVALID")
            self.assertIsNone(dao.current(self.job_id, ready_only=True))
            self.assertEqual(
                dao.retry(self.job_id, item["id"], self.actor)["state"],
                JobPortraitState.QUEUED,
            )

        def generate(_model, _prompt, payload, _timeout):
            return _response(payload, tier="requirement")

        self.assertEqual(
            JobPortraitWorker(self.engine, self.settings, generate=generate).dispatch(
                1
            )["succeeded"],
            1,
        )
        with self.engine.begin() as connection:
            dao = JobPortraitDAO(connection)
            connection.execute(
                update(job_portrait_condition)
                .where(
                    job_portrait_condition.c.job_portrait_build_id == item["id"],
                    job_portrait_condition.c.kind == "education",
                )
                .values(label="高中及以下及以上")
            )
            available = JobPortraitView.model_validate(
                dao.current(self.job_id, ready_only=True)
            )
            self.assertEqual(available.job_profile_id, str(item["job_profile_id"]))
            self.assertNotIn("factVersion", available.model_dump(by_alias=True))
            self.assertNotIn("portraitVersion", available.model_dump(by_alias=True))
            self.assertEqual(available.attempt_no, 2)
            self.assertEqual(
                {row.tier for row in available.conditions}, {"hard", "requirement"}
            )
            self.assertEqual(
                JobDAO(connection).get(self.job_id).responsibilities,
                "日常独立编写 SQL 查询。",
            )
            proof = next(
                condition
                for condition in available.conditions
                if condition.tier == "hard"
            )
            self.assertEqual(proof.label, "高中及以上")
            qualification_id = connection.scalar(
                select(job_qualification.c.id).where(
                    job_qualification.c.job_id == self.job_id
                )
            )
            self.assertEqual(proof.evidence[0].source_table, "job_qualification")
            self.assertEqual(proof.evidence[0].source_id, str(qualification_id))
            responsibility = next(
                condition
                for condition in available.conditions
                if condition.kind == "tool"
            )
            basic_id = connection.scalar(
                select(job_duty.c.id).where(job_duty.c.job_id == self.job_id)
            )
            self.assertEqual(responsibility.evidence[0].source_table, "job_duty")
            self.assertEqual(responsibility.evidence[0].source_id, str(basic_id))
            self.assertEqual(responsibility.evidence[0].field, "responsibilities")

    def test_portrait_uses_original_of_confirmed_fact_after_source_replacement(self):
        confirmed_snapshot = self.prepare_fact()
        self.enqueue()
        with self.engine.begin() as connection:
            dao = JobDAO(connection)
            claimed = JobPortraitDAO(connection).claim(
                self.actor,
                self.settings.job_portrait_model,
                database_now(connection),
                60,
                job_id=self.job_id,
            )
            replacement = "岗位职责：负责维护 PostgreSQL。"
            receipt = dao.ingest(
                "portrait-test",
                self.key,
                "2",
                sha256(replacement.encode()).hexdigest(),
                1,
                "job-parse-test",
                self.actor,
                jd_text=replacement,
            )
            self.assertNotEqual(
                dao.get(self.job_id).current_input_id, receipt["source_id"]
            )
            with self.assertRaisesRegex(BusinessError, "暂停招聘"):
                dao.select_source(
                    self.job_id,
                    receipt["source_id"],
                    dao.get(self.job_id).change_token,
                    self.actor,
                )
            self.set_status(dao, JobStatus.PAUSED)
            dao.select_source(
                self.job_id,
                receipt["source_id"],
                dao.get(self.job_id).change_token,
                self.actor,
            )
            self.assertEqual(dao.get(self.job_id).jd_text, replacement)

        calls = []

        def generate(_model, _prompt, payload, _timeout):
            calls.append(payload)
            self.assertIn("DuckDB", payload)
            self.assertIn("SQL", payload)
            self.assertNotIn("PostgreSQL", payload)
            return _response(payload, phrase="DuckDB", group="original")

        worker = JobPortraitWorker(self.engine, self.settings, generate=generate)
        self.assertEqual(worker._run(claimed, monotonic() + 30), "succeeded")
        self.assertEqual(len(calls), 1)
        with self.engine.connect() as connection:
            view = JobPortraitView.model_validate(
                JobPortraitDAO(connection).current(self.job_id, ready_only=True)
            )
            condition = next(item for item in view.conditions if item.label == "DuckDB")
            self.assertEqual(condition.tier, "requirement")
            self.assertEqual(condition.evidence[0].source_id, str(confirmed_snapshot))
            self.assertEqual(condition.evidence[0].source_table, "job_parse_snapshot")
            self.assertEqual(condition.evidence[0].line_no, 3)
            self.assertEqual(condition.evidence[0].field, "input_text")

    def test_stale_model_result_cannot_publish_against_new_current_facts(self):
        self.prepare_fact()
        self.enqueue()

        def generate(_model, _prompt, payload, _timeout):
            with self.engine.begin() as connection:
                dao = JobDAO(connection)
                self.set_status(dao, JobStatus.PAUSED)
                dao.save_current(
                    self.job_id,
                    dao.get(self.job_id).change_token,
                    self.actor,
                    fields={"title": "不同岗位事实"},
                )
                self.set_status(dao, JobStatus.RECRUITING)
            return _response(payload)

        self.assertEqual(
            JobPortraitWorker(self.engine, self.settings, generate=generate).dispatch(
                1
            )["superseded"],
            1,
        )
        with self.engine.connect() as connection:
            dao = JobPortraitDAO(connection)
            self.assertIsNone(dao.current(self.job_id, ready_only=True))

    def test_late_earlier_inference_cannot_replace_a_published_result(self):
        self.prepare_fact()
        first = self.enqueue()
        later_model = f"new-{self.key}"
        with self.engine.begin() as connection:
            dao = JobPortraitDAO(connection)
            token = JobDAO(connection).get(self.job_id).facts_token
            second = dao.enqueue(self.job_id, token, later_model, self.actor)
            self.assertEqual(second["job_profile_id"], first["job_profile_id"])
            now = database_now(connection)
            old = dao.claim(
                self.actor, first["model_version"], now, 60, job_id=self.job_id
            )
            new = dao.claim(
                self.actor, second["model_version"], now, 60, job_id=self.job_id
            )
        with self.engine.begin() as connection:
            dao = JobPortraitDAO(connection)
            for build in (new, old):
                inputs = dao.inputs(build)
                conditions = validated_conditions(
                    inputs, _response(inputs.model_text())
                )
                self.assertEqual(dao.finish(build, conditions=conditions), "succeeded")
            profile = connection.execute(
                select(job_profile).where(job_profile.c.job_id == self.job_id)
            ).one()
            self.assertEqual(profile.current_build_id, second["id"])
            self.assertEqual(
                dao.current(self.job_id, ready_only=True)["id"], second["id"]
            )
            self.assertCountEqual(
                connection.scalars(
                    select(job_portrait_build.c.id).where(
                        job_portrait_build.c.job_profile_id == profile.id,
                        job_portrait_build.c.state == JobPortraitState.READY,
                    )
                ),
                [first["id"], second["id"]],
            )

    def test_refresh_keeps_previous_display_and_publishes_empty_coverage(self):
        self.prepare_fact()
        previous = self.enqueue()
        with self.engine.begin() as connection:
            dao = JobPortraitDAO(connection)
            pending = dao.claim(
                self.actor,
                previous["model_version"],
                database_now(connection),
                60,
                job_id=self.job_id,
            )
            inputs = dao.inputs(pending)
            conditions = validated_conditions(inputs, _response(inputs.model_text()))
            self.assertEqual(dao.finish(pending, conditions=conditions), "succeeded")
            connection.execute(
                update(job_portrait_build)
                .where(job_portrait_build.c.id == previous["id"])
                .values(
                    producer_version="job-portrait-legacy-test",
                    input_digest=sha256(b"previous-prompt").digest(),
                )
            )
            old = dao.current(self.job_id)
            self.assertFalse(old["coverage_complete"])
            self.assertTrue(old["refresh_available"])

            self.assertEqual(
                dao.seed_current(previous["model_version"], self.actor, 1), 1
            )
            refreshing = dao.current(self.job_id)
            self.assertEqual(refreshing["id"], previous["id"])
            self.assertTrue(refreshing["refreshing"])
            self.assertFalse(refreshing["coverage_complete"])

            claimed = dao.claim(
                self.actor,
                previous["model_version"],
                database_now(connection),
                60,
                job_id=self.job_id,
            )
            self.assertEqual(dao.finish(claimed, conditions=[]), "succeeded")
            current = JobPortraitView.model_validate(dao.current(self.job_id))
            self.assertEqual(current.state, JobPortraitState.READY)
            self.assertTrue(current.coverage_complete)
            self.assertFalse(current.refreshing)
            self.assertEqual(current.conditions, [])
            self.assertEqual(len(current.dimensions), 7)

    def test_edit_updates_the_current_archive_and_invalidates_current_portrait(self):
        snapshot_id = self.prepare_fact(
            {
                "job_requirement": [
                    {
                        "requirement_type": 2,
                        "requirement_name": "SQL",
                        "evidence_origin": 1,
                        "evidence_text": "SQL 优先",
                    }
                ]
            }
        )
        self.enqueue()
        worker = JobPortraitWorker(
            self.engine,
            self.settings,
            generate=lambda _model, _prompt, payload, _timeout: _response(payload),
        )
        self.assertEqual(worker.dispatch(1, job_id=self.job_id)["succeeded"], 1)
        with self.engine.begin() as connection:
            dao = JobDAO(connection)
            self.set_status(dao, JobStatus.PAUSED)
            dao.save_current(
                self.job_id,
                dao.get(self.job_id).change_token,
                self.actor,
                fields={"title": "新档案"},
            )
            profile = connection.execute(
                select(job_profile).where(job_profile.c.job_id == self.job_id)
            ).one()
            self.assertIsNone(profile.current_build_id)
            self.assertIsNone(JobPortraitDAO(connection).current(self.job_id))
            current = dao.read_current_fact(self.job_id)
            self.assertEqual(current["profile"]["title"], "新档案")
            self.assertEqual(current["profile"]["parse_snapshot_id"], snapshot_id)
