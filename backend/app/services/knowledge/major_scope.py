"""Compile evidence for named education groups from active kb_major paths.

Never use a sibling of an exact discipline as proof. Ambiguous, uncoded
education names need unanimous membership across their catalog entries.
The matcher consumes the published sets without doing a lookup per person.
"""

import re
from collections import defaultdict
from weakref import WeakKeyDictionary

from sqlalchemy import inspect, text

from app.common.util.resume_text_util import resume_lookup_key

_CATALOGS = WeakKeyDictionary()
_CATEGORY = {
    "环境": ("环境科学与工程类", "环境保护类"),
    "环保": ("环境科学与工程类", "环境保护类"),
    "机电": ("机电一体化技术", "机械电子工程"),
    "人力资源": ("人力资源管理",),
    "财务": ("财务管理", "财务会计类", "会计学"),
    "计算机": ("计算机类",),
}


def _catalog(connection):
    transaction = connection.get_transaction()
    if transaction is not None and transaction in _CATALOGS:
        return _CATALOGS[transaction]
    if not inspect(connection).has_table("kb_major"):
        return {}
    rows = connection.execute(
        text(
            "SELECT major_code, major_name, parent_code FROM kb_major "
            "WHERE state=1 AND is_deleted=0"
        )
    )
    paths = {code: (name, parent) for code, name, parent in rows}
    if transaction is not None:
        _CATALOGS[transaction] = paths
    return paths


def major_key(row):
    if row.get("kind") == "major" and not row.get("rule"):
        return (
            "major_scope",
            f"{row.get('term_id') or row.get('id') or ''}:{resume_lookup_key(row['label'])}",
        )
    return None


def _members(paths, required):
    labels = defaultdict(set)
    members = set()
    for code, (name, parent) in paths.items():
        labels[resume_lookup_key(name)].add(code)
        if name in required or parent in paths and paths[parent][0] in required:
            members.add(code)
    yield from (("major_code", code, "NARROWER", True) for code in sorted(members))
    yield from (
        ("major_name", label, "NARROWER", True)
        for label, codes in sorted(labels.items())
        if codes <= members
    )


def major_scopes(connection, rows):
    requests = {}
    for row in rows:
        if not row.get("enabled", True):
            continue
        for term in (row.get("rule") or {}).get("terms") or [row]:
            key = major_key(term)
            if not key:
                continue
            name = re.sub(r"(?:等?相关)?专业$", "", resume_lookup_key(term["label"]))
            broad = name.endswith("类") or "相关专业" in row["label"]
            if not broad and name != "计算机":
                continue
            root = name.removesuffix("类")
            if len(root) >= 2:
                requests[key] = (root + "类", *_CATEGORY.get(root, ()))
    if not requests:
        return {}
    paths = _catalog(connection)
    return {key: list(_members(paths, groups)) for key, groups in requests.items()}
