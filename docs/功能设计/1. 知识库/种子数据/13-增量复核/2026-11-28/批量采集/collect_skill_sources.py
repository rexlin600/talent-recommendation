#!/usr/bin/env python3
"""Verify pinned public files and emit raw source records. Never writes KB seeds."""
import argparse
import csv
import hashlib
import json
import re
from pathlib import Path

O = "https://www.onetcenter.org/dl_files/database/db_31_0_csv/"
J = "https://sgteprdstaplog01.blob.core.windows.net/web-app-contents/downloads/"
SOURCES = {
    "onet_31_0_software": ("onet.csv", O + "software_skills.csv",
        "6aabb96b464288db849580e6510530efff3f80e25dde2bb23f1fc36bb526b016"),
    "onet_31_0_dwa": ("dwa.csv", O + "gwas_to_iwas_to_dwas.csv",
        "ae4e9f166187bfe8e6328a21470689ed188e7ed831090ace2a21c66cebb31a49"),
    "jilpt_7_00_numeric": ("jp-num.csv", J + "ver13/IPD_DL_numeric_7_00.csv",
        "0284e82309b70fa7f7597e849c175099ab9e1ef7717e8f81d547400ec34c4e23"),
    "jilpt_7_01_descriptive": ("jp-full.csv", J + "ver14/IPD_DL_description_7_01.csv",
        "4742f29909fc611243ce6c7a21be1e71e4045d90cbd14b89e81e6034cb0a4574"),
}
DATA_KIND = {
    "onet_31_0_software": "software_workplace_evidence",
    "onet_31_0_dwa": "work_activity_evidence",
    "jilpt_7_00_numeric": "occupation_task_evidence",
    "jilpt_7_01_descriptive": "related_credential_mention",
}
ATTRIBUTION = {
    "onet": "Source: O*NET 31.0 Database, U.S. Department of Labor, Employment and Training Administration. CC BY 4.0 (https://creativecommons.org/licenses/by/4.0/). O*NET® is a trademark of USDOL/ETA. Fields selected and re-serialized; neither approval nor endorsement is implied. https://www.onetcenter.org/license_db.html",
    "jilpt": "Source: Japan Institute for Labour Policy and Training (JILPT), Occupational Information Database / 職業情報データベース, simplified numeric v7.00 and description v7.01, downloaded 2026-11-27 UTC from https://shigoto.mhlw.go.jp/User/download and processed by selecting structured fields. Terms: https://shigoto.mhlw.go.jp/User/tos",
}

def records(source, path):
    with path.open(encoding="utf-8-sig" if source.startswith("onet") else "cp932", newline="") as fp:
        if source.startswith("onet"):
            rd = csv.DictReader(fp, strict=True)
            match = ("Workplace Example", "O*NET-SOC Code") if source.endswith("software") else ("DWA Element Name", "DWA Element ID")
            if not set(match).issubset(rd.fieldnames or []):
                raise ValueError(f"{source}: unexpected headers")
            for number, row in enumerate(rd, 2):
                if None in row or None in row.values() or not row[match[0]] or not row[match[1]]:
                    raise ValueError(f"{source}: invalid record {number}")
                yield {"source":source, "kind":DATA_KIND[source], "record":number, "fields":row}
            return
        rd = csv.reader(fp, strict=True)
        descriptive = source.endswith("descriptive")
        headers_at = 13 if descriptive else 17
        for _ in range(headers_at):
            header = next(rd)
        fields = next(rd)
        pattern = r"関連資格[0-9０-９]+" if descriptive else r"タスク[0-9０-９]+"
        cols = [i for i, val in enumerate(header) if re.fullmatch(pattern, val)]
        if header[2:4] != ["収録番号", "職業名"] or not cols:
            raise ValueError(f"{source}: unexpected headers")
        seen = set()
        for number, row in enumerate(rd, headers_at + 2):
            if not any(row[1:]):
                continue
            if len(row) != len(header) or not row[2].isdigit() or not row[3] or row[2] in seen:
                raise ValueError(f"{source}: invalid profile {number}")
            seen.add(row[2])
            for col in cols:
                if row[col].strip():
                    yield {"source":source, "kind":DATA_KIND[source], "record":number,
                           "source_profile_id":row[2], "source_role":row[3],
                           "source_field_id":fields[col], "source_text":row[col]}

def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("inputs", type=Path)
    p.add_argument("out", type=Path, help="fresh output directory")
    p.add_argument("sources", nargs="*", choices=None, help="optional source keys; by default run all")
    args = p.parse_args()
    keys = list(dict.fromkeys(args.sources)) or list(SOURCES)
    for source in keys:
        if source not in SOURCES:
            p.error(f"unknown source: {source}")
    manifest = {"attribution": ATTRIBUTION, "normalized_labels": 0, "inputs": {}}
    for source in keys:
        file, url, expected = SOURCES[source]
        path = args.inputs / file
        got = hashlib.sha256(path.read_bytes()).hexdigest()
        if got != expected:
            raise ValueError(f"{source}: source SHA-256 mismatch: {got}")
        manifest["inputs"][source] = {"url":url,"sha256":got,"bytes":path.stat().st_size}
    args.out.mkdir(parents=True, exist_ok=False)
    for source in keys:
        file = SOURCES[source][0]
        target = args.out / f"{source}.jsonl"
        count = 0
        with target.open("w",encoding="utf-8",newline="\n") as out:
            for item in records(source, args.inputs / file):
                out.write(json.dumps(item, ensure_ascii=False, sort_keys=True) + "\n")
                count += 1
        meta = manifest["inputs"][source]
        meta.update(rows=count, kind=DATA_KIND[source], output_sha256=hashlib.sha256(target.read_bytes()).hexdigest())
    result = json.dumps(manifest, ensure_ascii=False, sort_keys=True, indent=2) + "\n"
    (args.out/"manifest.json").write_text(result, encoding="utf-8")
    print(result, end="")

if __name__ == "__main__":
    main()
