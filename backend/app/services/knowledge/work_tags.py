"""Episode-local search hints from verified, template-delimited résumé tags."""

import hashlib
import logging
import re
from collections import Counter, defaultdict

from lxml import etree
from sqlalchemy import select

from app.cli.object_storage_cli import ObjectStore
from app.common.util.file_util import original_key
from app.common.util.resume_text_util import (
    is_employer_placeholder,
    resume_compact_key,
    resume_lookup_key,
)
from app.models.resume import resume_archive_state
from app.services.knowledge.source_roles import MAX_SOURCE, files

_VERSION = 1
_TEMPLATE = "new-work-experiences__"
_LABEL = re.compile(r"[㐀-鿿a-zA-Z0-9+#&./（）() -]{2,32}")
_SKIP = re.compile(
    r"客户|性质|集团公司|民营|私营|国企|公立|上市公司|全白班|工作制|班倒|轮班|证书|职称|^\d|\d{4}|(?:仅|不|没有|未|希望|意向|团队|同事|招聘|要求)"
)


def tag_key(value):
    return hashlib.sha256(resume_lookup_key(value).encode()).hexdigest()


def _key(value):
    return tag_key(resume_compact_key(value))


def _nodes(parent, name):
    wanted = _TEMPLATE + name
    return [el for el in parent.iter() if wanted in (el.get("class") or "").split()]


def _one(parent, name):
    nodes = _nodes(parent, name)
    return "".join(nodes[0].itertext()).strip() if len(nodes) == 1 else ""


def extract(raw):
    """Store lookup digests only. Never store a second copy of a name or narrative."""
    if not raw or len(raw) > MAX_SOURCE or b"new-work-experiences__tags" not in raw:
        return []
    tree = etree.fromstring(
        raw, etree.HTMLParser(no_network=True, encoding="utf-8", huge_tree=False)
    )
    if tree is None:
        return []
    result = []
    for item in _nodes(tree, "item")[:200]:
        company = _one(item, "work-name")
        main = _one(item, "work-job-title")
        job = _one(item, "work-job")
        if (
            not company
            or not main
            or is_employer_placeholder(company)
            or "�" in company + main + job
        ):
            continue
        labels = _nodes(item, "tags")
        tags = []
        if len(labels) == 1:
            for value in labels[0].itertext():
                name = value.strip()
                if _LABEL.fullmatch(name) and not _SKIP.search(name):
                    tags.append(tag_key(name))
        # Retain employers without tags for the ambiguity check as well.
        result.append(
            [
                _key(company),
                sorted({_key(v) for v in (main, job) if v}),
                sorted(set(tags))[:40],
            ]
        )
    return result


def capture(engine, settings, owner):
    """Read optional object storage before taking a business lock, at most once per file."""
    if settings is None:
        return None
    with engine.connect() as c:
        src = files(c, [owner]).get(owner)
        if not src:
            return None
        a = resume_archive_state.c
        row = c.execute(
            select(
                a.manual_profile_protection,
                a.confirmed_at,
                a.portrait_knowledge_snapshot["work_tag_keys"],
            ).where(a.resume_id == owner)
        ).one_or_none()
    if not row or row[0] or not row[1]:
        return None
    previous = row[2]
    if (
        previous
        and previous.get("sha256") == src.sha256
        and previous.get("format") == _VERSION
    ):
        return previous
    try:
        raw = ObjectStore(settings).read(
            original_key(src.file_id, settings.resume_object_prefix), MAX_SOURCE + 1
        )
        if len(raw) != src.size_bytes or hashlib.sha256(raw).hexdigest() != src.sha256:
            raise ValueError("digest mismatch")
        return {"sha256": src.sha256, "format": _VERSION, "items": extract(raw)}
    except Exception as exc:  # noqa: BLE001 - optional clues never replace the archive
        logging.getLogger(__name__).warning(
            "work_tags_unavailable error=%s", type(exc).__name__
        )
        return None


def attach(snapshot, sha256, records):
    """Require a one-to-one match in both directions, including repeated appointments."""
    if (
        not snapshot
        or snapshot.get("format") != _VERSION
        or snapshot.get("sha256") != sha256
    ):
        return {}
    aliases = defaultdict(list)
    for i, (company, roles, _) in enumerate(snapshot.get("items", ())):
        for role in roles:
            aliases[company, role].append(i)
    matches = {}
    for table, row in records:
        if (
            table != "resume_work_experience"
            or not row.get("company_name")
            or not row.get("position_title")
        ):
            continue
        ids = aliases.get((_key(row["company_name"]), _key(row["position_title"])), ())
        if len(ids) == 1:
            matches[row["id"]] = ids[0]
    counts = Counter(matches.values())
    return {
        record: snapshot["items"][i][2]
        for record, i in matches.items()
        if counts[i] == 1 and snapshot["items"][i][2]
    }
