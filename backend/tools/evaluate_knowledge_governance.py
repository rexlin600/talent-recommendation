"""Evaluate actual governance decisions against separately labelled blinded cases.

Without a label file, accuracy fields remain null. Only aggregates leave this process.
"""

import argparse
import json
from collections import Counter, defaultdict
from pathlib import Path
from typing import Literal

from pydantic import BaseModel, ConfigDict, Field
from sqlalchemy import text

from app.core.config import Settings
from app.core.database.engine import database_engine


class Label(BaseModel):
    model_config = ConfigDict(extra="forbid", strict=True)
    case_key: str = Field(pattern="^[a-f0-9]{64}$")
    input_hash: str = Field(pattern="^[a-f0-9]{64}$")
    split: Literal["calibration", "holdout"]
    action: Literal[
        "BIND",
        "IGNORE",
        "APPROVE",
        "MERGE_ALIAS",
        "CREATE",
        "BIND_SCOPED",
        "ADD_RELATION",
        "RECLASSIFY",
        "REJECT",
        "DEFER",
        "ESCALATE",
    ]
    target_reference: str | None = None
    kind: str | None = None
    source_reference: str | None = None
    semantic_relation: str | None = None
    proposed_name: str | None = None


def labels(path):
    result = {}
    pools = {}
    if path:
        for i, row in enumerate(Path(path).read_text().splitlines(), 1):
            if not row.strip():
                continue
            try:
                item = Label.model_validate_json(row)
            except ValueError:
                raise ValueError(f"标注文件第 {i} 行格式或字段不符合约定") from None
            k = (item.case_key, item.input_hash)
            if k in result or pools.setdefault(item.case_key, item.split) != item.split:
                raise ValueError("标注重复或问题跨集合")
            if (
                item.action in ("BIND", "MERGE_ALIAS", "BIND_SCOPED", "ADD_RELATION")
                and not item.target_reference
            ):
                raise ValueError("缺少预期目标引用")
            if item.action == "ADD_RELATION" and (
                not item.source_reference or not item.semantic_relation
            ):
                raise ValueError("缺少关系判定")
            if item.action == "RECLASSIFY" and not item.kind:
                raise ValueError("缺少目标类型")
            if item.action == "CREATE" and not item.proposed_name:
                raise ValueError("缺少标准名称")
            result[k] = item
    return result


def report(c, truth):
    # Labels refer to a concrete active location and its source fingerprint.
    # Report precision only when an independent holdout actually exists.
    data = c.execute(
        text("""
        SELECT SHA2(CONCAT_WS('/',subject_type,subject_id,path),256) as case_key,
               source_hash,catalog,term_key,status,reference,auto_revision
        FROM audit_kb_mapping_occurrence
        WHERE is_active=1 AND review_id IS NULL AND path NOT LIKE 'mention.%'
    """)
    ).mappings()
    stats = Counter()
    seen = set()
    terms = defaultdict(set)
    splits = {}
    for r in data:
        k = r["case_key"], r["source_hash"]
        word = r["catalog"], r["term_key"]
        stats[r["status"]] += 1
        terms[word].add(r["status"])
        if r["auto_revision"] is not None:
            stats["automatic"] += 1
        if label := truth.get(k):
            seen.add(k)
            if splits.setdefault(word, label.split) != label.split:
                raise ValueError("同目录同原词跨训练与验收集合")
            if label.split == "holdout" and r["auto_revision"] is not None:
                stats["checked"] += 1
                expected = "ignored" if label.action == "IGNORE" else "mapped"
                if expected == "mapped" and not label.target_reference:
                    raise ValueError("审核归一结果需要独立目标编码")
                stats["correct"] += int(
                    r["status"] == expected and r["reference"] == label.target_reference
                )
    if len(seen) != len(truth):
        raise ValueError("存在已变更的业务记录，请重新核对")
    return {
        "results": stats,
        "terms": len(terms),
        "completed_terms": sum(v <= {"mapped", "ignored"} for v in terms.values()),
        "precision": stats["correct"] / stats["checked"] if stats["checked"] else None,
    }


def replay_bound_jobs(c):
    """Hide existing references and measure agreement, independently of labelled precision."""
    from app.common.facets import FACETS
    from app.common.util.resume_text_util import resume_lookup_key
    from app.services.knowledge.vocabulary import CatalogIndex

    rows = (
        c.execute(
            text("""
        SELECT t.id, t.catalog, t.facet_code, t.label, r.use_gate,
               COALESCE(t.concept_ref,t.concept_code) AS expected,
               (SELECT e.quote FROM job_portrait_requirement_evidence e
                WHERE e.requirement_id=r.id AND e.is_deleted=0 ORDER BY e.sort_order LIMIT 1) AS quote
        FROM job_portrait p
        JOIN job_portrait_requirement r ON r.job_profile_id=p.id AND r.portrait_token=p.change_token
        JOIN job_portrait_requirement_term t ON t.requirement_id=r.id
        WHERE p.state=3 AND p.is_deleted=0 AND r.enabled=1 AND r.is_deleted=0 AND t.is_deleted=0
          AND t.catalog IN ('skill','function','industry','position')
          AND COALESCE(t.concept_ref,t.concept_code) IS NOT NULL
          AND NOT EXISTS (
              SELECT 1 FROM audit_kb_mapping_occurrence o
              WHERE o.job_requirement_term_id=t.id AND o.auto_revision IS NOT NULL
          )
    """)
        )
        .mappings()
        .all()
    )
    indexes = {cat: CatalogIndex(c, cat) for cat in {r["catalog"] for r in rows}}
    result = {}
    for r in rows:
        cat = r["catalog"]
        counts = result.setdefault(cat, Counter(rows=0, agree=0, disagree=0, abstain=0))
        counts["rows"] += 1
        facet = FACETS.get(r["facet_code"])
        q = [facet.qualifier] if facet and facet.qualifier else []
        refs, _, blocked = indexes[cat].retrieve(cat, resume_lookup_key(r["label"]), q)
        if blocked or len(refs) != 1:
            counts["abstain"] += 1
        elif refs[0] == str(r["expected"]):
            counts["agree"] += 1
        else:
            counts["disagree"] += 1
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--labels", type=Path)
    parser.add_argument(
        "--existing-jobs",
        action="store_true",
        help="Replay rules against pre-existing job references, excluding automatic decisions.",
    )
    args = parser.parse_args()
    s = Settings()
    if s.require_database_url().host not in ("127.0.0.1", "localhost", "::1"):
        parser.error("仅限本地库")
    truth = labels(args.labels)
    with database_engine(s).connect() as c:
        c.exec_driver_sql("START TRANSACTION WITH CONSISTENT SNAPSHOT, READ ONLY")
        result = report(c, truth)
        if args.existing_jobs:
            result["existing_job_agreement"] = replay_bound_jobs(c)
        print(json.dumps(result, ensure_ascii=False))


if __name__ == "__main__":
    main()
