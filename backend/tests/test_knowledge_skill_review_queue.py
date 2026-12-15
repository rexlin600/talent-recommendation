"""Candidate vocabulary can be reviewed without granting a stale source visibility."""

from unittest import TestCase
from unittest.mock import patch

from sqlalchemy import create_engine, literal, select

from app.schemas.knowledge.skill_candidates import SkillCandidateQuery
from app.services.knowledge.skill_review import skill_candidates


class SkillReviewQueueTests(TestCase):
    def test_include_unlinked_retains_published_source_checks(self):
        engine = create_engine("sqlite://")
        self.addCleanup(engine.dispose)
        with engine.begin() as connection:
            connection.exec_driver_sql(
                "CREATE TABLE kb_skill (id, concept_code, concept_name, skill_kind, "
                "state, is_deleted)"
            )
            connection.exec_driver_sql(
                "INSERT INTO kb_skill VALUES "
                "(1, 'known', '有待人工来源', 'TOOL', 3, 0),"
                "(2, 'orphan', '无画像来源', 'METHOD', 3, 0),"
                "(3, 'active', '已启用', 'TOOL', 1, 0),"
                "(4, 'deleted', '已删除', 'METHOD', 3, 1)"
            )
            visible = select(
                literal("known").label("concept_code"),
                literal("manual").label("status"),
                literal("job").label("subject_type"),
                literal(123).label("subject_id"),
                literal("duty").label("source_field"),
                literal("token").label("portrait_version"),
                literal("合成证据").label("excerpt"),
            ).subquery()
            with patch("app.services.knowledge.skill_review.current_skill_sources", return_value=visible):
                plain = skill_candidates(connection, SkillCandidateQuery())
                self.assertEqual([r.code for r in plain.items], ["known"])
                expanded = skill_candidates(connection, SkillCandidateQuery(includeUnlinked=True))
                self.assertEqual(expanded.total, 2)
                self.assertEqual([r.code for r in expanded.items], ["known", "orphan"])
                self.assertEqual(expanded.items[0].sources[0].excerpt, "合成证据")
                self.assertEqual(expanded.items[1].sources, [])
                self.assertEqual(expanded.items[1].job_count, 0)
                filtered = skill_candidates(
                    connection, SkillCandidateQuery(includeUnlinked=True, manualOnly=True)
                )
                self.assertEqual([r.code for r in filtered.items], ["known"])
                specific = skill_candidates(
                    connection, SkillCandidateQuery(includeUnlinked=True, code="orphan")
                )
                self.assertEqual([r.code for r in specific.items], ["orphan"])
