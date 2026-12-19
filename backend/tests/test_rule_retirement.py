"""Data-bearing retirement tests. Only synthetic fixtures, rolled back as one transaction."""

import os
import unittest
from uuid import uuid4

from sqlalchemy import select, update

from app.dao.job import scoring
from app.dao.job.requirements import read_job_requirements_version
from app.models.job import job_duty, job_portrait
from app.models.job import job_portrait_requirement as roots
from app.models.job import job_portrait_requirement_term as leaves
from tests import test_recommendation_windows as windows
from tools import upgrade_rule_windows as upgrade


def mixed(conn, job, operator):
    profile = conn.execute(
        select(job_portrait).where(job_portrait.c.job_id == job)
    ).one()
    pid = profile.id
    token = profile.change_token
    conn.execute(
        job_duty.insert().values(
            job_id=job, responsibilities=["独立开发新经销商", "编制月报"]
        )
    )
    both = (
        conn.execute(
            select(roots.c.id)
            .where(roots.c.job_profile_id == pid, roots.c.portrait_token == token)
            .order_by(roots.c.sort_order)
        )
        .scalars()
        .all()
    )
    first, second = both[:2]
    conn.execute(
        update(roots)
        .where(roots.c.id == first)
        .values(
            kind="function",
            facet_code="ROLE.FUNCTION",
            label="旧分类",
            tier="preferred",
            use_recall=True,
            use_rank=True,
            use_gate=False,
        )
    )
    conn.execute(
        update(leaves)
        .where(leaves.c.requirement_id == first)
        .values(
            kind="function",
            facet_code="ROLE.FUNCTION",
            catalog="function",
            label="旧分类",
            concept_code="FN0000000001",
            concept_ref="FN0000000001",
        )
    )
    conn.execute(
        update(roots)
        .where(roots.c.id == second)
        .values(group_operator=operator, same_experience=True)
    )
    conn.execute(
        update(leaves).where(leaves.c.requirement_id == second).values(sort_order=1)
    )
    conn.execute(
        leaves.insert().values(
            requirement_id=second,
            sort_order=2,
            kind="function",
            facet_code="ROLE.FUNCTION",
            label="旧分类",
            catalog="function",
            concept_ref="FN0000000001",
        )
    )
    policy = {
        "version": 1,
        "mode": "custom",
        "state": "active",
        "match_points": 70,
        "items": [
            {
                "label": "旧分类",
                "points": 10,
                "logical_key": "old-a",
                "tier": "preferred",
                "requirement_id": str(first),
            },
            {
                "label": "同段组合",
                "points": 20,
                "logical_key": "old-b",
                "tier": "preferred",
                "requirement_id": str(second),
            },
        ],
        "rules_version": "legacy",
        "condition_digest": "12" * 32,
        "policy_digest": "14" * 32,
    }
    scoring._append(
        conn,
        job,
        pid,
        token,
        profile.facts_token,
        None,
        policy,
        "test",
        uuid4().hex,
        "13" * 32,
    )
    return pid, token


class CatalogInventoryTests(unittest.TestCase):
    def test_active_directories_do_not_require_retired_relation_columns(self):
        from unittest.mock import Mock

        from app.models.knowledge import CATALOGS
        from tools.migrate_knowledge_management import RETIRED, _managed

        columns = {
            spec.name: [{"name": c.name} for c in spec.table.columns]
            for spec in CATALOGS.values()
        }
        inspector = Mock()
        inspector.get_columns.side_effect = columns.__getitem__
        active = set(columns)
        self.assertEqual(len(active), 9)
        self.assertTrue(_managed(inspector, active))
        self.assertFalse(_managed(inspector, active | {RETIRED[0]}))
        self.assertFalse(_managed(inspector, active - {"kb_position"}))
        columns["kb_company"] = [
            entry for entry in columns["kb_company"] if entry["name"] != "industry_json"
        ]
        self.assertFalse(_managed(inspector, active))
        for cols in columns.values():
            cols.append({"name": "relation_rules"})
        self.assertTrue(_managed(inspector, active))
        columns["kb_company"] = [
            {"name": "catalog_revision"},
            {"name": "relation_rules"},
        ]
        self.assertFalse(_managed(inspector, active))


class RuleMigrationCommentTests(unittest.TestCase):
    def test_retirement_keeps_other_terms_and_custom_descriptions(self):
        label = "词库类型，position 职位、function 职能、skill 技能、region 地区"
        actual = upgrade._current_comment("ops_kb_mapping_occurrence", "catalog", label)
        self.assertEqual(actual, label.replace("function 职能、", ""))
        self.assertEqual(
            upgrade._current_comment("ops_kb_mapping_occurrence", "catalog", actual),
            actual,
        )
        self.assertEqual(
            upgrade._current_comment(
                "talent_portrait_signal", "relevance", "信号与所属经历或职能的相关度"
            ),
            "信号与所属经历的相关度",
        )
        self.assertEqual(
            upgrade._current_comment("recommend_window_item", "decision", "本地说明"),
            "本地说明",
        )

    def test_legacy_window_labels_are_replaced_once(self):
        table = upgrade.recommend_window_item
        for field, previous in (
            ("decision", "资格核验 eligible 已通过并允许列入推荐"),
            ("recall_score", "本窗口复核有效的召回融合分，仅用于同分排序"),
        ):
            current = upgrade._current_comment(table.name, field, previous)
            self.assertEqual(current, table.c[field].comment)
            self.assertEqual(
                upgrade._current_comment(table.name, field, current), current
            )


@unittest.skipUnless(
    os.getenv("RESUME_WORKFLOW_TEST_URL"), "Requires isolated workflow schema"
)
class RetirementTests(unittest.TestCase):
    def test_retirement_never_confirms_hard_conditions_on_behalf_of_recruiters(self):
        from types import SimpleNamespace

        from app.dao.job.portrait import JobPortraitDAO
        from app.dao.job.published import _published_requirements

        source = windows.RecommendationWindowMySQLTests()
        self.addCleanup(source.doCleanups)
        source.setUp()
        job = source.job()
        with source.engine.connect() as conn:
            pid, token = mixed(conn, job, "any")
            r = roots.c
            conn.execute(
                update(roots)
                .where(r.job_profile_id == pid, r.portrait_token == token)
                .values(tier="hard", use_gate=1)
            )
            upgrade.migrate_jobs(conn)
            dao = JobPortraitDAO(conn)
            staged = dao.current(job)
            changes = staged["migration_review"]["changes"]
            self.assertEqual(len(changes), 2)
            self.assertTrue(all(c["proposed_use"] == "review" for c in changes))
            first, second, years = _published_requirements(
                conn, pid, staged["change_token"]
            )
            self.assertTrue(first["migration_pending"])
            self.assertTrue(years["use_gate"])
            self.assertFalse(
                any(
                    v["use_gate"] or v["use_recall"] or v["use_rank"]
                    for v in [first, second]
                )
            )
            confirmed = dao.confirm_migration(
                job,
                SimpleNamespace(
                    migration_digest=staged["migration_review"]["digest"],
                    expected_change_token=staged["change_token"],
                    expected_policy_version=staged["score_policy"]["version"],
                ),
                "9527",
            )
            self.assertIsNone(confirmed["migration_review"])
            self.assertEqual(confirmed["conditions"][1]["rule"]["operator"], "any")
            self.assertFalse(confirmed["conditions"][1]["use_gate"])
            self.assertTrue(
                confirmed["conditions"][0]["rule_spec"]["evidence_requirement"]
            )
            conn.rollback()

    def test_inactive_compound_conditions_keep_operator_and_original_points(self):
        source = windows.RecommendationWindowMySQLTests()
        self.addCleanup(source.doCleanups)
        source.setUp()
        fixtures = {source.job(): mode for mode in ["all", "any"]}
        with source.engine.connect() as conn:
            before = {job: mixed(conn, job, mode) for job, mode in fixtures.items()}
            self.assertEqual(
                set(upgrade.affected(conn)), {pid for pid, _ in before.values()}
            )
            upgrade.migrate_jobs(conn)
            upgrade.migrate_jobs(conn)
            self.assertEqual(upgrade.affected(conn), [])
            for job, mode in fixtures.items():
                pid, token = before[job]
                policy = scoring.latest(conn, job)
                self.assertEqual(
                    (policy["state"], policy["policy_version"]), ("pending", 2)
                )
                self.assertNotEqual(token, policy["portrait_token"])
                values = scoring.previous_allocations(conn, job)
                self.assertEqual([v["points"] for v in values], [70, 10, 20])
                plain, group, hours = read_job_requirements_version(
                    conn, pid, policy["portrait_token"]
                )
                self.assertEqual(plain["kind"], "responsibility_scope")
                for row in [plain, group]:
                    self.assertFalse(
                        row["use_gate"] or row["use_recall"] or row["use_rank"]
                    )
                    self.assertEqual(row["rule_spec"]["purpose"], "review")
                    self.assertTrue(row["evidence"])
                self.assertTrue(group["rule"]["same_experience"])
                self.assertEqual(group["rule"]["operator"], mode)
                self.assertEqual(
                    [r["kind"] for r in group["rule"]["terms"]],
                    ["tool", "responsibility_scope"],
                )
                self.assertEqual((hours["kind"], hours["use_gate"]), ("work_years", 1))
            conn.rollback()
