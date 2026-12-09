"""Capture missing knowledge snapshots for confirmed résumé records."""

from argparse import ArgumentParser

from sqlalchemy import select

from app.common.enums.resume_enums import ResumeStatus
from app.core.config import Settings
from app.core.database.engine import database_engine
from app.dao.resume import ResumeDAO
from app.dao.talent_profile import refresh_resume_portrait_knowledge
from app.models.resume import resume, resume_archive_source, resume_archive_state
from app.services.resume.archive import ArchiveService
from app.services.resume.mapping_index import sync_resume_mappings


def backfill(archive: ArchiveService, batch_size: int) -> int:
    d, state = resume.c, resume_archive_state.c
    eligible = (
        d.is_deleted == 0,
        state.confirmed_at.is_not(None),
        d.status != ResumeStatus.INVALID,
        state.portrait_knowledge_snapshot.is_(None),
    )
    captured = cursor = 0
    while True:
        with archive.engine.connect() as connection:
            candidates = connection.scalars(
                select(d.id).select_from(resume_archive_source)
                .where(*eligible, d.id > cursor)
                .order_by(d.id)
                .limit(batch_size)
            ).all()
        if not candidates:
            return captured
        for resume_id in candidates:
            with archive.engine.begin() as connection:
                current = (
                    connection.execute(
                        select(d.id, state.profile_parse_task_id).select_from(resume_archive_source)
                        .where(d.id == resume_id, *eligible)
                        .with_for_update()
                    )
                    .mappings()
                    .one_or_none()
                )
                if current is None:
                    continue
                profile = archive.current_profile(ResumeDAO(connection), current)
                if profile is not None:
                    sync_resume_mappings(
                        connection,
                        resume_id,
                        profile,
                        backfill_parse_task_id=current["profile_parse_task_id"],
                    )
                refresh_resume_portrait_knowledge(
                    connection, resume_id, contacts=profile.contacts if profile else ()
                )
                captured += 1
        cursor = candidates[-1]


def main() -> None:
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("--batch-size", type=int, default=100)
    args = parser.parse_args()
    if args.batch_size < 1:
        parser.error("--batch-size must be positive")
    settings = Settings()
    engine = database_engine(settings)
    try:
        count = backfill(ArchiveService(engine, settings), args.batch_size)
        print(f"已冻结 {count} 份确认简历的词库依据")
    finally:
        engine.dispose()


if __name__ == "__main__":
    main()
