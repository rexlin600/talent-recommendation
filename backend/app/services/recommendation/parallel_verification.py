"""Exact checks on adopted sources. No model or retrieval score can override these."""

from collections import defaultdict
from decimal import Decimal

from app.common.enums.recommendation_enums import RecommendationDecision
from app.services.job.search.documents import decode_job
from app.services.recommendation.demographic_qualification import PublishedDemographics
from app.services.recommendation.job_fit import compare_criteria, has_source_evidence
from app.services.recommendation.opportunity import _acceptance_applies
from app.services.recommendation.rules import (
    qualification_decision,
    recommendation_criteria,
)
from app.services.talent.search import restore_facts
from app.services.talent.search.documents import _FACTS

_FACT_KINDS = {
    "major",
    "school_tier",
    "certificate",
    "work_schedule",
    "education_mode",
    "education",
    "work_years",
}
_TABLES = {
    "resume_work_experience": "work",
    "resume_project_experience": "project",
    "resume_education": "education",
    "resume_certificate": "credential",
    "resume_award": "credential",
    "resume_intent": "intent",
    "resume_skill": "skill",
    "resume_language": "skill",
    "resume_self_evaluation": "summary",
}


def _ref(scope_key, revision, field, *, passage_id=None):
    return {
        "scope_key": scope_key,
        "revision": int(revision),
        "section": _TABLES[scope_key.split("/")[1]],
        "source_ref": scope_key + "/" + field,
        "passage_id": passage_id,
    }


def cite(p):
    return _ref(
        p["scope_key"],
        p["revision"],
        p["source_ref"].rsplit("/", 1)[-1],
        passage_id=p["passage_id"],
    )


def _scope(source):
    return f"{source.resume_id}/{source.source_type}/{source.record_id}"


def finding(state, reason, refs=(), *, method="rule", material="complete"):
    return {
        "state": state,
        "reason": reason,
        "evidence_refs": list(refs)[:8],
        "method": method,
        "material": material,
    }


def _compare(p, actual):
    if actual is None:
        return None
    if p.get("on_or_after"):
        return str(actual) >= p["on_or_after"]
    if p.get("minimum") is not None or p.get("maximum") is not None:
        value = Decimal(str(actual))
        return all(
            (
                value >= Decimal(str(p[k]))
                if k == "minimum"
                else value <= Decimal(str(p[k]))
            )
            for k in ("minimum", "maximum")
            if p.get(k) is not None
        )
    if p.get("operator") == "evidence":
        return True
    return str(actual).lower() in {str(v).lower() for v in p["values"]}


def _direct(person, facts, header, day, p):
    path, key = p["path"], p["key"]
    if path == "educations":
        revisions = {a["resume_id"]: a["revision"] for a in person["resume_sources"]}
        for row in person["educations"]:
            if row["resume_id"] not in revisions or row.get(key) is None:
                continue
            scope = f"{row['resume_id']}/resume_education/{row['id']}"
            yield _compare(p, row[key]), _ref(scope, revisions[row["resume_id"]], key)
    if path == "credentials":
        for item in facts.occupational_facts.credentials:
            if (
                item.possession_status != "reported"
                or item.validity_status != "valid"
                or item.issued_on
                and item.issued_on > day
                or item.valid_from
                and item.valid_from > day
                or item.valid_until
                and item.valid_until < day
            ):
                continue
            value = getattr(item, key)
            if value is None:
                continue
            src = item.source
            yield _compare(p, value), _ref(_scope(src), src.revision, key)
    if path == "job_intents":
        for intent in facts.occupational_facts.job_intent_options:
            if not _acceptance_applies(intent, header, day):
                continue
            accepts = intent.travel_acceptance
            days = intent.max_travel_days_per_month
            if accepts is not None and days is not None and accepts != (days > 0):
                continue
            result = _compare(p, getattr(intent, key))
            if p.get("days") is not None and result:
                result = days >= p["days"] if days is not None else None
            if key == "max_travel_days_per_month" and result and accepts is not True:
                result = None
            src = intent.source
            if result is not None:
                yield result, _ref(_scope(src), src.revision, key)


def _intent_text(part, predicate, text):
    """Only the applicant's current intention can prove readiness or a monthly limit."""
    from app.common.evidence_checks import disclosed_values, travel_intent

    claims = travel_intent(text)
    if part == "accepted":
        if predicate.get("days") is None:
            return {_compare(predicate, v) for v in claims}
        if False in claims:
            return {False, True} if True in claims else {False}
        predicate = {"minimum": predicate["days"]}
    if claims != {True}:
        return set()
    values = disclosed_values("max_days", text)
    return {_compare(predicate, n) for n in values if 0 <= n <= 31}


def _intent_observations(facts, header, day, p, passages):
    part = p.get("part") or {
        "travel_acceptance": "accepted",
        "max_travel_days_per_month": "max_days",
    }.get(p.get("key"))
    if part not in ("accepted", "max_days"):
        return
    scopes = {
        _scope(i.source): i.source.revision
        for i in facts.occupational_facts.job_intent_options
        if _acceptance_applies(i, header, day)
    }
    for passage in passages.values():
        if (
            passage["section"] == "intent"
            and scopes.get(passage["scope_key"]) == passage["revision"]
        ):
            for result in sorted(_intent_text(part, p, passage["text"])):
                yield result, cite(passage)


def _observations(person, facts, header, day, p, sections, passages):
    if "intent" in sections and (
        p["path"] == "job_intents" or p.get("code") == "INTENT.TRAVEL"
    ):
        yield from _intent_observations(facts, header, day, p, passages)
    if p["path"] != "match_scopes":
        yield from _direct(person, facts, header, day, p)
        return
    if p.get("existing"):
        yield from _direct(person, facts, header, day, p["existing"])
    for scope in person.get("match_scopes", ()):
        if scope["scope_type"] not in sections:
            continue
        if scope["scope_type"] == "intent" and not any(
            _scope(i.source) == scope["scope_key"]
            and _acceptance_applies(i, header, day)
            for i in facts.occupational_facts.job_intent_options
        ):
            continue
        if scope["scope_type"] == "credential" and not any(
            _scope(cred.source) == scope["scope_key"]
            and cred.possession_status == "reported"
            and cred.validity_status == "valid"
            and (not cred.issued_on or cred.issued_on <= day)
            and (not cred.valid_from or cred.valid_from <= day)
            and (not cred.valid_until or cred.valid_until >= day)
            for cred in facts.occupational_facts.credentials
        ):
            continue
        for value in scope["values"]:
            proof = passages.get(value["evidence_ref"])
            if (
                not proof
                or proof["scope_key"] != scope["scope_key"]
                or value["code"] != p["code"]
                or value["part"] != p["part"]
                or value["definition_version"] != p["version"]
                or value.get("unit") != p.get("unit")
                or value.get("valid_from")
                and value["valid_from"] > day.isoformat()
                or value.get("valid_to")
                and value["valid_to"] < day.isoformat()
            ):
                continue
            key = {
                "range": "value_num",
                "in": "value_code",
                "on_or_after": "value_date",
            }.get(p["operator"])
            result = _compare(p, value.get(key) if key else True)
            if result is not None:
                yield result, cite(proof)


def _structured(person, facts, header, day, item, passages):
    checks = [
        list(_observations(person, facts, header, day, p, item["sections"], passages))
        for p in item["predicates"]
    ]
    if not checks:
        return
    if any(
        {result for result, _ in group} == {True, False}
        for p, group in zip(item["predicates"], checks, strict=True)
        if p["path"] == "job_intents" or p.get("code") == "INTENT.TRAVEL"
    ):
        return finding(
            "conflict",
            "适用意向之间存在冲突，需确认本人当前意愿",
            [ref for group in checks for _, ref in group],
        )
    positive = [
        {ref["scope_key"]: ref for yes, ref in results if yes} for results in checks
    ]
    refs = []
    if item["operator"] == "any":
        refs = next(([next(iter(group.values()))] for group in positive if group), [])
    elif item["fully_structured"] and all(positive):
        if item["same_record"]:
            common = set.intersection(*(set(g) for g in positive))
            if not common:
                return finding("unknown", "分别有线索，但无法在同一记录核对")
            refs = [group[min(common)] for group in positive]
        else:
            refs = [next(iter(group.values())) for group in positive]
    if refs:
        return finding("supported", "已按同版资料核对范围、取值和有效时间", refs)
    if item["fully_structured"]:
        comparable = [
            group for group in checks if group and all(not ok for ok, _ in group)
        ]
        if (
            comparable
            and (len(checks) == len(comparable) or item["operator"] == "all")
            and all(
                p["path"] in {"job_intents", "match_scopes"}
                and p.get("part") not in {"license_class", "skill_code"}
                for p in item["predicates"]
            )
        ):
            return finding(
                "gap", "已披露的适用值不符合条件", [group[0][1] for group in comparable]
            )
        if all(p["path"] != "match_scopes" for p in item["predicates"]):
            return finding("unknown", "缺少符合范围或可追溯到同一记录的有效资料")


def _exact(result, item):
    accepted = []
    for proof in result.evidence:
        if _TABLES.get(proof.source_type) in item["sections"]:
            accepted.append(_ref(_scope(proof), proof.revision, "record"))
    if (
        result.state == "supported"
        and has_source_evidence(result.evidence)
        and accepted
        and (not item["same_record"] or len({p["scope_key"] for p in accepted}) == 1)
    ):
        return finding("supported", result.observation, accepted)
    if item["scoped_years"] or item["kind"] in _FACT_KINDS:
        if (
            result.state == "gap"
            and accepted
            and item["kind"] in {"work_schedule", "work_years"}
        ):
            return finding("gap", result.observation, accepted)
        return finding("unknown", "缺少完整、有效的直接证明")


class Verifier:
    def __init__(self, doc, header, gates, today):
        self.header, self.gates, self.today = header, gates, today
        self.expected = {r.requirement_id for r in gates}
        self.items = {
            p["requirement_id"]: p
            for p in doc["execution_plan"]["checks"]
            if p["enabled"] and p["use_rank"]
        }
        if self.items.keys() != {
            p["requirement_id"] for p in doc["score_policy"]["items"]
        }:
            raise ValueError("已发布的计分条目与判断计划不一致")
        _, rows, expansions = decode_job(doc)
        soft = [
            row
            for row in rows
            if str(row["id"]) in self.items and not row.get("rule_spec")
        ]
        self.soft = [
            r
            for r in recommendation_criteria(soft, expansions=expansions, header=header)
            if not r.required
        ]

    def verify(self, entry):
        if not (person := entry.get("document")) or not person.get("active"):
            entry["qualification"] = "invalid"
            return
        facts = _FACTS.validate_python(restore_facts(person)["facts"])
        demographics = (
            PublishedDemographics(**person["basics"]) if person.get("basics") else None
        )

        def compare(rules):
            return (
                compare_criteria(
                    facts,
                    rules,
                    facts.total_work_months,
                    self.today,
                    strict=True,
                    work_evidence=facts.work_evidence,
                    job_header=self.header,
                    demographics=demographics,
                )
                if rules
                else []
            )

        hard = compare(self.gates)
        state = qualification_decision(hard, self.expected)
        if state != RecommendationDecision.ELIGIBLE:
            entry["qualification"] = (
                "conflict"
                if state == RecommendationDecision.EXCLUDED
                else "insufficient"
            )
            return
        entry["qualification"] = (
            "allowed_unknown"
            if any(r.state == "unknown" for r in hard)
            else "confirmed"
        )
        entry["hard"] = [r.model_dump(mode="json") for r in hard]
        entry["profile_version"] = person["profile_version"]
        entry["evidence_version"] = person["source_key"]
        from app.services.recommendation.evidence_rules import EventChecks

        events = EventChecks(person, self.today)
        raw = events.passages
        grouped = defaultdict(list)
        for result in compare(self.soft):
            grouped[result.requirement_id].append(result)
        fixed = {}
        for key, item in self.items.items():
            if item.get("reference_inactive"):
                fixed[key] = finding("unknown", item["reason"])
                continue
            result = _structured(person, facts, self.header, self.today, item, raw)
            if (
                not result
                and len(grouped[key]) == 1
                and not {"work", "project"}.intersection(item["sections"])
            ):
                result = _exact(grouped[key][0], item)
            if not result and (
                item["scoped_years"]
                or item["kind"] in {"school_tier", "major"}
                or item.get("fact_code") in {"BASIC.SCHOOL", "BASIC.EDU_MAJOR"}
            ):
                result = finding("unknown", "缺少可用目录、标准编码或可核验时长")
            fixed[key] = events.check(item, result)
        entry["proposals"] = list(events.proposals.values())
        return fixed
