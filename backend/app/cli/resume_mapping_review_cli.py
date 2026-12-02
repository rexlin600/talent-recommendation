"""Synchronize dictionary occurrences for existing active résumé profiles."""

from argparse import ArgumentParser

from sqlalchemy import select

from app.common.enums.resume_enums import ResumeStatus
from app.core.config import Settings
from app.core.database.engine import database_engine
from app.dao.resume import ResumeDAO
from app.models.resume import resume
from app.services.resume.archive import ArchiveService
from app.services.resume.mapping_index import sync_resume_mappings


def backfill_mapping_occurrences(
    archive: ArchiveService, batch_size: int = 100
) -> dict[str, int]:
    if not 1 <= batch_size <= 1_000:
        raise ValueError("回填批量大小必须为 1 至 1000")
    counts = {"resumes": 0, "occurrences": 0}
    before = 0
    while True:
        with archive.engine.begin() as connection:
            rows = (
                connection.execute(
                    select(resume)
                    .where(
                        resume.c.id > before,
                        resume.c.is_deleted == 0,
                        resume.c.status != ResumeStatus.INVALID,
                    )
                    .order_by(resume.c.id)
                    .limit(batch_size)
                    .with_for_update()
                )
                .mappings()
                .all()
            )
            if not rows:
                return counts
            dao = ResumeDAO(connection)
            for row in rows:
                profile = archive.current_profile(dao, row)
                if profile is not None:
                    counts["resumes"] += 1
                    counts["occurrences"] += sync_resume_mappings(
                        connection,
                        row["id"],
                        profile,
                        backfill_parse_task_id=row["profile_parse_task_id"],
                    )
            before = rows[-1]["id"]


def main() -> None:
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("--batch-size", type=int, default=100)
    args = parser.parse_args()
    settings = Settings()
    engine = database_engine(settings)
    try:
        result = backfill_mapping_occurrences(
            ArchiveService(engine, settings), args.batch_size
        )
        print(" ".join(f"{name}={count}" for name, count in result.items()))
    finally:
        engine.dispose()


if __name__ == "__main__":
    main()
