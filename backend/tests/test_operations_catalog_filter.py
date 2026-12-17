from unittest import TestCase
from unittest.mock import Mock, patch

from pydantic import ValidationError

from app.schemas.knowledge.management import SourcesQuery
from app.schemas.knowledge.mapping import MappingQuery
from app.services.knowledge import monitor


class OperationsCatalogFilterTests(TestCase):
    def test_catalog_subset_validation(self):
        for query in (SourcesQuery, MappingQuery):
            self.assertEqual(query().selected_catalogs, ())
            self.assertEqual(query(catalog="skill").selected_catalogs, ("skill",))
            self.assertEqual(
                query(catalogs="position, skill,position").selected_catalogs,
                ("position", "skill"),
            )
            for invalid in (
                {"catalogs": ""},
                {"catalogs": "school,"},
                {"catalogs": "school,unknown"},
                {"catalogs": "skill", "catalog": "skill"},
            ):
                with self.subTest(query=query, invalid=invalid):
                    with self.assertRaises(ValidationError):
                        query.model_validate(invalid)

    def test_current_skill_source_is_only_queried_for_selected_skill_or_all(self):
        connection = Mock()
        with (
            patch.object(monitor, "current_skill_sources") as skills,
            patch.object(monitor, "live") as live,
        ):
            monitor.current_sources(connection, catalogs="position,company")
            skills.assert_not_called()
            live.assert_called_once_with(None, None, catalogs="position,company")
            live.reset_mock()
            monitor.current_sources(connection, catalogs="position,skill")
            skills.assert_called_once_with(connection, include_ignored=True)
            live.assert_called_once_with(
                None, skills.return_value, catalogs="position,skill"
            )
