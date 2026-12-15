"""Read-only, text-only replay of successful résumé attempts, without models.

Run from backend with python -m tools.audit_resume_mapping_cost. Only aggregate
counts leave the process. No task enqueue, raw text, field values, references
or source hashes are emitted. A schema character delta is not token savings.
"""

import json
import re
from collections import Counter, defaultdict
from hashlib import sha256
from time import perf_counter

from pydantic import ValidationError
from sqlalchemy import select

from app.common.enums.resume_enums import ParseStatus
from app.common.util.resume_file_util import SourceText
from app.common.util.resume_mapping_util import mapping_instruction
from app.common.util.resume_text_util import resume_lookup_key
from app.core.config import Settings
from app.core.database.engine import database_engine
from app.models.parsing import ParseBatchType, parse_snapshot
from app.schemas.resume.profile import ResumeProfile
from app.schemas.resume.response import EvidenceItem
from app.services.resume.local_mapping import (
    compact_mapping_instruction,
    initial_instruction,
    try_local_mapping,
)
from app.services.resume.skill_supplement import supplement_skills


def snapshots(conn):
    s = parse_snapshot.c
    rows = conn.execute(
        select(
            s.parser_version,
            s.model_version,
            s.raw_text,
            s.parse_token_usage,
            s.mapping_token_usage,
            s.structured_content.is_not(None).label("structured"),
            s.parsed_json["profile"]["skills"].label("skills"),
            s.parsed_json["evidence"].label("evidence"),
        )
        .where(
            s.batch_type == ParseBatchType.RESUME,
            s.status == ParseStatus.SUCCEEDED,
            s.is_deleted == 0,
        )
        .order_by(s.finished_at.desc(), s.id.desc())
        .execution_options(yield_per=50)
    )
    yield from rows.mappings()


def token_stats(row):
    tally = Counter(successful_snapshots=1)
    both = True
    for stage in ("parse", "mapping"):
        usage = row.get(stage + "_token_usage") or {}
        for kind in ("input", "output", "total"):
            key = f"{stage}_{kind}_tokens"
            value = usage.get(kind + "_tokens") if isinstance(usage, dict) else None
            known = type(value) is int and value >= 0
            tally[key + "_known"] += int(known)
            if known:
                tally[key] += value
            elif kind == "total":
                both = False
    tally["both_stages_known"] += int(both)
    if both:
        tally["total_tokens_paired"] += (
            tally["parse_total_tokens"] + tally["mapping_total_tokens"]
        )
    return tally


# Independent, intentionally narrow checks on single known words following
# a first-person grade or preceding a parenthesized grade. This does not share
# any dictionary, matching logic or historical answers with the extractor.
_WORD = (
    r"(?:Microsoft Office|Excel|Word|PowerPoint|PPT|Office|WPS|Python|JavaScript|"
    r"Java|C\+\+|SQL|MySQL|Photoshop|AutoCAD|CAD|ERP|CRM|客户开发|商务谈判|"
    r"客户关系维护|客户维护|渠道拓展|市场调研|财务分析|销售谈判|数据分析|项目管理)"
)
_ANCHOR = re.compile(
    r"^[ \t•·●\d、.)-]*(?:(?:专业技能|个人技能|技能|工具|办公技能)[ \t]*[:：][ \t]*)?"
    r"(?:(?:本人|我)?(?P<grade>入门|初级|基础|了解|掌握|熟悉|熟练|专业级|精通|专家)(?:使用|操作|掌握|运用)?[ \t]*"
    rf"(?P<name>{_WORD})(?=[ \t,，;；。/、及和等与]|$)"
    rf"|(?P<suffix>{_WORD})[ \t]*[：:（( -]?[ \t]*(?P<level>入门|初级|基础|了解|掌握|熟悉|熟练|专业级|精通|专家)[)）]?[。\s]*$)",
    re.IGNORECASE,
)
_LEVELS = {
    "入门": 1,
    "初级": 1,
    "基础": 1,
    "了解": 1,
    "掌握": 2,
    "熟悉": 2,
    "熟练": 3,
    "专业级": 4,
    "精通": 4,
    "专家": 5,
}


def check_skills(row, raw):
    tally = Counter()
    try:
        profile = ResumeProfile(skills=row.get("skills") or [])
        evidence = [
            EvidenceItem.model_validate(item) for item in (row.get("evidence") or [])
        ]
    except (ValidationError, TypeError):
        tally["incompatible_snapshot"] += 1
        return tally
    start = perf_counter()
    revised, proof = supplement_skills(profile, evidence, raw)
    tally["supplement_us"] += round(1_000_000 * (perf_counter() - start))
    tally["skill_snapshots_replayed"] += 1
    anchors = {
        (resume_lookup_key(m["name"] or m["suffix"]), _LEVELS[m["grade"] or m["level"]])
        for line in raw.splitlines()
        if (m := _ANCHOR.match(line))
    }
    tally["literal_anchor_names"] += len(anchors)
    tally["literal_anchor_grades"] += sum(grade is not None for _, grade in anchors)
    for name, parsed, items in (
        ("before", profile, evidence),
        ("after", revised, proof),
    ):
        attrs = defaultdict(set)
        by = {e.field: e.quote for e in items}
        tally[name + "_rows"] += len(parsed.skills)
        for index, skill in enumerate(parsed.skills):
            attrs[resume_lookup_key(skill.skill_name)].add(skill.proficiency_code)
            tally[name + "_with_grade"] += int(bool(skill.proficiency_code))
            quote = by.get(f"skills.{index}.skillName")
            if quote and quote in raw and skill.skill_name in quote:
                tally[name + "_literal_name_and_quote"] += 1
        tally[name + "_literal_anchor_matches"] += sum(
            key in attrs for key, _ in anchors
        )
        tally[name + "_literal_grade_matches"] += sum(
            grade is not None and attrs.get(key) == {grade} for key, grade in anchors
        )
    return tally


def summarize(rows):
    totals = Counter()
    versions = defaultdict(Counter)
    prompt = mapping_instruction()
    compact = compact_mapping_instruction()
    replay = Counter()
    skills = Counter()
    seen = set()
    for row in rows:
        key = (row.get("parser_version"), row.get("model_version"))
        stats = token_stats(row)
        totals.update(stats)
        versions[key].update(stats)
        if row["structured"]:
            replay["structured_skip"] += 1
            continue
        raw = row["raw_text"]
        if not isinstance(raw, str) or not raw.strip():
            replay["no_raw_text"] += 1
            continue
        replay["text_attempts"] += 1
        source = SourceText(raw)
        start = perf_counter()
        result = try_local_mapping(source)
        elapsed = perf_counter() - start
        replay["local_check_us"] += round(1_000_000 * elapsed)
        replay["local_complete"] += int(result is not None)
        replay["standard_instruction_chars_baseline"] += len(prompt)
        if result is None:
            selected = initial_instruction(source)
            replay["selected_instruction_chars"] += len(selected)
            replay["compact_requests"] += int(selected == compact)
        key = sha256(raw.encode()).digest()
        if key not in seen:
            seen.add(key)
            skills.update(check_skills(row, raw))
    return {
        "observed": dict(totals),
        "versions": [
            {"parser": parser, "model": model, **dict(counts)}
            for (parser, model), counts in versions.items()
        ],
        "text_only_replay": {
            "standard_chars": len(prompt),
            "compact_chars": len(compact),
            **dict(replay),
        },
        "distinct_text_skill_replay": dict(skills),
        "scope": "All successful attempts. Current routing over raw text only, not original PDF layout or HTML. No new model calls. Simulated new-parse skill supplement on latest successful snapshot per identical raw text. Literal anchors and historical skill quotes measure evidence alignment, not precision or recall.",
    }


def main():
    engine = database_engine(Settings())
    try:
        with engine.connect() as conn:
            conn.exec_driver_sql("START TRANSACTION READ ONLY")
            report = summarize(snapshots(conn))
            conn.rollback()
        print(json.dumps(report, ensure_ascii=False, sort_keys=True))
    finally:
        engine.dispose()


if __name__ == "__main__":
    main()
