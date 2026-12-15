"""Use the explicit, separate job category in verified source HTML.

Only the role code is written. Brackets in a free-text title are never proof.
"""

import hashlib
import logging
import re
from collections import Counter, defaultdict
from functools import lru_cache
from unicodedata import normalize

from lxml import etree
from sqlalchemy import select

from app.cli.object_storage_cli import ObjectStore
from app.common.util.file_util import original_key
from app.common.util.resume_text_util import resume_lookup_key as key
from app.models.resume import resume

PREFIX = "new-work-experiences__work-job"
MAX_SOURCE = 8 * 1024 * 1024


def role_key(value):
    return re.sub(r"\s*([()/])\s*", r"\1", key(normalize("NFKC", value)))


def pairs(content, *, titles=None):
    if (
        not content
        or len(content) > MAX_SOURCE
        or b"new-work-experiences__work-job-subtitle" not in content
    ):
        return
    parser = etree.HTMLParser(no_network=True, encoding="utf-8", huge_tree=False)
    try:
        tree = etree.fromstring(content, parser)
    except (etree.XMLSyntaxError, ValueError):
        return
    if tree is None:
        return
    for parent in tree.iter("div"):
        if PREFIX not in (parent.get("class") or "").split():
            continue
        fields = defaultdict(list)
        for item in parent.iterchildren("span"):
            for name in ("title", "subtitle"):
                if PREFIX + "-" + name in (item.get("class") or "").split():
                    fields[name].append("".join(item.itertext()).strip())
        if titles is not None:
            titles.update(role_key(title) for title in fields["title"])
        if len(fields["title"]) != 1 or len(fields["subtitle"]) != 1:
            continue
        title = fields["title"][0]
        label = fields["subtitle"][0]
        if (
            not title
            or not label
            or "�" in title + label
            or (label[0], label[-1]) not in (("(", ")"), ("（", "）"))
        ):
            continue
        if role := role_key(label[1:-1]):
            yield role_key(title), role


def files(c, owners, *, lock=False):
    stmt = (
        select(resume.c.id, resume.c.file_id, resume.c.sha256, resume.c.size_bytes)
        .where(
            resume.c.id.in_(owners),
            resume.c.file_extension.in_(["html", "htm"]),
            resume.c.is_deleted == 0,
            resume.c.status == 3,
            resume.c.file_id.is_not(None),
            resume.c.size_bytes.between(1, MAX_SOURCE),
        )
        .order_by(resume.c.id)
    )
    if lock:
        stmt = stmt.with_for_update()
    return {r.id: r for r in c.execute(stmt)}


def role_reader(c, settings, owners):
    sources = files(c, set(owners))
    store = ObjectStore(settings) if sources else None

    @lru_cache(maxsize=512)
    def categories(src):
        data = store.read(
            original_key(src.file_id, settings.resume_object_prefix), MAX_SOURCE + 1
        )
        if (
            len(data) != src.size_bytes
            or hashlib.sha256(data).hexdigest() != src.sha256
        ):
            return {}
        values = defaultdict(set)
        occurrences = Counter()
        for title, label in list(pairs(data, titles=occurrences)):
            values[role_key(title + "(" + label + ")")].add(label)
            if occurrences[title] == 1 and "(" not in title and ")" not in title:
                values[title].add(label)
        return values

    def read(owner, label):
        src = sources.get(owner)
        if not src:
            return None
        try:
            values = categories(src).get(role_key(label), set())
        except Exception as exc:  # noqa: BLE001 - optional enrichment across storage SDKs
            logging.getLogger(__name__).warning(
                "Role supplement unavailable (%s)", type(exc).__name__
            )
            return None
        if len(values) == 1:
            return next(iter(values))

    return read
