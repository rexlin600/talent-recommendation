"""Inspect selected candidates against today's recommendation gates without writing."""

import argparse
import json

from app.common.util.database_util import database_now
from app.core.config import Settings
from app.core.database.engine import database_engine
from app.dao.portrait_jobs import read_job_requirements
from app.exception.errors import BusinessError
from app.services.concepts import current_lexicon_version, requirement_expansions
from app.services.talent.profile_visibility import current_publications
from app.services.talent.recommendation import (
    _candidate_qualification,
    _expected_hard_ids,
    _has_effective_criteria,
    _recommendation_criteria,
)
from app.services.talent.search_projection import candidate_rows

_EMPTY_LABELS = {"", "-", "—", "–"}


def summarize(result):
    label = (result.requirement or "").strip()
    return {
        "requirementId": result.requirement_id,
        "label": None if label in _EMPTY_LABELS else label,
        "state": result.state,
        "hasEvidence": bool(result.evidence),
    }


def diagnose(connection, job_id, talent_ids):
    header, requirements = read_job_requirements(connection, job_id)
    today = database_now(connection).date()
    version = current_lexicon_version(connection)
    header["comparison_lexicon_version"] = version
    expansions = requirement_expansions(connection, version, requirements)
    criteria = _recommendation_criteria(header, requirements, expansions=expansions)
    output = {
        "jobId": str(job_id),
        "portraitToken": header["portrait_token"],
        "assessedOn": today.isoformat(),
        "hasEffectiveCriteria": _has_effective_criteria(criteria),
        "rows": [],
    }
    if not output["hasEffectiveCriteria"]:
        return output
    expected = _expected_hard_ids(requirements)
    owners = list(dict.fromkeys(talent_ids))
    rows = candidate_rows(connection, today, owners=owners)
    publications = current_publications(connection, rows, for_directory=True)
    by_owner = {row["id"]: row for row in rows}
    for owner in owners:
        row = by_owner.get(owner)
        report = (
            None
            if row is None
            else _candidate_qualification(
                connection, row, publications.get(owner), criteria, today, expected
            )
        )
        if report is None:
            entry = {
                "talentId": str(owner),
                "decision": "unavailable",
                "hardChecks": [],
            }
        else:
            decision, results, _portrait = report
            entry = {
                "talentId": str(owner),
                "decision": decision.value,
                "hardChecks": [
                    summarize(result) for result in results if result.required
                ],
            }
        output["rows"].append(entry)
    return output


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--job-id", type=int, required=True)
    parser.add_argument("--talent-id", type=int, required=True, action="append")
    args = parser.parse_args()
    if not 1 <= len(args.talent_id) <= 200 or any(
        i < 1 for i in [args.job_id, *args.talent_id]
    ):
        parser.error("Use positive IDs and at most 200 --talent-id values.")
    settings = Settings()
    if settings.require_database_url().host not in {"127.0.0.1", "localhost", "::1"}:
        parser.error("Diagnostic inspection is restricted to a local database.")
    engine = database_engine(settings)
    try:
        with engine.connect() as connection:
            connection.exec_driver_sql("START TRANSACTION READ ONLY")
            try:
                result = diagnose(connection, args.job_id, args.talent_id)
            except BusinessError as exc:
                parser.exit(1, f"{exc}\n")
            finally:
                connection.rollback()
        print(json.dumps(result, ensure_ascii=False, indent=2))
    finally:
        engine.dispose()


if __name__ == "__main__":
    main()
