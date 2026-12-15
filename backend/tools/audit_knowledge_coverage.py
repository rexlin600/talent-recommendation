"""Read-only aggregates of current skill publications. Never prints personal data."""

import json
from collections import Counter

from sqlalchemy import text

from app.core.config import Settings
from app.core.database.engine import database_engine
from app.core.search.indices import owner_id
from app.dao.knowledge.catalog import active_terms, catalog_table
from app.services.knowledge.alignment import vocabulary
from app.services.knowledge.fragments import visible_skills

JOB_FROM = """
FROM job_portrait p
JOIN job_portrait_requirement r ON r.job_profile_id=p.id AND r.portrait_token=p.change_token
 AND r.is_deleted=0 AND r.enabled=1
JOIN job_portrait_requirement_term t ON t.requirement_id=r.id AND t.is_deleted=0
WHERE p.is_deleted=0 AND p.state=3
"""


def coverage(c):
    report = {}
    report["jobs"] = [
        dict(row)
        for row in c.execute(
            text(
                """
        SELECT t.catalog, count(*) AS terms, count(t.concept_code) AS bound,
            count(if(t.min_proficiency_code>0,1,null)) AS graded,
            count(distinct if(t.concept_code IS NULL,null,p.job_id)) AS jobs_bound
        """
                + JOB_FROM
                + """
        AND t.catalog IN ('skill','industry','position','function') GROUP BY t.catalog
    """
            )
        ).mappings()
    ]
    report["talents"] = dict(
        c.execute(
            text("""
        SELECT count(*) AS facts, count(s.concept_code) AS bound,
            count(if(json_extract(s.details_json,'$.proficiencyCode')>0,1,null)) AS graded,
            count(distinct if(json_extract(s.details_json,'$.proficiencyCode')>0,p.talent_id,null)) AS graded_people,
            count(distinct if(s.concept_code is null,null,p.talent_id)) AS bound_people
        FROM talent_portrait p JOIN talent_portrait_signal s ON p.id=s.profile_id
          AND s.profile_version=p.profile_version AND s.is_deleted=0
        WHERE p.is_deleted=0 AND p.state=2 AND s.catalog_type='skill'
          AND s.signal_type='facet_fact' AND s.publish_status='published'
    """)
        )
        .mappings()
        .one()
    )
    report["resumes"] = dict(
        c.execute(
            text("""
        SELECT count(*) AS skills, count(s.concept_code) AS bound,
               count(if(s.proficiency_code>0,1,null)) AS graded
        FROM resume r JOIN resume_skill s ON s.resume_id=r.id AND s.is_deleted=0
        WHERE r.status=3 AND r.is_deleted=0
    """)
        )
        .mappings()
        .one()
    )
    archived = Counter()
    for owner in c.scalars(
        text("SELECT id FROM resume WHERE status=3 AND is_deleted=0")
    ):
        evidence = visible_skills(c, owner)
        archived["confirmed"] += 1
        archived["with_evidence"] += bool(evidence)
        archived["mentions"] += len(evidence)
        archived["graded_mentions"] += sum(
            bool(e["proficiency_code"]) for e in evidence
        )
    report["derived"] = dict(archived)
    report["skill_review"] = dict(
        c.execute(
            text("""
        SELECT subject_type,count(*) FROM audit_kb_mapping_occurrence
        WHERE is_active=1 AND status='pending' AND catalog='skill'
        GROUP BY subject_type
    """)
        )
        .tuples()
        .all()
    )
    spec, kb, _ = catalog_table("function")
    index = vocabulary(c, "function", spec, kb, active_terms(kb))
    duties = c.scalars(
        text(
            "SELECT t.label "
            + JOB_FROM
            + " AND t.catalog='function' AND t.concept_code IS NULL"
        )
    ).all()
    report["function_suggestions"] = sum(
        index.nearest("function", d) is not None for d in duties
    )
    report["skill_states"] = dict(
        c.execute(
            text(
                "SELECT state,count(*) FROM kb_skill WHERE is_deleted=0 GROUP BY state"
            )
        )
        .tuples()
        .all()
    )
    return report


def skill_barriers(settings):
    """Trace hard checks per skill candidate. Reasons may overlap within a pair."""
    from elasticsearch.helpers import scan

    from app.services.recommendation import es_live as live
    from app.services.recommendation.es_jobs import require_job
    from app.services.recommendation.es_store import online_store

    pairs = Counter(hard_rejected=0, hard_passed=0, occupation_rejected=0, qualified=0)
    reasons = Counter()
    with online_store(settings) as store:
        ready = scan(
            store.client,
            index=store.jobs,
            query={"query": {"exists": {"field": "skill_refs"}}, "_source": False},
        )
        for job in ready:
            document = require_job(store, owner_id(job["_id"]))
            matcher = live._Matcher(store, document)
            if not matcher.ready:
                continue
            pairs["jobs"] += 1
            rows = [
                p
                for p, _ in live._documents(
                    store, document, matcher.criteria, live.FunnelCounts(), True
                )
                if "skill" in p["channels"]
            ]
            if not rows:
                continue
            pairs["jobs_with_candidates"] += 1
            kinds = {r.requirement_id: r.kind for r in matcher.criteria}
            for source in live.read_proofs(store, rows):
                facts = live._FACTS.validate_python(source["facts"])
                basics = (
                    live.PublishedDemographics(**source["basics"])
                    if source.get("basics")
                    else None
                )
                results = live.compare_criteria(
                    facts,
                    matcher.criteria,
                    facts.total_work_months,
                    store.today,
                    strict=True,
                    work_evidence=facts.work_evidence,
                    job_header=matcher.header,
                    demographics=basics,
                )
                failures = {
                    (kinds.get(r.requirement_id, "other"), r.state)
                    for r in results
                    if r.required
                    and live.qualification_decision([r])
                    != live.RecommendationDecision.ELIGIBLE
                }
                reasons.update(f"{kind}.{state}" for kind, state in failures)
                pairs["candidates"] += 1
                if any(
                    r.required
                    and r.allow_unknown
                    and r.state == "unknown"
                    and kinds.get(r.requirement_id) == "candidate_stage"
                    for r in results
                ):
                    pairs["stage_unknown_allowed"] += 1
                if (
                    live.qualification_decision(results, matcher.expected)
                    != live.RecommendationDecision.ELIGIBLE
                ):
                    pairs["hard_rejected"] += 1
                else:
                    pairs["hard_passed"] += 1
                    if live.occupation_relevance(
                        matcher.header,
                        facts,
                        results,
                        practices=source.get("practices"),
                    ):
                        pairs["qualified"] += 1
                    else:
                        pairs["occupation_rejected"] += 1
                if {kind for kind, state in failures} == {"skill"}:
                    pairs["skill_only"] += 1
    return {"pairs": pairs, "overlapping_checks": reasons}


if __name__ == "__main__":
    import argparse

    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--barriers",
        action="store_true",
        help="Also read Elasticsearch and count hard checks on the skill route",
    )
    args = parser.parse_args()
    with database_engine(Settings()).connect() as connection:
        connection.exec_driver_sql(
            "START TRANSACTION WITH CONSISTENT SNAPSHOT, READ ONLY"
        )
        report = coverage(connection)
    if args.barriers:
        report["barriers"] = skill_barriers(Settings())
    print(json.dumps(report))
