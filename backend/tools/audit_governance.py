"""Local before/after measurements. No business rows or identifiers in output."""

import argparse
import hashlib
import json
from collections import Counter
from urllib.parse import urlsplit

from sqlalchemy import func, inspect, select, text

from app.cli.object_storage_cli import ObjectStore
from app.common.util.file_util import original_key
from app.core.config import Settings
from app.core.database.engine import database_engine
from app.dao.knowledge.catalog import (
    active_terms,
    catalog_table,
    current_lexicon_version,
)
from app.models.knowledge import CATALOGS

CHECKS = {
    "skills": """SELECT s.resume_id,s.sort_no,s.skill_type,s.skill_name,s.proficiency_code,s.source_proficiency_code,
             s.years_of_experience,s.last_used_date FROM resume_skill s JOIN resume r ON r.id=s.resume_id
             WHERE r.is_deleted=0 AND s.is_deleted=0 ORDER BY 1,2,3,4,5,6,7,8""",
    "job_conditions": """SELECT p.job_id,r.enabled,r.use_gate,r.use_rank,r.use_recall,r.experience_group,
             r.group_operator,r.same_experience,r.adjustment,t.kind,t.label,t.min_value,t.max_value,t.unit,
             t.min_proficiency_code,t.recency_months FROM job_portrait p JOIN job_portrait_requirement r
             ON r.job_profile_id=p.id AND r.portrait_token=p.change_token JOIN job_portrait_requirement_term t
             ON t.requirement_id=r.id WHERE p.state=3 AND p.is_deleted=0 AND r.is_deleted=0 AND t.is_deleted=0
             ORDER BY p.job_id,r.sort_order,t.sort_order""",
    "human": "SELECT id,request_hash,action,result FROM audit_kb_mapping_review ORDER BY id",
    "source": "SELECT r.id,r.status,a.confirmed_at,a.revision,a.manual_profile_protection FROM resume r JOIN resume_archive_state a ON r.id=a.resume_id WHERE r.is_deleted=0 ORDER BY r.id",
    "owners": "SELECT id,state FROM talent WHERE is_deleted=0 ORDER BY id",
    "jobs": "SELECT id,facts_token FROM job WHERE is_deleted=0 ORDER BY id",
    "pending": "SELECT subject_type,subject_id,catalog,path,term_key,source_hash FROM audit_kb_mapping_occurrence WHERE is_active=1 AND path NOT LIKE 'mention.%' AND status='pending' ORDER BY 1,2,3,4",
}


def report(c):
    out = {}
    for name, sql in CHECKS.items():
        h = hashlib.sha256()
        n = 0
        for row in c.execute(text(sql)):
            h.update(
                json.dumps(list(row), default=str, ensure_ascii=False).encode() + b"\n"
            )
            n += 1
        out[name] = {"count": n, "digest": h.hexdigest()}
    out["catalog"] = {}
    for catalog in CATALOGS:
        _, kb, _ = catalog_table(catalog)
        out["catalog"][catalog] = {
            "enabled": c.scalar(
                select(func.count()).select_from(kb).where(*active_terms(kb))
            )
        }
    for k, n, unique in c.execute(
        text("""SELECT catalog,count(*),count(distinct term_key)
        FROM audit_kb_mapping_occurrence WHERE status='pending' AND is_active=1 AND path NOT LIKE 'mention.%' GROUP BY catalog""")
    ):
        out["catalog"][k].update(pending=n, terms=unique)
    for name, clause in (("results", "NOT LIKE"), ("mentions", "LIKE")):
        out[name] = {
            s: n
            for s, n in c.execute(
                text(
                    "SELECT status, count(*) FROM audit_kb_mapping_occurrence "
                    f"WHERE is_active AND path {clause} 'mention.%' GROUP BY status"
                )
            )
        }
    # Pre-migration audits run before the catalog revision columns exist.
    if any(
        col["name"] == "catalog_revision" for col in inspect(c).get_columns("kb_skill")
    ):
        out["version"] = current_lexicon_version(c)
    return out


def originals(engine, settings):
    """Compare stored bytes to intake checksums, with no document output or disk copy."""
    if settings.object_store_provider != "s3" or urlsplit(
        settings.object_store_endpoint or ""
    ).hostname not in {"localhost", "127.0.0.1", "::1"}:
        raise SystemExit("local MinIO only")
    store = ObjectStore(settings)
    results = {}
    for table in ("resume", "job"):
        with engine.connect() as c:
            rows = c.execute(
                text(
                    f"SELECT file_id, sha256, size_bytes FROM {table} WHERE is_deleted=0"
                )
            ).all()
        counts = Counter(rows=len(rows), verified=0, mismatch=0, missing=0, no_file=0)
        for ref, expected, length in rows:
            if not ref:
                counts["no_file"] += 1
                continue
            path = (
                original_key(ref, settings.resume_object_prefix)
                if table == "resume"
                else ref
            )
            h = hashlib.sha256()
            size = 0
            try:
                with store.open(path) as body:
                    while chunk := body.read(65536):
                        h.update(chunk)
                        size += len(chunk)
            except FileNotFoundError:
                counts["missing"] += 1
                continue
            counts[
                "verified"
                if h.hexdigest() == expected and size == length
                else "mismatch"
            ] += 1
        results[table] = dict(counts)
    return results


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--originals",
        action="store_true",
        help="Verify local MinIO originals against their intake hashes.",
    )
    parser.add_argument(
        "--check-bindings",
        action="store_true",
        help="Before migration compare the old spelling index with the enabled catalogs.",
    )
    args = parser.parse_args()
    s = Settings()
    if s.require_database_url().host not in {"localhost", "127.0.0.1", "::1"}:
        raise SystemExit("local MySQL only")
    engine = database_engine(s)
    with engine.connect() as c:
        c.exec_driver_sql("START TRANSACTION WITH CONSISTENT SNAPSHOT, READ ONLY")
        results = report(c)
        if args.check_bindings:
            from app.common.util.resume_text_util import resume_lookup_key
            from app.services.knowledge.vocabulary import catalog_rows

            old = set(
                c.execute(
                    text(
                        "select catalog,term_key,target_reference from kb_term_binding where state=1"
                    )
                )
            )
            new = {
                (cat, resume_lookup_key(name), ref)
                for cat in CATALOGS
                for ref, label, aliases, _ in catalog_rows(c, cat)
                for name in (label, *aliases)
                if name and isinstance(name, str)
            }
            if old - new:
                raise SystemExit(
                    f"{len(old - new)} bindings have no matching catalog name or alias. Stop migration."
                )
            results["bindings"] = {
                "existing": len(old),
                "catalog": len(new),
                "uncovered": len(old - new),
            }
    if args.originals:
        results["originals"] = originals(engine, s)
    print(json.dumps(results, ensure_ascii=False, sort_keys=True))
