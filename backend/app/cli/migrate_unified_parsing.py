"""Offline cutover helpers for the unified parsing tables.

Stop intake and both workers first. Apply the archive-state migration first.
Run create_unified_parse_tables outside migration DML; run migrate_parse_data
within the wider cutover's transaction. Keep the four old sources in the
pre-cutover backup. The verified rename preserves those originals, including tombstones.
"""

from argparse import ArgumentParser
from hashlib import file_digest
from pathlib import Path

from sqlalchemy import inspect

from app.common.constants.validation_constants import MAX_SIGNED_ID

_LEGACY = {
    "resume_parse_task",
    "resume_parse_snapshot",
    "job_parse_task",
    "job_parse_snapshot",
}
_TARGET = {"parse_task", "parse_snapshot"}
_AUDIT = "created_by,created_at,updated_by,updated_at,is_deleted"


def create_unified_parse_tables(connection, ddl=None):
    """Execute the canonical commented DDL, not lossy ORM-generated DDL."""
    have = set(inspect(connection).get_table_names())
    if not _LEGACY <= have:
        raise ValueError("Expected all four old parse sources before creation.")
    if _TARGET <= have:
        return
    if _TARGET & have:
        raise ValueError(
            "Only one unified parse table exists; restore the target schema first."
        )
    if ddl is None:
        ddl = Path(__file__).resolve().parents[3] / "docs/schema/6. common.sql"
    sql = Path(ddl).read_text().split("CREATE TABLE parse_task (", 1)[1]
    definitions = ("CREATE TABLE parse_task (" + sql).split(";")
    for definition in definitions[:2]:
        connection.exec_driver_sql(definition)


def _safe_offset(connection, legacy_target, legacy_source):
    maximum = connection.exec_driver_sql(
        f"SELECT COALESCE(MAX(id),0) FROM {legacy_target}"
    ).scalar_one()
    highest = connection.exec_driver_sql(
        f"SELECT COALESCE(MAX(id),0) FROM {legacy_source}"
    ).scalar_one()
    if maximum < 0 or highest > MAX_SIGNED_ID - maximum:
        raise ValueError(
            "Legacy parse identifiers cannot fit the unified BIGINT namespace."
        )
    return maximum


def _require_empty(connection):
    for name in _TARGET:
        if connection.exec_driver_sql(
            f"SELECT EXISTS(SELECT 1 FROM {name})"
        ).scalar_one():
            raise ValueError(
                f"Migration target {name} must be empty; no repeat write attempted."
            )


def _validate_history(connection):
    bad = connection.exec_driver_sql("""SELECT COUNT(*)
      FROM resume_parse_snapshot AS s LEFT JOIN resume_parse_task AS t ON t.id=s.parse_task_id
      WHERE s.is_deleted=0 AND t.id IS NULL""").scalar_one()
    if bad:
        raise ValueError(
            f"{bad} active résumé results have no parse attempt; resolve orphans first."
        )
    bad = connection.exec_driver_sql("""SELECT COUNT(*)
      FROM resume_parse_task AS t LEFT JOIN resume AS r ON r.id=t.resume_id WHERE r.id IS NULL""").scalar_one()
    if bad:
        raise ValueError(
            f"{bad} résumé attempts have no source résumé; resolve orphans first."
        )
    bad = connection.exec_driver_sql("""SELECT COUNT(*)
      FROM job_parse_snapshot AS s LEFT JOIN job_parse_task AS t ON t.id=s.parse_task_id WHERE t.id IS NULL""").scalar_one()
    if bad:
        raise ValueError(f"{bad} job attempts have no batch; resolve orphans first.")


def migrate_parse_data(connection):
    """Copy histories and remap only typed résumé references. Return audited counts."""
    have = set(inspect(connection).get_table_names())
    if not _LEGACY | _TARGET | {"resume_archive_state"} <= have:
        raise ValueError(
            "The legacy sources, unified tables and resume_archive_state must coexist."
        )
    _require_empty(connection)
    _validate_history(connection)
    offset = _safe_offset(connection, "job_parse_snapshot", "resume_parse_task")
    batch_offset = _safe_offset(connection, "job_parse_task", "resume_parse_task")
    connection.exec_driver_sql(f"""INSERT INTO parse_task
      (id,batch_type,tenant_id,batch_key,batch_label,submitted_at,{_AUDIT})
      SELECT id,2,tenant_id,batch_key,batch_label,submitted_at,{_AUDIT} FROM job_parse_task""")
    job_fields = """parse_task_id,input_id,source_version,source_sequence,ingest_method,source_url,
       source_locator,source_updated_at,received_at,input_text,file_id,file_name,mime_type,
       file_extension,size_bytes,structured_content,sha256,attempt_no,status,parser_version,
       model_version,locked_by,lease_expire_at,started_at,finished_at,failure_code,failure_reason,
       raw_text,parsed_json,field_confidence,quality_status,quality_findings"""
    connection.exec_driver_sql(f"""INSERT INTO parse_snapshot
      (id,batch_type,instance_id,{job_fields},{_AUDIT})
      SELECT id,2,job_id,{job_fields},{_AUDIT} FROM job_parse_snapshot""")

    # Existing multi-file uploads encode their batch UUID in the immutable source key.
    # Row IDs use the earliest legacy attempt, not source key or document ID, for batch visibility.
    group_key = """CASE WHEN r.source_key REGEXP
      '^upload:[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}:[0-9]+$'
      THEN SUBSTRING_INDEX(r.source_key,':',2) ELSE CONCAT('resume:',r.id) END"""
    try:
        connection.exec_driver_sql("""CREATE TEMPORARY TABLE migration_parse_resume_map (
            old_attempt_id BIGINT PRIMARY KEY, new_attempt_id BIGINT NOT NULL UNIQUE,
            resume_id BIGINT NOT NULL, old_result_id BIGINT UNIQUE,
            group_key VARCHAR(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
            KEY idx_migration_parse_group (group_key)
          ) ENGINE=InnoDB""")
        connection.exec_driver_sql(f"""INSERT INTO migration_parse_resume_map
          SELECT t.id,{offset}+t.id,t.resume_id,s.id,{group_key}
          FROM resume_parse_task AS t JOIN resume AS r ON r.id=t.resume_id
          LEFT JOIN resume_parse_snapshot AS s ON s.parse_task_id=t.id AND s.is_deleted=0""")
        connection.exec_driver_sql("""CREATE TEMPORARY TABLE migration_parse_resume_batch (
          group_key VARCHAR(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin PRIMARY KEY,
          old_first_id BIGINT NOT NULL UNIQUE
        ) ENGINE=InnoDB""")
        connection.exec_driver_sql("""INSERT INTO migration_parse_resume_batch
          SELECT group_key, MIN(old_attempt_id) FROM migration_parse_resume_map GROUP BY group_key""")
        connection.exec_driver_sql(f"""INSERT INTO parse_task
          (id,batch_type,tenant_id,batch_key,batch_label,submitted_at,{_AUDIT})
          SELECT {batch_offset}+t.id,1,0,b.group_key,
            NULLIF(JSON_UNQUOTE(JSON_EXTRACT(r.credentials,'$.sourceLabel')),'null'),
            t.created_at,t.created_by,t.created_at,t.updated_by,t.updated_at,0
          FROM migration_parse_resume_batch b JOIN resume_parse_task t ON t.id=b.old_first_id
          JOIN resume r ON r.id=t.resume_id""")
        connection.exec_driver_sql(f"""INSERT INTO parse_snapshot
          (id,batch_type,parse_task_id,instance_id,input_id,ingest_method,
            source_url,received_at,file_id,file_name,mime_type,file_extension,size_bytes,sha256,
            attempt_no,status,parser_version,locked_by,lease_expire_at,retry_at,target_revision,
            started_at,finished_at,failure_code,failure_reason,raw_text,parsed_json,
            field_confidence,has_result,evidence_context_id,{_AUDIT})
          SELECT m.new_attempt_id,1,{batch_offset}+b.old_first_id,t.resume_id,t.resume_id,
            r.ingest_method,r.source_url,r.fetched_at,r.file_id,r.file_name,r.mime_type,
            r.file_extension,r.size_bytes,r.sha256,t.attempt_no,t.status,
            COALESCE(s.parser_version,t.parser_version),t.locked_by,t.lease_expire_at,t.retry_at,
            t.target_revision,t.started_at,t.finished_at,t.failure_code,t.failure_reason,
            s.raw_text,s.parsed_json,s.field_confidence,s.id IS NOT NULL,
            CASE WHEN JSON_TYPE(JSON_EXTRACT(s.parsed_json,'$.evidence_cipher'))='STRING' THEN t.id END,
            t.created_by,t.created_at,t.updated_by,t.updated_at,
            CASE WHEN t.is_deleted=t.id THEN m.new_attempt_id ELSE t.is_deleted END
          FROM migration_parse_resume_map m JOIN migration_parse_resume_batch b USING (group_key)
          JOIN resume_parse_task t ON t.id=m.old_attempt_id
          JOIN resume r ON r.id=t.resume_id LEFT JOIN resume_parse_snapshot s ON s.id=m.old_result_id""")
        _remap_references(connection, have)
        _initialize_counts(connection)
        return _count_migrated(connection)
    finally:
        connection.exec_driver_sql(
            "DROP TEMPORARY TABLE IF EXISTS migration_parse_resume_batch"
        )
        connection.exec_driver_sql(
            "DROP TEMPORARY TABLE IF EXISTS migration_parse_resume_map"
        )


def _remap_references(connection, have):
    for column in ("profile_parse_task_id", "backfill_review_task_id"):
        missing = connection.exec_driver_sql(f"""SELECT COUNT(*) FROM resume_archive_state r
          LEFT JOIN migration_parse_resume_map m ON m.old_attempt_id=r.{column}
          AND m.resume_id=r.resume_id WHERE r.{column} IS NOT NULL AND m.old_attempt_id IS NULL""").scalar_one()
        if missing:
            raise ValueError(f"{missing} unresolved archive references in {column}.")
        connection.exec_driver_sql(f"""UPDATE resume_archive_state r
          JOIN migration_parse_resume_map m ON m.old_attempt_id=r.{column} AND m.resume_id=r.resume_id
          SET r.{column}=m.new_attempt_id""")
    connection.exec_driver_sql("""UPDATE parse_snapshot s
      JOIN migration_parse_resume_map m
        ON JSON_UNQUOTE(JSON_EXTRACT(s.parsed_json,'$.backfill.previousProfileTaskId'))=CAST(m.old_attempt_id AS CHAR)
        AND m.resume_id=s.instance_id
      SET s.parsed_json=JSON_SET(s.parsed_json,'$.backfill.previousProfileTaskId',CAST(m.new_attempt_id AS CHAR)),
          s.updated_at=s.updated_at
      WHERE s.batch_type=1""")
    connection.exec_driver_sql("""UPDATE parse_snapshot s
      JOIN migration_parse_resume_map m
        ON JSON_UNQUOTE(JSON_EXTRACT(s.parsed_json,'$.previous_review_task_id'))=CAST(m.old_attempt_id AS CHAR)
        AND m.resume_id=s.instance_id
      SET s.parsed_json=JSON_SET(s.parsed_json,'$.previous_review_task_id',m.new_attempt_id),
          s.updated_at=s.updated_at
      WHERE s.batch_type=1""")
    if "talent_portrait_evidence" in have:
        connection.exec_driver_sql("""UPDATE talent_portrait_evidence e
          JOIN migration_parse_resume_map m ON e.parse_snapshot_id=m.old_result_id AND e.source_resume_id=m.resume_id
          SET e.parse_snapshot_id=m.new_attempt_id,e.updated_at=e.updated_at""")
    # The typed parse migration can run on either side of the audit-table rename.
    review_sources = have & {"kb_mapping_occurrence", "audit_kb_mapping_occurrence"}
    if len(review_sources) > 1:
        raise ValueError("Both old and new audit occurrence tables exist.")
    if review_sources:
        table = connection.dialect.identifier_preparer.quote_identifier(next(iter(review_sources)))
        connection.exec_driver_sql(f"""UPDATE {table} o
          JOIN migration_parse_resume_map m ON o.parse_task_id=m.old_attempt_id AND o.subject_id=m.resume_id
          SET o.parse_task_id=m.new_attempt_id WHERE o.subject_type='resume'""")


def _initialize_counts(connection):
    connection.exec_driver_sql("""UPDATE parse_task b LEFT JOIN (
          SELECT parse_task_id, COUNT(*) total, SUM(status=2) running,
                 SUM(status=3) succeeded, SUM(status=4) failed, SUM(status=5) cancelled
          FROM (
            SELECT parse_task_id,status,ROW_NUMBER() OVER(
              PARTITION BY parse_task_id,instance_id,input_id ORDER BY attempt_no DESC
            ) AS seq
            FROM parse_snapshot WHERE is_deleted=0
          ) newest WHERE seq=1 GROUP BY parse_task_id
        ) counts ON counts.parse_task_id=b.id
        SET b.total_count=COALESCE(total,0),b.running_count=COALESCE(running,0),
            b.succeeded_count=COALESCE(succeeded,0),b.failed_count=COALESCE(failed,0),
            b.cancelled_count=COALESCE(cancelled,0),b.updated_at=b.updated_at,
            b.batch_status=CASE
              WHEN total IS NULL OR total=total-running-succeeded-failed-cancelled THEN 1
              WHEN total>succeeded+failed+cancelled THEN 2
              WHEN succeeded=total THEN 3 WHEN failed=total THEN 4 WHEN cancelled=total THEN 6
              ELSE 5 END""")


def _count_migrated(connection):
    counts = {}
    for code, label in ((1, "resume"), (2, "job")):
        active_legacy = connection.exec_driver_sql(
            f"SELECT COUNT(*) FROM {label}_parse_{'task' if code == 1 else 'snapshot'}"
        ).scalar_one()
        actual = connection.exec_driver_sql(
            "SELECT COUNT(*) FROM parse_snapshot WHERE batch_type=%s", (code,)
        ).scalar_one()
        if active_legacy != actual:
            raise ValueError(
                f"{label} attempt count changed: {active_legacy} -> {actual}"
            )
        counts[label] = actual
    before = connection.exec_driver_sql(
        "SELECT COUNT(*) FROM resume_parse_snapshot WHERE is_deleted=0"
    ).scalar_one()
    after = connection.exec_driver_sql(
        "SELECT COUNT(*) FROM parse_snapshot WHERE batch_type=1 AND has_result=1"
    ).scalar_one()
    if before != after:
        raise ValueError(f"Active résumé result count changed: {before} -> {after}")
    return counts


def archive_legacy_parse_tables(connection, *, backup_verified=False):
    """Idempotent, offline atomic rename after verifying all copied rows."""
    names = {name: f"archive_20261209_{name}" for name in sorted(_LEGACY)}
    have = set(inspect(connection).get_table_names())
    archived = set(names.values())
    if not _TARGET <= have:
        raise ValueError("The unified parse tables are missing.")
    if archived <= have and not _LEGACY & have:
        return {"status": "already_archived"}
    if not (archived | _LEGACY) & have:
        return {"status": "already_cleaned"}
    if archived & have or not _LEGACY <= have:
        raise ValueError(
            "Partial archival state; inspect before attempting any changes."
        )
    if backup_verified is not True:
        raise ValueError("Verified rollback backup is required before archival.")
    counts = _count_migrated(connection)
    batch_totals = connection.exec_driver_sql("""SELECT
      (SELECT COUNT(*) FROM job_parse_task),
      (SELECT COUNT(*) FROM parse_task WHERE batch_type=2),
      (SELECT COUNT(*) FROM parse_task WHERE batch_type=1),
      (SELECT COUNT(DISTINCT parse_task_id) FROM parse_snapshot WHERE batch_type=1)
    """).one()
    if batch_totals[0] != batch_totals[1] or batch_totals[2] != batch_totals[3]:
        raise ValueError("Verified parse batch counts disagree.")
    connection.exec_driver_sql(
        "RENAME TABLE " + ", ".join(f"`{old}` TO `{new}`" for old, new in names.items())
    )
    return {"status": "archived", "copied_attempts": counts}


def _verified_backup(filename, expected):
    if not filename or not expected or len(expected) != 64:
        raise ValueError("--backup and --backup-sha256 are required for --apply")
    source = Path(filename)
    if not source.is_file() or not source.stat().st_size:
        raise ValueError("Rollback backup is missing or empty.")
    with source.open("rb") as handle:
        if file_digest(handle, "sha256").hexdigest() != expected.lower():
            raise ValueError("Rollback backup hash verification failed.")


def main():
    from app.core.config import Settings
    from app.core.database.engine import database_engine

    parser = ArgumentParser(description=__doc__)
    parser.add_argument(
        "--database", required=True, help="Exact configured local schema name"
    )
    parser.add_argument(
        "--apply", action="store_true", help="Migrate and archive; default is read-only"
    )
    parser.add_argument(
        "--archive-only",
        action="store_true",
        help="Finish rename after committed data migration",
    )
    parser.add_argument(
        "--backup", help="Verified rollback dump for all affected tables"
    )
    parser.add_argument("--backup-sha256")
    args = parser.parse_args()
    settings = Settings()
    url = settings.require_database_url()
    if (
        url.host not in ("127.0.0.1", "localhost", "::1")
        or url.database != args.database
    ):
        parser.error("Refusing a nonlocal or unexpected database.")
    if args.archive_only and not args.apply:
        parser.error("--archive-only requires --apply")
    engine = database_engine(settings)
    try:
        with engine.connect() as connection:
            have = set(inspect(connection).get_table_names())
            if not args.apply:
                print(
                    {
                        "legacy_present": sorted(_LEGACY & have),
                        "target_present": sorted(_TARGET & have),
                        "archive_state_present": "resume_archive_state" in have,
                    }
                )
                return
            _verified_backup(args.backup, args.backup_sha256)
            if not _LEGACY & have and _TARGET <= have:
                print(archive_legacy_parse_tables(connection, backup_verified=True))
                return
            if "resume_archive_state" not in have:
                parser.error(
                    "Apply the résumé archive-state migration before unified parsing."
                )
            if not args.archive_only:
                create_unified_parse_tables(connection)
                connection.commit()  # Canonical DDL already autocommitted in MySQL.
                with connection.begin():
                    print(migrate_parse_data(connection))
            print(archive_legacy_parse_tables(connection, backup_verified=True))
    finally:
        engine.dispose()


if __name__ == "__main__":
    main()
