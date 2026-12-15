"""Build immutable comparison inputs from live directory columns, never per candidate."""

from collections import defaultdict
from dataclasses import dataclass
from threading import Lock
from weakref import WeakKeyDictionary

from sqlalchemy import inspect, text

from app.common.util.knowledge_util import catalog_array
from app.models.knowledge import CATALOGS
from app.models.knowledge.catalog import relation_fields


@dataclass(frozen=True, slots=True)
class Relation:
    from_catalog: str
    from_ref: str
    relation: str
    to_catalog: str
    to_ref: str
    allow_gate: bool = False
    allowed_uses: tuple[str, ...] | None = None

    @property
    def key(self):
        return (
            self.from_catalog,
            self.from_ref,
            self.relation,
            self.to_catalog,
            self.to_ref,
        )


def direct_relations(c):
    db = inspect(c)
    active = defaultdict(set)
    edges = {}
    for cat, spec in CATALOGS.items():
        fields = relation_fields(cat)
        cols = list(fields)
        if "relation_rules" in spec.table.c:
            cols.append("relation_rules")
        if c.dialect.name != "mysql":
            if not db.has_table(spec.name):
                continue
            columns = {x["name"] for x in db.get_columns(spec.name)}
            cols = [x for x in cols if x in columns]
        where = "state=1 AND is_deleted=0"
        for row in c.execute(
            text(
                f"SELECT {','.join([spec.reference, *cols])} FROM {spec.name} WHERE {where}"
            )
        ).mappings():
            ref = str(row[spec.reference])
            active[cat].add(ref)
            for field, (kind, target) in fields.items():
                # A company sector describes the employer, not an interchangeable qualification.
                if cat == "company" and field == "industry_json":
                    continue
                value = row.get(field)
                if not value:
                    continue
                for dest in (
                    catalog_array(value) if field.endswith("_json") else [value]
                ):
                    if not dest:
                        continue
                    edge = Relation(
                        cat,
                        ref,
                        kind,
                        target,
                        str(dest),
                        # These hierarchies guide browsing and recall, never
                        # certify a candidate's mandatory qualification.
                        kind == "EQUIVALENT"
                        or (kind == "BROADER" and cat not in {"position", "skill"}),
                    )
                    edges[edge.key] = edge
            for rule in catalog_array(row.get("relation_rules")):
                edge = Relation(
                    cat,
                    ref,
                    rule["relation"],
                    rule["catalog"],
                    str(rule["ref"]),
                    bool(rule.get("gate")),
                    rule.get("uses"),
                )
                if rule.get("enabled", True):
                    edges[edge.key] = edge
                else:
                    edges.pop(edge.key, None)
    return {
        key: edge
        for key, edge in edges.items()
        if edge.to_ref in active[edge.to_catalog] and key[:2] != key[3:]
    }


# Only the latest derived lookup is retained per engine. ES job documents keep
# their own versioned inputs. Read the revision in the caller's source snapshot.
_cache = WeakKeyDictionary()
_lock = Lock()


def lookup(c, version, refs):
    from app.dao.knowledge.catalog import current_lexicon_version
    from app.services.knowledge.concepts import _expanded_relations

    if not refs:
        return {}
    mysql = c.dialect.name == "mysql"
    current = current_lexicon_version(c) if mysql else version
    if mysql and version is not None and version != current:
        # Historical publications carry their own expansion. Never grant
        # a qualification from a relationship published later.
        return {}
    with _lock:
        cached = _cache.get(c.engine) if mysql else None
        if cached and cached[0] == current:
            index = cached[1]
        else:
            index = defaultdict(list)
            for (cat, ref, target, dest), (grade, gate) in sorted(
                _expanded_relations(direct_relations(c).values()).items()
            ):
                index[cat, ref].append((target, dest, grade, gate))
            if mysql and current_lexicon_version(c) == current:
                _cache[c.engine] = (current, index)
        return {key: list(index[key]) for key in set(refs) if key in index}
