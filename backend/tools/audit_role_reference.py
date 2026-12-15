"""External-document agreement audit. No filenames, source text or identity fields in output.

Hold back business file digests and derive category references only from title
pairs on other local HTML documents. The derived references never reach the
review prompt, the release configuration or the knowledge catalog.
"""

import argparse
import hashlib
import html
import json
import os
import re
from collections import Counter, defaultdict
from pathlib import Path
from unicodedata import normalize
from urllib.parse import urlsplit

from sqlalchemy import text

from app.common.util.resume_text_util import resume_lookup_key as key
from app.core.config import Settings
from app.core.database.engine import database_engine

PAIRS = re.compile(
    rb'class="new-work-experiences__work-job-title">([^<>]{1,576})</span>\s*<span class="new-work-experiences__work-job-subtitle">([^<>]{1,576})</span>'
)


def norm(value):
    return re.sub(r"\s*([()/])\s*", r"\1", key(normalize("NFKC", value)))


def extract(content):
    for title, category in PAIRS.findall(content):
        try:
            title = norm(html.unescape(title.decode()))
            category = norm(html.unescape(category.decode()))
        except UnicodeDecodeError:
            continue
        if title and category.startswith("(") and category.endswith(")"):
            yield title, category[1:-1]


def inputs(c):
    titles = defaultdict(list)
    for row in c.execute(
        text("""SELECT SHA2(CONCAT_WS('/',subject_type,subject_id,path),256) AS case_key,
          source_hash as input_hash,original AS label FROM audit_kb_mapping_occurrence
          WHERE catalog='position' AND is_active=1 AND source_hash IS NOT NULL""")
    ):
        term = norm(row.label)
        base = re.sub(r"\([^()]+\)$", "", term).strip()
        if base:
            titles[base].append((row.case_key, row.input_hash, base != term))
    codes = defaultdict(set)
    for r in c.execute(
        text(
            "SELECT concept_name,concept_code FROM kb_position WHERE state=1 AND is_deleted=0"
        )
    ):
        codes[norm(r.concept_name)].add(r.concept_code)
    exclude = set(c.scalars(text("SELECT sha256 FROM resume")))
    return titles, codes, exclude


def derive(folder, titles, codes, exclude):
    stats = Counter()
    support = defaultdict(Counter)
    for directory, _, names in os.walk(folder, followlinks=False):
        for name in names:
            if not name.lower().endswith((".htm", ".html")):
                continue
            path = Path(directory) / name
            try:
                if path.is_symlink() or path.stat().st_size > 8 * 1024 * 1024:
                    stats["skipped"] += 1
                    continue
                raw = path.read_bytes()
            except OSError:
                stats["unreadable"] += 1
                continue
            stats["files_read"] += 1
            digest = hashlib.sha256(raw).hexdigest()
            if digest in exclude:
                stats["duplicate_or_business_file"] += 1
                continue
            exclude.add(digest)
            if b"work-job-subtitle" not in raw:
                continue
            for name, category in set(extract(raw)):
                if name in titles:
                    support[name][category] += 1
    result = []
    for name, queries in titles.items():
        counts = support[name]
        if len(counts) != 1 or sum(counts.values()) < 2:
            stats["ambiguous_or_insufficient_titles"] += 1
            continue
        refs = codes[next(iter(counts))]
        if len(refs) != 1:
            stats["no_unique_code"] += 1
            continue
        stats["unanimous_titles"] += 1
        for case_key, inputs, suffix in queries:
            stats["with_suffix" if suffix else "title_only"] += 1
            result.append(
                {
                    "case_key": case_key,
                    "input_hash": inputs,
                    "action": "BIND",
                    "split": "holdout",
                    "target_reference": next(iter(refs)),
                }
            )
    return result, stats


def verify_applied(engine, settings):
    """Cross-check each live binding against original bytes using an independent parser."""
    from app.cli.object_storage_cli import ObjectStore
    from app.common.util.file_util import original_key

    if settings.object_store_provider != "s3" or urlsplit(
        settings.object_store_endpoint or ""
    ).hostname not in {"127.0.0.1", "localhost", "::1"}:
        raise SystemExit("仅支持本机 MinIO")
    with engine.connect() as c:
        rows = c.execute(
            text("""
            SELECT o.id,o.subject_id,r.file_id,r.sha256,r.size_bytes,o.original,
                   p.concept_name,w.position_concept_code,
                   w.position_concept_code=p.concept_code AND w.position_title=o.original AS aligned
              FROM audit_kb_mapping_occurrence o
              LEFT JOIN resume r ON r.id=o.subject_id AND r.is_deleted=0
              LEFT JOIN kb_position p ON p.concept_code=o.reference AND p.state=1 AND p.is_deleted=0
              LEFT JOIN resume_work_experience w ON w.resume_id=r.id AND w.is_deleted=0
                AND w.sort_no=CAST(SUBSTRING_INDEX(SUBSTRING_INDEX(o.path,'.',2),'.',-1) AS UNSIGNED)
             WHERE o.is_active AND o.auto_revision IS NOT NULL AND o.review_id IS NULL
               AND o.status='mapped' AND o.subject_type='resume' AND o.catalog='position' AND o.path LIKE 'work.%'
             ORDER BY r.id,o.id""")
        ).all()
    stats = Counter(decisions=len({r.id for r in rows}), occurrences=len(rows))
    store = ObjectStore(settings)
    seen = None
    matches = []
    for row in rows:
        if not row.file_id or not row.original or not row.concept_name:
            stats["missing"] += 1
            continue
        if seen != row.subject_id:
            raw = store.read(
                original_key(row.file_id, settings.resume_object_prefix),
                8 * 1024 * 1024 + 1,
            )
            if (
                len(raw) != row.size_bytes
                or hashlib.sha256(raw).hexdigest() != row.sha256
            ):
                raise SystemExit("原件摘要不符")
            matches = list(extract(raw))
            stats["verified_files"] += 1
            seen = row.subject_id
        word, label = norm(row.original), norm(row.concept_name)
        exact = any(norm(a + "(" + b + ")") == word and b == label for a, b in matches)
        bare = [b for a, b in matches if a == word] == [label]
        stats["joined_title"] += int(exact)
        stats["title_only"] += int(bare and not exact)
        stats["original_agree"] += int(exact or bare)
        stats["current_reference_agree"] += int(bool(row.aligned))
        stats["both_agree"] += int((exact or bare) and bool(row.aligned))
    return stats


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("directory", type=Path, nargs="?")
    parser.add_argument("--verify-applied", action="store_true")
    parser.add_argument("--out", type=Path)
    args = parser.parse_args()
    s = Settings()
    if s.require_database_url().host not in ("localhost", "127.0.0.1", "::1"):
        parser.error("需要本地库")
    if args.verify_applied:
        if args.directory or args.out:
            parser.error("原件复核不需要外部目录或标签路径")
        stats = verify_applied(database_engine(s), s)
        print(json.dumps(stats))
        return int(
            not stats["occurrences"] or stats["both_agree"] != stats["occurrences"]
        )
    if not args.directory or not args.directory.is_dir() or not args.out:
        parser.error("需要简历目录及 --out 标签路径")
    with database_engine(s).connect() as c:
        data = inputs(c)
    labels, stats = derive(args.directory, *data)
    with args.out.open("x", encoding="utf-8") as target:
        for item in labels:
            target.write(json.dumps(item) + "\n")
    print(json.dumps(dict(stats, labels=len(labels))))


if __name__ == "__main__":
    raise SystemExit(main())
