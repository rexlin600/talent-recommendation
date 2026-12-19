"""Read-only inventory by default. Explicit, version-bound batches use existing actions."""

import argparse
import json
from collections import Counter, defaultdict
from hashlib import sha256

from sqlalchemy import text

from app.common.util.resume_platform_work import platform_descriptions
from app.core.config import Settings
from app.core.database.engine import database_engine
from app.schemas.resume.request import ResumeAction
from app.schemas.talent.profile import RebuildPortrait
from app.services.resume.archive import ArchiveService
from app.services.talent.profile.assistance import ProfileAssistanceService
from app.services.talent.profile.labels import LABEL_VERSION
from app.services.talent.profile.service import rebuild_profile
from app.services.talent.profile.worker import ProfileWorker

# One row per current work record. Use the adopted snapshot, never MAX(attempt).
_QUERY = """
SELECT r.id AS resume_id, r.status, r.file_id, a.revision, a.profile_parse_task_id AS snapshot_id,
       a.confirmed_at, a.manual_profile_protection IS NOT NULL AS guarded,
       a.backfill_review_task_id AS review, t.id AS talent_id, t.version AS talent_version,
       t.resume_primary_id, t.state AS talent_state,
       (t.retention_until IS NULL OR t.retention_until >= CURRENT_DATE) AS retained,
       p.profile_version, p.state AS portrait_state, p.published_resume_revision,
       p.published_resume_id, JSON_EXTRACT(p.build_meta,'$.labels') AS labels,
       w.id AS work_id, w.company_name, w.position_title, w.start_date, w.end_date,
       w.is_ongoing, (COALESCE(CHAR_LENGTH(TRIM(w.responsibilities)),0)
                   + COALESCE(CHAR_LENGTH(TRIM(w.work_content)),0)
                   + COALESCE(CHAR_LENGTH(TRIM(w.work_achievements)),0)) AS body_size
FROM resume r
LEFT JOIN resume_archive_state a ON a.resume_id=r.id
LEFT JOIN talent_resume b ON b.resume_id=r.id AND b.is_deleted=0
LEFT JOIN talent t ON t.id=b.talent_id AND t.is_deleted=0
LEFT JOIN talent_portrait p ON p.talent_id=t.id AND p.is_deleted=0
LEFT JOIN resume_work_experience w ON w.resume_id=r.id AND w.is_deleted=0
WHERE r.is_deleted=0 AND (:rid IS NULL OR r.id=:rid)
ORDER BY r.id,w.sort_no,w.id
"""
_SOURCE = """
SELECT s.raw_text, JSON_EXTRACT(s.parsed_json,'$.warnings') AS warnings,
       JSON_EXTRACT(s.parsed_json,'$.source_text_truncated') AS truncated
FROM parse_snapshot s
WHERE s.id=:snapshot_id AND s.batch_type=1 AND s.instance_id=:resume_id
  AND s.status=3 AND s.has_result=1 AND s.is_deleted=0
"""


def _json(value):
    return json.loads(value) if isinstance(value, str) else value


def classify(row, work, snapshot):
    if row["status"] != 3 or not row["confirmed_at"]:
        return "not_confirmed"
    if not row["talent_id"] or row["resume_id"] != row["resume_primary_id"]:
        return "not_primary"
    if row["talent_state"] != 1 or not row["retained"]:
        return "inactive"
    if row["guarded"] or row["review"]:
        return "protected"
    if (
        row["portrait_state"] != 2
        or row["published_resume_id"] != row["resume_id"]
        or row["revision"] != row["published_resume_revision"]
    ):
        return "stale"
    labels = _json(row["labels"]) or {}
    if any(w["body_size"] == 0 for w in work):
        if (
            not snapshot
            or not snapshot["raw_text"]
            or _json(snapshot["truncated"])
            or any(
                "多人" in warning or "非简历" in warning
                for warning in (_json(snapshot["warnings"]) or [])
            )
        ):
            return "inspect"
        found = platform_descriptions(snapshot["raw_text"], work)
        if row["file_id"] and any(work[i]["body_size"] == 0 for i in found):
            return "retry"
        return "inspect"
    current = labels.get("version") == LABEL_VERSION
    if current or (
        LABEL_VERSION == "experience-labels-4"
        and labels.get("version") == "experience-labels-3"
    ):
        partial = [
            run
            for run in labels.get("tasks", {}).values()
            if run.get("status") == "partial"
        ]
        if not partial:
            return "current" if current else "rebuild"
        if labels.get("prompt") and all(run.get("missing") for run in partial):
            return "repair"
    return "rebuild"


def inventory(conn, rid=None):
    records = defaultdict(list)
    for row in conn.execute(text(_QUERY), {"rid": rid}).mappings():
        records[row["resume_id"]].append(row)
    for key, rows in records.items():
        row = rows[0]
        work = [item for item in rows if item["work_id"]]
        empty = sum(item["body_size"] == 0 for item in work)
        source = None
        if (
            empty
            and row["status"] == 3
            and row["resume_primary_id"] == key
            and row["talent_state"] == 1
            and row["retained"]
            and not row["guarded"]
            and not row["review"]
        ):
            source = conn.execute(text(_SOURCE), dict(row)).mappings().first()
        action = (
            classify(row, work, source)
            if len({r["talent_id"] for r in rows}) == 1
            else "inspect"
        )
        result = {"action": action, "empty": empty, "rows": len(work)}
        if rid is not None:
            if action == "repair":
                result["missing"] = {
                    k: len(v["missing"])
                    for k, v in _json(row["labels"])["tasks"].items()
                    if v.get("missing")
                }
            result.update(
                {
                    field: row[field]
                    for field in (
                        "resume_id",
                        "talent_id",
                        "revision",
                        "talent_version",
                        "profile_version",
                        "snapshot_id",
                    )
                }
            )
        yield result


def plan(engine, ids):
    with engine.connect() as conn:
        conn.exec_driver_sql("START TRANSACTION READ ONLY")
        try:
            if not ids:
                counts, totals = Counter(), Counter()
                for record in inventory(conn):
                    counts[record["action"]] += 1
                    totals.update(
                        resumes=1,
                        work=record["rows"],
                        empty=record["empty"],
                        with_empty=int(bool(record["empty"])),
                    )
                return {"counts": dict(counts), "totals": dict(totals)}
            items = [item for rid in ids for item in inventory(conn, rid)]
            digest = sha256(
                json.dumps([LABEL_VERSION, items], sort_keys=True).encode()
            ).hexdigest()
            return {"items": items, "token": digest}
        finally:
            conn.rollback()


def enqueue(engine, settings, item, actor):
    why = f"画像标签升级 {LABEL_VERSION}，已核对存量清单与修订号"
    if item["action"] == "retry":
        ArchiveService(engine, settings, actor).retry(
            str(item["resume_id"]),
            ResumeAction(expected_revision=item["revision"], reason=why),
        )
    elif item["action"] == "rebuild":
        rebuild_profile(
            engine,
            item["talent_id"],
            RebuildPortrait(
                expected_talent_version=item["talent_version"],
                expected_profile_version=item["profile_version"],
                reason=why,
            ),
            actor,
        )
    else:
        raise ValueError("Ineligible action")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--resume-id", type=int, action="append", default=[])
    parser.add_argument("--apply", choices=("rebuild", "retry", "repair"))
    parser.add_argument("--token")
    parser.add_argument("--actor")
    args = parser.parse_args()
    ids = sorted(set(args.resume_id))
    if len(ids) > 20 or any(i <= 0 for i in ids):
        parser.error("每批至多 20 个正整数简历 ID")
    if args.apply and not (ids and args.token and args.actor and args.actor.strip()):
        parser.error("提交需指定简历、预览令牌和操作人")
    settings = Settings()
    engine = database_engine(settings)
    try:
        report = plan(engine, ids)
        if not args.apply:
            print(json.dumps(report, ensure_ascii=False, sort_keys=True))
            return
        if (
            args.token != report["token"]
            or len(ids) != len(report["items"])
            or any(item["action"] != args.apply for item in report["items"])
        ):
            parser.error("清单、版本或动作不一致，请重新盘点")
        if args.apply == "repair":
            worker = ProfileWorker(
                engine, args.actor, assistance=ProfileAssistanceService(settings)
            )
            if not worker.label_prompt or not settings.dashscope_api_key:
                parser.error("当前环境未配置专项标签模型，未提交补抽")
            incomplete = False
            for item in report["items"]:
                result = worker.repair_labels(
                    item["talent_id"], item["profile_version"]
                )
                pending = {
                    k: len(v["missing"])
                    for k, v in result.get("tasks", {}).items()
                    if v.get("missing")
                }
                print(
                    json.dumps(
                        {"resume_id": item["resume_id"], **result}, ensure_ascii=False
                    ),
                    flush=True,
                )
                if pending or result["status"] not in ("published", "current"):
                    incomplete = True
            if incomplete:
                raise SystemExit(1)
            return
        for item in report["items"]:
            enqueue(engine, settings, item, args.actor)
            print(
                json.dumps({"resume_id": item["resume_id"], "queued": item["action"]}),
                flush=True,
            )
    finally:
        engine.dispose()


if __name__ == "__main__":
    main()
