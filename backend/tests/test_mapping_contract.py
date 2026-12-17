import unittest
from uuid import uuid4

from pydantic import ValidationError

from app.schemas.knowledge.mapping import MappingDecision, MappingQuery


class MappingContractTests(unittest.TestCase):
    def setUp(self):
        self.bind = {
            "requestKey": str(uuid4()),
            "catalog": "position",
            "action": "bind",
            "items": [{"id": "9007199254740993", "revision": 1}],
            "targetReference": "ZW000001",
            "reason": "核对当前任职记录",
        }

    def test_only_explicit_items_are_bound_and_alias_is_opt_in(self):
        body = MappingDecision.model_validate(self.bind)
        self.assertFalse(body.publish_alias)
        self.assertEqual(body.items[0].id, "9007199254740993")
        self.assertTrue(
            MappingDecision.model_validate(
                {**self.bind, "publishAlias": True}
            ).publish_alias
        )

    def test_duplicate_selection_or_inapplicable_arguments_are_rejected(self):
        for changes in (
            {"items": self.bind["items"] * 2},
            {"items": []},
            {"targetReference": None},
            {"action": "defer"},
            {"action": "ignore", "targetReference": None, "publishAlias": True},
            {"action": "create", "targetReference": None},
            {"newTerm": {"label": "职位"}},
            {"attributes": {"source": 10}},
            {"relations": {"parent_code": ["ZW0000000001"]}},
        ):
            with self.subTest(changes=changes), self.assertRaises(ValidationError):
                MappingDecision.model_validate({**self.bind, **changes})

    def test_queries_select_current_fields_by_resume_and_parse_task(self):
        with self.assertRaises(ValidationError):
            MappingQuery.model_validate({"versionId": "21"})
        query = MappingQuery.model_validate(
            {"parseTaskId": "21", "resumeId": "6", "status": "all"}
        )
        self.assertEqual((query.parse_task_id, query.resume_id), ("21", "6"))
