"""Keep one current résumé profile and move shared workflows to system tables."""

from collections.abc import Iterator

from alembic import context, op
from app.common.enums.resume_enums import ResumeStatus
from app.common.util.resume_crypto_util import ResumeCrypto
from app.core.config import Settings
from app.core.database.alembic.legacy_resume_schema import (
    kb_mapping_catalog_lock,
    resume_archive,
    resume_archive_version,
    resume_cloud_file,
    resume_draft_list_projection,
    resume_export,
    resume_export_item,
    resume_ingest_batch,
    resume_ingest_item,
    resume_mapping_occurrence,
    resume_mapping_review,
    resume_operation_log,
)
from app.models.knowledge import kb_mapping_occurrence, kb_mapping_review
from app.models.resume import (
    resume,
    resume_basic,
    resume_parse_snapshot,
    resume_parse_task,
)
from app.models.system import sys_export, sys_export_item, sys_operation_log
from app.schemas.resume.profile import ResumeProfile
from sqlalchemy import (
    Column,
    Connection,
    case,
    func,
    inspect,
    literal,
    select,
    text,
    update,
)
from sqlalchemy.dialects.mysql import BIGINT, DATETIME, INTEGER, insert
from sqlalchemy.schema import CreateIndex, CreateTable

revision = "20261207_resume_simplify"
down_revision = "20261206_resume_reported_age"
branch_labels = None
depends_on = None

_RESUME_DOMAIN = "resume"
_OLD_TABLES = (
    resume_mapping_occurrence,
    resume_mapping_review,
    kb_mapping_catalog_lock,
    resume_draft_list_projection,
    resume_export_item,
    resume_export,
    resume_operation_log,
    resume_archive_version,
    resume_archive,
    resume_cloud_file,
    resume_ingest_item,
    resume_ingest_batch,
)
_NEW_TABLES = (
    sys_export,
    sys_export_item,
    sys_operation_log,
    kb_mapping_review,
    kb_mapping_occurrence,
)


def upgrade() -> None:
    if context.is_offline_mode():
        raise RuntimeError("The résumé layout migration requires an online database.")

    bind = op.get_bind()
    names = {table.name for table in _OLD_TABLES}
    available = set(inspect(bind).get_table_names())
    existing = names.intersection(available)
    if existing and existing != names:
        missing = ", ".join(sorted(names - existing))
        raise RuntimeError(
            f"The old résumé layout is incomplete. Missing tables: {missing}."
        )
    if existing:
        _check_pending_files(bind)
    elif not {table.name for table in _NEW_TABLES}.issubset(available):
        raise RuntimeError("Neither the old nor the completed résumé layout exists.")

    _create_layout(bind)
    if not existing:
        # A restart after the atomic DROP only needs to record the revision.
        return

    settings = Settings()
    _backfill_profiles(bind, settings)
    _backfill_parse_contacts(bind, ResumeCrypto(settings.resume_data_key))
    _copy_system_workflows(bind)
    _backfill_batch_sizes(bind)
    _copy_mapping_workflow(bind)

    # MySQL DDL commits independently. Finish all data writes before the one
    # atomic statement that removes the old InnoDB tables.
    tables = ", ".join(table.name for table in _OLD_TABLES)
    with op.get_context().autocommit_block():
        op.execute(f"DROP TABLE {tables}")


def _check_pending_files(bind: Connection) -> None:
    cloud = resume_cloud_file.c
    if bind.scalar(select(cloud.id).where(cloud.state != "deleted").limit(1)):
        raise RuntimeError(
            "Legacy résumé cloud files still need cleanup. Drain the old cleanup job "
            "before upgrading."
        )
    item = resume_ingest_item.c
    document = resume.c
    registered = select(document.id).where(document.file_id == item.file_id).exists()
    if bind.scalar(
        select(item.id)
        .where(item.resume_id.is_(None), item.file_id.is_not(None), ~registered)
        .limit(1)
    ):
        raise RuntimeError(
            "Legacy uploads have unregistered files. Drain the old upload recovery "
            "job before upgrading."
        )


def _create_layout(bind: Connection) -> None:
    columns = {column["name"] for column in inspect(bind).get_columns(resume.name)}
    additions = (
        Column(
            "revision", INTEGER(unsigned=True), nullable=False, server_default=text("0")
        ),
        Column("confirmed_at", DATETIME(fsp=3)),
        Column("profile_parse_task_id", BIGINT()),
    )
    for column in additions:
        if column.name not in columns:
            op.add_column(resume.name, column)
    for table in _NEW_TABLES:
        inspector = inspect(bind)
        if not inspector.has_table(table.name):
            op.execute(CreateTable(table))
        indexes = {index["name"] for index in inspector.get_indexes(table.name)}
        for index in sorted(table.indexes, key=lambda value: value.name):
            if index.name not in indexes:
                op.execute(CreateIndex(index))


def _batches(bind: Connection, statement, id_column) -> Iterator:
    previous = 0
    while True:
        rows = (
            bind.execute(
                statement.where(id_column > previous).order_by(id_column).limit(100)
            )
            .mappings()
            .all()
        )
        if not rows:
            return
        yield from rows
        previous = rows[-1][id_column]


def _backfill_profiles(bind: Connection, settings: Settings) -> None:
    document = resume.c
    archive = resume_archive.c
    version = resume_archive_version.c
    active_version = func.coalesce(
        archive.confirmed_version_id, archive.draft_version_id
    )
    active_document = resume_archive.join(
        resume, archive.resume_id == document.id
    ).outerjoin(
        resume_archive_version,
        (version.id == active_version) & (version.resume_id == document.id),
    )
    active = (
        select(
            document.id,
            document.status,
            archive.revision,
            archive.draft_version_id,
            archive.confirmed_version_id,
            active_version.label("active_version_id"),
            version.id.label("found_version_id"),
            version.parse_task_id,
            version.confirmed_at,
        )
        .select_from(active_document)
        .where(document.is_deleted == 0)
    )
    projection = None
    for row in _batches(bind, active, document.id):
        confirmed_id = row["confirmed_version_id"]
        if row["active_version_id"] != row["found_version_id"] or (
            confirmed_id is not None and row["confirmed_at"] is None
        ):
            raise RuntimeError(
                f"Résumé {row['id']} has an invalid active archive pointer."
            )
        if not confirmed_id and row["draft_version_id"]:
            if projection is None:
                from app.dao.resume import ResumeDAO
                from app.services.resume.archive import ArchiveService

                projection = ArchiveService(bind.engine, settings)
                dao = ResumeDAO(bind)
            profile = _read_profile(bind, projection.crypto, row["draft_version_id"])
            projection._project(dao, row["id"], None, profile)
        values = {
            "revision": row["revision"],
            "confirmed_at": row["confirmed_at"] if confirmed_id else None,
            "profile_parse_task_id": row["parse_task_id"],
        }
        if confirmed_id and row["status"] == ResumeStatus.REVIEW:
            values["status"] = ResumeStatus.PARSED
        bind.execute(
            update(resume)
            .where(document.id == row["id"])
            .values(updated_at=document.updated_at, **values)
        )

    basic = resume_basic.c
    has_name = (
        select(basic.id)
        .where(
            basic.resume_id == document.id,
            basic.is_deleted == 0,
            func.length(func.trim(basic.name)) > 0,
        )
        .exists()
    )
    has_archive_version = (
        select(archive.resume_id)
        .where(archive.resume_id == document.id, active_version.is_not(None))
        .exists()
    )
    bind.execute(
        update(resume)
        .where(
            document.is_deleted == 0,
            document.confirmed_at.is_(None),
            document.status == ResumeStatus.PARSED,
            has_name,
            ~has_archive_version,
        )
        .values(confirmed_at=document.updated_at, updated_at=document.updated_at)
    )


def _read_profile(
    bind: Connection, crypto: ResumeCrypto, version_id: int
) -> ResumeProfile:
    version = resume_archive_version.c
    ciphertext = bind.scalar(
        select(version.profile_cipher).where(version.id == version_id)
    )
    return ResumeProfile.model_validate_json(crypto.decrypt(ciphertext, b"profile:"))


def _backfill_parse_contacts(bind: Connection, crypto: ResumeCrypto) -> None:
    snapshot = resume_parse_snapshot.c
    task = resume_parse_task.c
    version = resume_archive_version.c
    parser_version = (
        select(version.id)
        .where(
            version.parse_task_id == task.id,
            version.resume_id == task.resume_id,
            version.source == "parser",
        )
        .order_by(version.version_no, version.id)
        .limit(1)
        .correlate(resume_parse_task)
        .scalar_subquery()
    )
    missing = (
        func.coalesce(
            func.json_contains_path(snapshot.parsed_json, "one", "$.contacts_cipher"), 0
        )
        == 0
    )
    records = (
        select(snapshot.id, parser_version.label("parser_version_id"))
        .select_from(
            resume_parse_snapshot.join(
                resume_parse_task, task.id == snapshot.parse_task_id
            )
        )
        .where(snapshot.is_deleted == 0, missing, parser_version.is_not(None))
    )
    for row in _batches(bind, records, snapshot.id):
        contacts = _read_profile(bind, crypto, row["parser_version_id"]).contacts
        if contacts:
            cipher = crypto.encrypt_profile(ResumeProfile(contacts=contacts)).decode(
                "ascii"
            )
            bind.execute(
                update(resume_parse_snapshot)
                .where(snapshot.id == row["id"])
                .values(
                    parsed_json=func.json_set(
                        func.coalesce(snapshot.parsed_json, func.json_object()),
                        "$.contacts_cipher",
                        cipher,
                    ),
                    updated_at=snapshot.updated_at,
                )
            )


def _copy_rows(bind: Connection, target, names, source) -> None:
    bind.execute(
        insert(target)
        .from_select(names, source)
        .on_duplicate_key_update(id=target.c.id)
    )


def _copy_system_workflows(bind: Connection) -> None:
    job = resume_export.c
    item = resume_export_item.c
    version = resume_archive_version.c
    frozen_items = resume_export_item.join(
        resume_export, item.export_id == job.id
    ).outerjoin(
        resume_archive_version,
        (item.version_id == version.id)
        & (item.resume_id == version.resume_id)
        & (version.confirmed_at.is_not(None)),
    )
    if bind.scalar(
        select(item.id)
        .select_from(frozen_items)
        .where(job.kind == "xlsx", version.id.is_(None))
        .limit(1)
    ):
        raise RuntimeError("An old XLSX export has no confirmed profile to preserve.")
    header = tuple(job)
    _copy_rows(
        bind,
        sys_export,
        ("domain", *(column.name for column in header)),
        select(literal(_RESUME_DOMAIN), *header),
    )
    _copy_rows(
        bind,
        sys_export_item,
        (
            "id",
            "export_id",
            "ordinal",
            "subject_id",
            "payload_cipher",
            "file_id",
            "file_name",
        ),
        select(
            item.id,
            item.export_id,
            item.ordinal,
            item.resume_id,
            case((job.kind == "xlsx", version.profile_cipher)),
            item.file_id,
            item.file_name,
        ).select_from(frozen_items),
    )
    log = resume_operation_log.c
    _copy_rows(
        bind,
        sys_operation_log,
        ("id", "domain", "subject_id", "action", "reason", "created_by", "created_at"),
        select(
            log.id,
            literal(_RESUME_DOMAIN),
            log.resume_id,
            log.action,
            log.reason,
            log.created_by,
            log.created_at,
        ),
    )


def _backfill_batch_sizes(bind: Connection) -> None:
    document = resume.c
    item = resume_ingest_item.c
    batch = resume_ingest_batch.c
    file_count = (
        select(batch.file_count)
        .select_from(
            resume_ingest_item.join(resume_ingest_batch, item.batch_id == batch.id)
        )
        .where(
            item.resume_id == document.id,
            document.source_key
            == func.concat("upload:", batch.batch_key, ":", item.ordinal),
        )
        .limit(1)
        .correlate(resume)
        .scalar_subquery()
    )
    bind.execute(
        update(resume)
        .where(
            document.source_key.startswith("upload:"),
            func.coalesce(
                func.json_contains_path(
                    document.credentials, "one", "$.batchFileCount"
                ),
                0,
            )
            == 0,
            file_count.is_not(None),
        )
        .values(
            credentials=func.json_set(
                func.coalesce(document.credentials, func.json_object()),
                "$.batchFileCount",
                file_count,
            ),
            updated_at=document.updated_at,
        )
    )


def _copy_mapping_workflow(bind: Connection) -> None:
    review = resume_mapping_review.c
    review_fields = tuple(review)
    _copy_rows(
        bind,
        kb_mapping_review,
        ("subject_type", *(column.name for column in review_fields)),
        select(literal(_RESUME_DOMAIN), *review_fields),
    )

    item = resume_mapping_occurrence.c
    document = resume.c
    archive = resume_archive.c
    active = case(
        (
            (
                item.version_id
                == func.coalesce(archive.confirmed_version_id, archive.draft_version_id)
            )
            & (document.is_deleted == 0)
            & (document.status != ResumeStatus.INVALID),
            True,
        ),
        else_=False,
    )
    fields = tuple(
        column for column in item if column.name not in {"resume_id", "version_id"}
    )
    _copy_rows(
        bind,
        kb_mapping_occurrence,
        (
            "subject_type",
            "subject_id",
            "is_active",
            *(column.name for column in fields),
        ),
        select(literal(_RESUME_DOMAIN), item.resume_id, active, *fields).select_from(
            resume_mapping_occurrence.outerjoin(
                resume, item.resume_id == document.id
            ).outerjoin(resume_archive, item.resume_id == archive.resume_id)
        ),
    )


def downgrade() -> None:
    raise RuntimeError(
        "Historical résumé versions can only be recovered from a pre-migration backup."
    )
