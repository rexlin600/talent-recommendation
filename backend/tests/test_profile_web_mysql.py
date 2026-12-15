import os
import unittest
from datetime import date, datetime
from unittest.mock import Mock
from uuid import uuid4

from fastapi.testclient import TestClient
from sqlalchemy import delete, insert, update

from app.apps.web.main import create_app
from app.core.config import Settings
from app.core.database.engine import database_engine
from app.models.resume import resume, resume_archive_state
from app.models.talent import talent, talent_portrait, talent_resume


@unittest.skipUnless(
    os.getenv("RESUME_WORKFLOW_TEST_URL"), "Requires an isolated migrated test database"
)
class ProfileWebMySQLTests(unittest.TestCase):
    def setUp(self):
        settings = Settings(database_url=os.environ["RESUME_WORKFLOW_TEST_URL"])
        url = settings.require_database_url()
        self.assertIn(url.host, {"127.0.0.1", "localhost", "::1"})
        self.assertNotEqual(url.database, Settings().require_database_url().database)
        self.engine = database_engine(settings)
        self.addCleanup(self.engine.dispose)
        with self.engine.begin() as c:
            self.resume_id = c.execute(
                insert(resume).values(
                    channel_code=100,
                    source_key=uuid4().hex,
                    sha256="d" * 64,
                    status=3,
                    fetched_at=datetime(2026, 12, 1),
                )
            ).inserted_primary_key[0]
            c.execute(
                insert(resume_archive_state).values(
                    resume_id=self.resume_id,
                    confirmed_at=datetime(2026, 12, 1),
                )
            )
            self.owner = c.execute(
                insert(talent).values(
                    resume_primary_id=self.resume_id,
                    version=7,
                )
            ).inserted_primary_key[0]
            c.execute(
                insert(talent_resume).values(
                    talent_id=self.owner,
                    resume_id=self.resume_id,
                    bind_method=1,
                    bind_reason={},
                )
            )
            c.execute(
                insert(talent_portrait).values(
                    talent_id=self.owner,
                    profile_version=0,
                    state=1,
                )
            )
        self.addCleanup(self.remove_fixture)
        self.client = self.enterContext(
            TestClient(create_app(Mock(engine=self.engine, actor="test")))
        )
        self.path = f"/v1/talent-portraits/{self.owner}"
        self.body = {
            "expectedTalentVersion": 7,
            "expectedProfileVersion": 0,
            "reason": "复核资料",
        }

    def remove_fixture(self):
        with self.engine.begin() as c:
            c.execute(
                delete(talent_portrait).where(talent_portrait.c.talent_id == self.owner)
            )
            c.execute(
                delete(talent_resume).where(talent_resume.c.talent_id == self.owner)
            )
            c.execute(delete(talent).where(talent.c.id == self.owner))
            c.execute(
                delete(resume_archive_state).where(
                    resume_archive_state.c.resume_id == self.resume_id
                )
            )
            c.execute(delete(resume).where(resume.c.id == self.resume_id))

    def test_pending_portrait_unchanged_by_rejected_rebuilds(self):
        original = self.client.get(self.path)
        self.assertEqual(original.status_code, 200, original.text)
        self.assertEqual(original.headers["Cache-Control"], "no-store")
        body = original.json()["data"]
        self.assertEqual(
            (body["talentId"], body["profileVersion"]), (str(self.owner), 0)
        )
        self.assertFalse(body["strengths"])
        self.assertFalse(body["risks"])
        for mutation in ({"expectedTalentVersion": 6}, {"expectedProfileVersion": 1}):
            with self.subTest(mutation=mutation):
                response = self.client.post(
                    self.path + "/rebuild", json=self.body | mutation
                )
                self.assertEqual(response.status_code, 409, response.text)
                self.assertEqual(self.client.get(self.path).json()["data"], body)

    def test_stale_source_revision_hides_published_content_in_directory_and_detail(
        self,
    ):
        """A manifest older than the live résumé revision must hide every stored fact."""
        with self.engine.begin() as c:
            c.execute(
                update(talent_portrait)
                .where(talent_portrait.c.talent_id == self.owner)
                .values(
                    state=2,
                    profile_version=1,
                    published_resume_id=self.resume_id,
                    published_resume_revision=0,
                    assessed_at=datetime(2026, 12, 1),
                    summary_text="旧版摘要 old-revision-highlight",
                    source_manifest={
                        "primary_resume_id": self.resume_id,
                        "supplement_ids": [],
                        "sources": [{"resume_id": self.resume_id, "revision": 0}],
                    },
                )
            )
            c.execute(
                update(resume_archive_state)
                .where(resume_archive_state.c.resume_id == self.resume_id)
                .values(revision=1)
            )
        for path in (
            self.path,
            f"/v1/talents/{self.owner}",
            f"/v1/talents?q={self.owner}",
        ):
            response = self.client.get(path)
            self.assertEqual(response.status_code, 200, response.text)
            self.assertNotIn("old-revision-highlight", response.text)

    def test_retention_expiry_hides_profile_and_rebuild(self):
        with self.engine.begin() as c:
            c.execute(
                update(talent)
                .where(talent.c.id == self.owner)
                .values(retention_until=date(2000, 1, 1))
            )
        for response in (
            self.client.get(self.path),
            self.client.post(self.path + "/rebuild", json=self.body),
        ):
            self.assertEqual(response.status_code, 404, response.text)
            self.assertEqual(response.headers["Cache-Control"], "no-store")
            self.assertNotIn("测试档案", response.text)
            self.assertNotIn("private-test-only", response.text)
