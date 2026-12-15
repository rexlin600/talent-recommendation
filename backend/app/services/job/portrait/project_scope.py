"""Keep shared requirements. Disambiguate only consecutive named role headings."""

import re

from app.schemas.job.portrait import PORTRAIT_KIND_DIMENSIONS

_HEADER = re.compile(r"^(?:硬性要求\s*)?([\u4e00-\u9fff]{2,12})[：:]\s*(.+)$")
_ROLE = re.compile(
    r".*(?:店长|主管|经理|店员|设计师|工程师|专员|顾问|助理|销售|客服|主播|助播|导购|收银|调剂员)$"
)


def ambiguous_headings(title, lines):
    for i, source in lines.items():
        if not source.startswith("硬性要求"):
            continue
        group = {}
        for number in range(i, len(lines) + 1):
            heading = _HEADER.fullmatch(lines[number])
            if not heading or not _ROLE.fullmatch(heading[1]):
                break
            group[number] = heading[1]
        base = re.split("[（(]", (title or "").strip())[0]
        if len(group) >= 2 and sum(base.endswith(role) for role in group.values()) != 1:
            return tuple(group)
    return ()


def role_rows(title, original):
    if not original or not title:
        return {}, ()
    lines = original.text.splitlines()
    title = re.split("[（(]", title.strip())[0]
    for i, line in enumerate(lines):
        if not line.strip().startswith("硬性要求"):
            continue
        group = {}
        for number, source in enumerate(lines[i:], i + 1):
            heading = _HEADER.fullmatch(source.strip())
            if not heading or not _ROLE.fullmatch(heading[1]):
                break
            group[number] = (heading[1], heading[2])
        matches = [n for n, (role, _) in group.items() if title.endswith(role)]
        if len(group) < 2 or len(matches) != 1:
            continue
        chosen = matches[0]
        role, content = group[chosen]
        if re.search("优先|加分|不限|可放宽|非必需", content):
            continue
        parts = [x.strip(" 。") for x in re.split("[，,;；]", content)]
        if not all(part and len(part) <= 160 and "经验" in part for part in parts):
            continue
        rows = []
        for idx, part in enumerate(parts):
            label = role + "：" + part if idx == 0 else part
            rows.append(
                {
                    "tier": "hard",
                    "kind": "experience",
                    "basis": "explicit",
                    "dimension": PORTRAIT_KIND_DIMENSIONS["experience"],
                    "label": label,
                    "evidence": [
                        {
                            "source_table": "job_parse_snapshot",
                            "source_id": str(original.snapshot_id),
                            "field": original.field,
                            "line_no": chosen,
                            "quote": lines[chosen - 1].strip(),
                        }
                    ],
                }
            )
        return {n: original.snapshot_id for n in group if n != chosen}, tuple(rows)
    return {}, ()


def project_admissions(original):
    """Do not lose an explicit admissions requirement to a merged education tag."""
    if not original:
        return ()
    for line_no, line in enumerate(original.text.splitlines(), 1):
        if match := re.match(
            r"^硬性要求[：:\s]+(公办(?:学校|高校|院校)[,，、\s]+统招本科)(?:[，,；;。\s]|$)",
            line.strip(),
        ):
            return tuple(
                {
                    "tier": "hard",
                    "basis": "explicit",
                    "kind": kind,
                    "dimension": PORTRAIT_KIND_DIMENSIONS[kind],
                    "label": label,
                    "evidence": [
                        {
                            "source_table": "job_parse_snapshot",
                            "source_id": str(original.snapshot_id),
                            "field": original.field,
                            "line_no": line_no,
                            "quote": match[1],
                        }
                    ],
                }
                for kind, label in (
                    ("school_tier", match[1][:4]),
                    ("education_mode", "统招本科"),
                )
            )
    return ()


def scope_requirements(conditions, excluded, selected):
    """Only remove a sibling's exact source. Mixed provenance and edits survive."""
    if not selected:
        return conditions
    result = []
    for row in conditions:
        sources = row.get("evidence", ())
        if (
            row.get("tier") == "hard"
            and not row.get("adjustment")
            and sources
            and all(
                p.get("source_table") == "job_parse_snapshot"
                and p.get("line_no") in excluded
                and str(p.get("source_id")) == str(excluded[p["line_no"]])
                for p in sources
            )
        ):
            continue
        result.append(row)
    for item in selected:
        if not any(
            row["label"] == item["label"]
            and (row.get("tier") == "hard" or row.get("adjustment"))
            for row in result
        ):
            result.append(item)
    return result
