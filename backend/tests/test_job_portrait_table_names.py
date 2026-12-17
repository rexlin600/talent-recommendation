import re
import unittest
from pathlib import Path

from app.models import job


class JobPortraitTableNamesTest(unittest.TestCase):
    def test_baseline_and_model_have_same_portrait_tables(self):
        schema = Path(__file__).resolve().parents[2] / "docs/schema/3. schema_job.sql"
        ddl = schema.read_text(encoding="utf-8")
        ddl_names = set(re.findall(r"^CREATE TABLE `?(\w+)`?", ddl, re.MULTILINE))
        requirement_tables = {
            "job_portrait_requirement",
            "job_portrait_requirement_term",
            "job_portrait_requirement_evidence",
        }
        self.assertTrue({"job_portrait", *requirement_tables} <= ddl_names)
        self.assertFalse(
            {"job_requirement", "job_requirement_term", "job_requirement_evidence"}
            & ddl_names
        )
        self.assertEqual(
            {getattr(job, name).name for name in requirement_tables},
            requirement_tables,
        )
