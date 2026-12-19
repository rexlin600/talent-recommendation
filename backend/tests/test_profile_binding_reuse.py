import unittest
from unittest.mock import Mock, patch

from app.common.enums.talent_enums import ProfileState
from app.services.talent.profile.worker import (
    FACET_VERSION,
    GENERATOR_VERSION,
    ProfileWorker,
)


class ProfileBindingReuseTests(unittest.TestCase):
    def test_recheck_active_bindings_before_reusing_unchanged_sources(self):
        row = {
            "id": 10,
            "talent_id": 20,
            "state": ProfileState.UPDATE_PENDING,
            "generator_version": GENERATOR_VERSION,
            "input_digest": b"a",
            "facet_version": FACET_VERSION,
            "lexicon_version": 2,
            "source_manifest": {},
            "build_meta": {"labels": {"count": 1, "bindings": 1}},
        }
        inputs = {"portrait_terms": [], "portrait_references": []}
        worker = ProfileWorker(Mock(), "test")
        prior = Mock(catalog="skill", reference="A")
        connection = Mock()
        with (
            patch(
                "app.services.talent.profile.worker.published_labels",
                return_value=[prior],
            ) as load,
            patch(
                "app.services.talent.profile.worker.resolve_labels",
                return_value=[prior],
            ) as resolve,
        ):

            def reusable():
                return worker._reusable(
                    row, b"a", 2, connection=connection, inputs=inputs
                )

            self.assertTrue(reusable())
            resolve.return_value = [Mock(catalog="skill", reference="B")]
            self.assertFalse(reusable())
            load.return_value = []
            self.assertFalse(reusable())
            self.assertEqual(resolve.call_count, 2)
