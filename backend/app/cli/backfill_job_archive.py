"""Fill missing derived job archive values after the consolidated schema migration."""

from argparse import ArgumentParser
from collections import Counter

from sqlalchemy import select, update

from app.core.config import Settings
from app.core.database.engine import database_engine
from app.models.parsing import ParseBatchType
from app.models.job import (
    job,
    job_basic,
    job_duty,
    job_parse_snapshot,
    job_work_time,
)
from app.services.job.knowledge import resolve_job_fields
from app.services.job.parsing import work_schedule_times


def _write(connection, table, row_id, values, apply):
    if apply:
        connection.execute(update(table).where(table.c.id == row_id).values(**values))


def backfill(connection, *, apply=False):
    counts = Counter(duty_summaries=0, work_schedules=0, industries=0)
    duty = job_duty.c
    for row in connection.execute(
        select(duty.id, duty.responsibilities).where(
            duty.is_deleted == 0,
            duty.summary_text.is_(None),
            duty.responsibilities.is_not(None),
        )
    ):
        if row.responsibilities:
            summary = "；".join(row.responsibilities[:5])[:100]
            _write(connection, job_duty, row.id, {"summary_text": summary}, apply)
            counts["duty_summaries"] += 1

    schedule = job_work_time.c
    for row in connection.execute(
        select(
            schedule.id, schedule.schedule_text, schedule.start_time, schedule.end_time
        ).where(
            schedule.is_deleted == 0,
            schedule.schedule_text.is_not(None),
            schedule.start_time.is_(None) | schedule.end_time.is_(None),
        )
    ):
        start, end = work_schedule_times(
            row.schedule_text, row.start_time, row.end_time
        )
        fields = {}
        if row.start_time is None and start is not None:
            fields["start_time"] = start
        if row.end_time is None and end is not None:
            fields["end_time"] = end
        if fields:
            _write(connection, job_work_time, row.id, fields, apply)
            counts["work_schedules"] += 1

    basic = job_basic.c
    for row in connection.execute(
        select(
            basic.id,
            basic.company_name,
            basic.title,
            basic.title_concept_code,
            job_parse_snapshot.c.parsed_json,
        )
        .select_from(
            job_basic.join(job, job.c.id == basic.job_id).outerjoin(
                job_parse_snapshot,
                (job_parse_snapshot.c.id == job.c.parse_snapshot_id)
                & (job_parse_snapshot.c.batch_type == ParseBatchType.JOB),
            )
        )
        .where(
            job.c.is_deleted == 0,
            job.c.parse_snapshot_id.is_not(None),
            basic.is_deleted == 0,
            basic.industry_concept_code.is_(None),
        )
    ):
        profile = dict(row._mapping)
        sources = (row.parsed_json or {}).get("evidence", {}).get("industry_name", ())
        resolve_job_fields(
            connection,
            profile,
            {},
            industry_names=tuple(
                source.get("value") or source["quote"] for source in sources
            ),
        )
        if code := profile.get("industry_concept_code"):
            _write(
                connection, job_basic, row.id, {"industry_concept_code": code}, apply
            )
            counts["industries"] += 1
    return counts


def main():
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("--apply", action="store_true", help="save the derived values")
    args = parser.parse_args()
    engine = database_engine(Settings())
    try:
        with engine.begin() as connection:
            counts = backfill(connection, apply=args.apply)
        print(dict(counts))
    finally:
        engine.dispose()


if __name__ == "__main__":
    main()
