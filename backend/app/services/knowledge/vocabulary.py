"""Batch-local candidate lookup over enabled names and aliases, preserving collisions."""

from collections import Counter, defaultdict
from dataclasses import asdict

from sqlalchemy import select

from app.common.util.resume_text_util import resume_lookup_key as key
from app.dao.knowledge.catalog import active_terms, catalog_table
from app.services.knowledge.alignment import Option, Vocabulary, grams
from app.services.knowledge.governance import trusted_groups

GENERIC = {
    "ai",
    "pm",
    "ps",
    "pr",
    "id",
    "it",
    "office",
    "管理",
    "销售",
    "分析",
    "主管",
    "经理",
    "经验",
    "工程师",
    "其他",
    "工具",
    "能力",
}
NOISE = {"任职资格", "任职要求", "岗位职责", "岗位要求", "其他事项", "其他要求"}


def catalog_rows(c, cat):
    spec, kb, _ = catalog_table(cat)
    cols = [kb.c[spec.reference], kb.c[spec.label], kb.c.aliases]
    if spec.qualifier:
        cols.append(kb.c[spec.qualifier])
    for ref, label, aliases, *q in c.execute(select(*cols).where(*active_terms(kb))):
        yield str(ref), label, aliases or [], q[0] if q else None


class CatalogIndex:
    """One consistent, short-lived snapshot per batch. Ambiguous matches stay ambiguous."""

    def __init__(self, c, cat):
        self.entries = {}
        self.exact = defaultdict(set)
        self.blocked = set()
        self.confirmed_drafts = {}
        self.compact = defaultdict(set)
        options = []
        for ref, label, aliases, q in catalog_rows(c, cat):
            o = Option(ref, label, q)
            self.entries[ref] = o
            if label:
                options.append((o, aliases))
            for spelling in [label, *aliases]:
                if not isinstance(spelling, str):
                    continue
                k = key(spelling)
                self.exact[k].add(ref)
                self.compact[k.replace(" ", "")].add(ref)
        self.vocab = Vocabulary(options)
        if cat == "skill":
            from sqlalchemy import text

            _, kb, _ = catalog_table("skill")
            rows = c.execute(select(kb).where(kb.c.is_deleted == 0)).mappings().all()
            witnesses = defaultdict(set)
            for code, subject in c.execute(
                text("""SELECT DISTINCT SUBSTR(path,9),subject_type
                FROM audit_kb_mapping_occurrence WHERE catalog='skill' AND path LIKE 'mention.%'
                AND is_active AND status='pending' AND review_id IS NULL""")
            ):
                witnesses[code].add(subject)
            for row in rows:
                norm = key(row["concept_name"])
                if row["state"] == 2 and norm not in self.exact:
                    self.blocked.add(norm)
            for proposal in trusted_groups(rows, witnesses):
                self.confirmed_drafts[key(proposal["name"])] = proposal

    def retrieve(self, catalog, word, qualifiers):
        q = {key(v) for v in qualifiers}

        def eligible(ref):
            return ref in self.entries and (
                not q or key(self.entries[ref].qualifier or "") in q
            )

        exact = self.exact.get(word, set())
        permitted = sorted(ref for ref in exact if eligible(ref))
        collision = bool(exact) and len(permitted) != 1
        candidates = list(permitted)
        if not exact:
            candidates.extend(
                sorted(
                    ref
                    for ref in self.compact.get(word.replace(" ", ""), ())
                    if eligible(ref)
                )
            )
            best = self.vocab.nearest(catalog, word, qualifiers)
            if best and eligible(best.reference):
                candidates.append(best.reference)
            hits = Counter(i for g in grams(word) for i in self.vocab.index.get(g, ()))
            for i, count in sorted(hits.items(), key=lambda kv: (-kv[1], kv[0]))[:60]:
                o, name, n = self.vocab.entries[i]
                if (
                    eligible(o.reference)
                    and count * 2 >= min(n, len(grams(word)))
                    and (count >= 2 or not name.isascii())
                ):
                    candidates.append(o.reference)
            # Include closely spelled skills of a different type only for
            # recall relations. These do not pass the typed bind guard.
            if catalog == "skill":
                for i, count in hits.most_common(24):
                    o, name, n = self.vocab.entries[i]
                    if count >= 2 and count * 2 >= min(n, len(grams(word))):
                        candidates.append(o.reference)
        return (
            permitted,
            [asdict(self.entries[r]) for r in dict.fromkeys(candidates)][:8],
            collision or word in self.blocked,
        )
