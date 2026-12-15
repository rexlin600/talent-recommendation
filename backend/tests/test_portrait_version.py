import unittest

from sqlalchemy import create_engine, literal, select

from app.common.util.portrait_version import newer_generator, supported_generator


class PortraitGeneratorVersionTests(unittest.TestCase):
    def test_queue_and_locked_writer_agree_on_rolling_releases(self):
        versions = [
            (None, True),
            ("original-import", True),
            ("job-portrait-v2", True),
            ("job-portrait-v10", True),
            ("job-portrait-v11", False),
            ("job-portrait-v100", False),
        ]
        engine = create_engine("sqlite://")
        with engine.connect() as connection:
            for stored, allowed in versions:
                with self.subTest(version=stored):
                    self.assertEqual(
                        not newer_generator(stored, "job-portrait-v10"), allowed
                    )
                    sql = select(
                        supported_generator(literal(stored), "job-portrait-v10")
                    )
                    self.assertEqual(bool(connection.scalar(sql)), allowed)
