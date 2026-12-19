"""Load only reference terms from the repository, without opening the business database."""

import csv
import json
import re
from collections import defaultdict
from functools import lru_cache
from pathlib import Path

from sqlalchemy import create_engine

from app.common.util.resume_text_util import is_employer_placeholder, resume_lookup_key
from app.services.recommendation.kb_projection import Catalog


def _read(kind):
    folder = Path(__file__).resolve().parents[3] / "docs/种子数据"
    source = next(folder.glob("*_kb_" + kind + ".sql"))
    columns = None
    with source.open() as stream:
        for line in stream:
            if line.startswith("INSERT INTO "):
                columns = re.findall(r"\x60([^\x60]+)\x60", line)[1:]
            if not line.startswith("("):
                continue
            if not columns:
                raise ValueError("词库种子缺少字段")
            values = next(
                csv.reader(
                    [line.strip()[1:-2]],
                    quotechar="'",
                    skipinitialspace=True,
                    escapechar="\\",
                )
            )
            row = dict(zip(columns, values, strict=True))
            if row["state"] == "1":
                yield row


@lru_cache
def local_catalog(kind):
    if kind not in ("skill", "industry", "position"):
        raise ValueError("未知目录")
    # Only non-personal catalog rows enter SQLite, never JD or resume records.
    engine = create_engine("sqlite:///:memory:")
    try:
        with engine.begin() as conn:
            conn.exec_driver_sql(
                f"CREATE TABLE kb_{kind} (concept_code text, concept_name text, aliases json, skill_kind text,parent_code text,industry_json json,state int,is_deleted int)"
            )
            conn.exec_driver_sql(
                f"INSERT INTO kb_{kind} VALUES (?,?,?,?,?,?,1,0)",
                [
                    (
                        r["concept_code"],
                        r["concept_name"],
                        None if r["aliases"] == "NULL" else r["aliases"],
                        r.get("skill_kind"),
                        r.get("parent_code")
                        if r.get("parent_code") != "NULL"
                        else None,
                        r.get("industry_json")
                        if r.get("industry_json") != "NULL"
                        else None,
                    )
                    for r in _read(kind)
                ],
            )
            return Catalog(conn, kind)
    finally:
        engine.dispose()


@lru_cache
def _companies():
    """Use the same exact-name priority as a confirmed employer reference."""
    canonical, aliases = {}, {}
    industries = local_catalog("industry").labels
    for r in _read("company"):
        raw = r["industry_json"]
        codes = json.loads(raw) if raw != "NULL" else []
        # Include rows without industries in collision detection.
        record = r["id"], tuple(c for c in codes or [] if c in industries)
        Catalog._add(canonical, r["company_name"], record)
        if r["aliases"] != "NULL":
            for name in json.loads(r["aliases"]) or []:
                Catalog._add(aliases, name, record)
    return aliases | canonical


def employer_codes(name):
    if not name or is_employer_placeholder(name):
        return None
    match = _companies().get(resume_lookup_key(name))
    return match[1] if match else None


@lru_cache
def _regions():
    from app.services.resume.dictionary import _entry_names

    codes = defaultdict(dict)
    for row in _read("region"):
        row["aliases"] = [] if row["aliases"] == "NULL" else json.loads(row["aliases"])
        for term in _entry_names(row, "region_name"):
            codes[term][row["region_code"]] = row
    return codes


@lru_cache
def job_regions():
    """Use the job hierarchy for adopted addresses, including municipalities."""
    from app.services.job.knowledge import JobRegions

    engine = create_engine("sqlite:///:memory:")
    try:
        with engine.begin() as conn:
            conn.exec_driver_sql(
                "CREATE TABLE kb_region (region_code text, region_name text, "
                "parent_code text, aliases json, state int, is_deleted int)"
            )
            conn.exec_driver_sql(
                "INSERT INTO kb_region VALUES (?,?,?,?,1,0)",
                [
                    tuple(
                        r[k] if r[k] != "NULL" else None
                        for k in (
                            "region_code",
                            "region_name",
                            "parent_code",
                            "aliases",
                        )
                    )
                    for r in _read("region")
                ],
            )
            return JobRegions(conn)
    finally:
        engine.dispose()


def city(value, field="current_location"):
    # The same field and hierarchy resolution as a confirmed archive, narrowed
    # to seed entities. Multiple alternatives never imply a current city.
    from app.services.resume.dictionary import (
        _region_lookup_key,
        _region_path,
        _select_region_reference,
    )

    key = _region_lookup_key(value, field)
    path = _region_path(key)
    entries = {}
    for name in (*path, key):
        entries.update(_regions().get(name, {}))
    code = _select_region_reference(path, entries.values(), key)
    return (code, entries[code]["region_name"]) if code else (None, None)
