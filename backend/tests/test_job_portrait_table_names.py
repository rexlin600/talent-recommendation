import re
import unittest
from pathlib import Path
from unittest.mock import Mock

from app.cli.rename_job_portrait_tables import RENAMES, check_rename_shape, rename_plan
from app.models import job_portrait


class JobPortraitTableNamesTest(unittest.TestCase):
    old = {"job_portrait", *(source for source, _ in RENAMES)}
    new = {"job_portrait", *(target for _, target in RENAMES)}

    def test_baseline_and_model_have_same_new_namespace(self):
        ddl = (Path(__file__).resolve().parents[2] / "docs/schema/3. schema_job.sql").read_text()
        ddl_names = set(re.findall(r"^CREATE TABLE (\w+)", ddl, re.MULTILINE))
        self.assertTrue(self.new <= ddl_names)
        self.assertFalse((self.old - {"job_portrait"}) & ddl_names)
        self.assertEqual(
            {getattr(job_portrait, target).name for _, target in RENAMES},
            self.new - {"job_portrait"},
        )

    def test_all_or_none_both_directions(self):
        legacy = {"job_portrait_fact", "job_portrait_necessity"}
        self.assertEqual(rename_plan(self.old | legacy, set()), RENAMES)
        self.assertEqual(rename_plan(self.new | legacy, set()), ())
        self.assertEqual(rename_plan(self.old, set(), rollback=True), ())
        self.assertEqual(
            rename_plan(self.new, set(), rollback=True),
            tuple((new, old) for old, new in RENAMES),
        )
        self.assertEqual(
            rename_plan({"job_portrait"} | legacy, set(), allow_absent=True), ()
        )

    def test_refuse_incomplete_conflicting_or_view_namespace(self):
        for tables, views in (
            (self.old - {"job_portrait"}, set()),
            (self.old - {RENAMES[0][0]}, set()),
            (self.old | {RENAMES[0][1]}, set()),
            (self.old, {RENAMES[0][1]}),
            ({"job_portrait"}, set()),
            ({"job_portrait", RENAMES[0][0]}, set()),
        ):
            with self.subTest(tables=tables, views=views), self.assertRaises(RuntimeError):
                rename_plan(tables, views)
        with self.assertRaises(RuntimeError):
            rename_plan({"job_portrait", RENAMES[0][0]}, set(), allow_absent=True)

    def test_refuse_early_archive_schema_instead_of_relabeling_it(self):
        db = Mock()
        inspector = Mock()
        inspector.get_columns.return_value = [{"name": name} for name in ("id", "job_id")]
        with self.assertRaisesRegex(RuntimeError, "job_requirement 不是已发布"):
            check_rename_shape(db, inspector, RENAMES)
        db.execute.assert_not_called()
