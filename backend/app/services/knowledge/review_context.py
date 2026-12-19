"""Only fixed vocabulary from the addressed episode may supplement a review."""

import re
from collections import defaultdict
from dataclasses import replace

from app.common.util.resume_text_util import resume_lookup_key as key
from app.dao.knowledge.automatic_review import archive_context, vacancy_context
from app.services.knowledge.model_review import CUES
from app.services.knowledge.occupational_terms import (
    component_path,
    directional_values,
    episode_declarations,
    industry_context,
    repeated_sector,
)

_INDIRECT = re.compile(
    r"没有.{0,6}经验|未使用|无需|不需要|不会|希望学习|计划学习|团队使用|同事使用"
    r"|不负责|未负责|未参与|未涉及|不涉及|从未|未接触"
)
_OTHER_SUBJECT = re.compile("客户使用|同事|团队使用|他人|希望|计划学习|要求掌握")
_RANK = re.compile("专员|助理|主管|经理|总监|副总")
_SECTIONS = {
    "work",
    "projects",
    "intents",
    "education",
    "skills",
    "certificates",
    "languages",
    "basic",
}


def boundary(term, row):
    if _INDIRECT.search(row.context):
        return "indirect"
    # “专业服务” in a separate industry control does not turn the other
    # selected sectors into a university major or a customer's industry.
    structured = (
        row.source == "resume"
        and row.path.startswith("intents.")
        and ".expectedIndustryConceptCode" in row.path
        or row.source == "job"
        and row.path.startswith("job.basic.industry_name.")
    )
    if (
        term.catalog == "industry"
        and not structured
        and re.search("专业|客户|毕业|所学", row.context)
    ):
        return "indirect"
    return "hard" if row.relation == "hard" else "ordinary"


def source_field(row):
    section = row.path.partition(".")[0]
    return (
        section if row.relation == "archive" and section in _SECTIONS else row.relation
    )


def cues(text):
    return tuple(dict.fromkeys(CUES.findall(text)))[:16]


def review_hints(term, row):
    # An accountant and a salesperson can both select the same industry.
    # Their intended titles, and the adjacent industries on each résumé, are
    # not part of this explicit, independently corroborated sector name.
    if (
        term.catalog == "industry"
        and row.path.startswith("intents.")
        and repeated_sector(term.label, term.rows)
    ):
        return (), ()
    return cues(row.context), row.signals


def sense_scope(term, row):
    # The UI must never regroup unresolved meanings the judge separated.
    return (
        row.qualifiers,
        boundary(term, row),
        row.relation,
        source_field(row),
        *review_hints(term, row),
        row.lookup_label,
    )


def archive_signals(c, terms, *, lock=False, sources=None):
    requested = defaultdict(lambda: defaultdict(set))
    positions = defaultdict(list)
    for term in terms:
        if term.catalog not in {"position", "industry"}:
            continue
        for row in term.rows:
            if row.relation != "archive" or row.source != "resume":
                continue
            parts = row.path.split(".")
            if (len(parts) != 3 and not component_path(row.path)) or not parts[
                1
            ].isdecimal():
                continue
            section, offset = parts[0], int(parts[1])
            requested[section][row.owner].add(offset)
            positions[section, row.owner, offset].append((row.id, row.path, term))
    result = {}
    for section, owner, offset, values in archive_context(c, requested, lock=lock):
        declared = list(episode_declarations(values))
        industries = [name for kind, _, name in declared if kind == "industry"]
        for pk, path, term in positions[section, owner, offset]:
            if ".declared." in path:
                index = int(path.rsplit(".", 1)[-1])
                if (
                    index >= len(declared)
                    or declared[index][0] != term.catalog
                    or key(declared[index][2]) != term.word
                ):
                    continue
            elif section == "intents" and ".part." in path:
                index = int(path.rsplit(".", 1)[-1])
                raw = values[term.catalog] or ""
                alternatives = directional_values(raw, term.catalog)
                if index >= len(alternatives) or key(alternatives[index]) != term.word:
                    continue
                if term.catalog == "industry" and sources is not None:
                    sources[pk] = {"lookup_label": industry_context(raw, term.word)}
            elif key(values[term.catalog] or "") != term.word:
                continue
            if (
                sources is not None
                and section != "intents"
                and term.catalog == "position"
            ):
                sector = values["industry"] or (
                    industries[0] if len(industries) == 1 else ""
                )
                sources[pk] = {"sector": (values["sector_ref"] or "", sector)}
            # A supervisor mentioned in a duty is not the subject's rank.
            fragments = (
                _RANK.sub(" ", part)
                if term.catalog == "position" and field != "role_name"
                else part
                for field, value in values.items()
                if field not in (term.catalog, "resume_id", "sector_ref") and value
                for part in re.split(r"[，。；！？,;\n]", value)
                if not _INDIRECT.search(part) and not _OTHER_SUBJECT.search(part)
            )
            result[pk] = cues(" ".join(fragments))
    return result


def evidence_context(c, batch, *, lock=False):
    sources = {}
    signals = archive_signals(c, batch, lock=lock, sources=sources)
    owners = {
        r.owner
        for t in batch
        if t.catalog == "position"
        for r in t.rows
        if r.source == "job"
    }
    jobs = vacancy_context(c, owners, lock=lock)
    for term in batch:
        for row in term.rows:
            if (
                term.catalog == "position"
                and row.source == "job"
                and (job := jobs.get(row.owner))
                and (
                    key(job.title or "") == term.word
                    or row.path.startswith("job.basic.title.")
                )
            ):
                sources[row.id] = {
                    "sector": (
                        job.industry_concept_code or "",
                        job.industry_name or "",
                    ),
                    "workplace": job.work_city or "",
                }
    for pk, items in signals.items():
        sources.setdefault(pk, {})["signals"] = items
    return sources


def enrich(c, batch):
    sources = evidence_context(c, batch)
    if not sources:
        return batch
    return [
        replace(
            term,
            rows=tuple(replace(row, **sources.get(row.id, {})) for row in term.rows),
        )
        for term in batch
    ]
