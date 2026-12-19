"""Job writes are serialized by locking the parent job before reading versions."""

from sqlalchemy import select

from app.common.util.database_util import actor_fields, database_now, one
from app.core.search.events import changed
from app.dao.job.requirements import read_job_requirements_version
from app.exception.error_codes import ErrorCode
from app.exception.errors import BusinessError
from app.models.job import job_basic, job_duty, job_work_content
from app.models.job import job_recommend_policy as table
from app.services.job.portrait.scoring import digest, score_policy


def duty_lines(conn, job_id, rows):
    """Use the same adopted source, section boundaries and privacy rules as publication."""
    from app.common.util.search_document import Redactor
    from app.services.job.search import _duties_by_source

    archive = {}
    for name, table_ in (
        ("basic", job_basic),
        ("duty", job_duty),
        ("content", job_work_content),
    ):
        archive[name] = (
            one(
                conn,
                select(table_).where(
                    table_.c.job_id == job_id, table_.c.is_deleted == 0
                ),
            )
            or {}
        )
    title = archive["basic"].get("title")
    roles = {r["label"] for r in rows if r["kind"] == "role"} | {title}
    scrub = Redactor([archive["basic"].get("company_name")]).scrub
    return [
        dict(line, job_title=scrub(title) or "")
        for line in _duties_by_source(archive, title, roles, scrub)
    ]


def latest(conn, job_id):
    c = table.c
    return one(
        conn,
        select(table)
        .where(c.job_id == job_id, c.is_deleted == 0)
        .order_by(c.policy_version.desc())
        .limit(1),
    )


def previous_allocations(conn, job_id):
    """Find the last confirmed split even after several pending rebinds."""
    c = table.c
    prior = one(
        conn,
        select(c.match_points, c["items"])
        .where(
            c.job_id == job_id,
            c.is_deleted == 0,
            c.policy_mode == "custom",
            c.state == "active",
        )
        .order_by(c.policy_version.desc())
        .limit(1),
    )
    if not prior:
        return []
    items = prior["items"]
    result = []
    if not any(i["tier"] == "core" for i in items):
        result.append({"label": "原岗位匹配度", "points": prior["match_points"]})
    return [*result, *({"label": i["label"], "points": i["points"]} for i in items)]


def _append(
    conn,
    job_id,
    profile_id,
    token,
    facts_token,
    previous,
    policy,
    actor,
    request_id,
    request_digest,
):
    conn.execute(
        table.insert().values(
            job_id=job_id,
            job_profile_id=profile_id,
            portrait_token=token,
            facts_token=facts_token,
            parent_policy_id=previous["id"] if previous else None,
            policy_version=policy["version"],
            policy_mode=policy["mode"],
            state=policy["state"],
            match_points=policy["match_points"],
            items=policy["items"],
            rules_version=policy["rules_version"],
            condition_digest=bytes.fromhex(policy["condition_digest"]),
            policy_digest=bytes.fromhex(policy["policy_digest"]),
            request_id=request_id,
            request_digest=bytes.fromhex(request_digest),
            effective_at=database_now(conn) if policy["state"] == "active" else None,
            **actor_fields(actor),
        )
    )
    changed(conn, "job", job_id)


def rebind(conn, job_id, profile_id, token, facts_token, actor):
    prior = latest(conn, job_id)
    if not prior or prior["portrait_token"] == token:
        return
    rows = read_job_requirements_version(conn, profile_id, token)
    new = score_policy(
        rows,
        prior,
        duties=duty_lines(conn, job_id, rows),
        version=prior["policy_version"] + 1,
    )
    _append(
        conn,
        job_id,
        profile_id,
        token,
        facts_token,
        prior,
        new,
        actor,
        "portrait:" + token,
        digest([job_id, token, prior["policy_version"]]),
    )


def save(conn, job_id, profile, body, actor):
    request_digest = digest(body.model_dump(mode="json"))
    existing = one(
        conn,
        select(table.c.request_digest).where(
            table.c.job_id == job_id, table.c.request_id == body.request_id
        ),
    )
    if existing:
        if existing["request_digest"] != bytes.fromhex(request_digest):
            raise BusinessError(
                ErrorCode.VERSION_CONFLICT, "该保存请求已使用，请重新读取评分配置。"
            )
        return False
    prior = latest(conn, job_id)
    version = prior["policy_version"] if prior else 0
    if (
        not profile
        or not profile["change_token"]
        or profile["change_token"] != body.expected_portrait_token
        or version != body.expected_policy_version
    ):
        raise BusinessError(
            ErrorCode.VERSION_CONFLICT, "岗位画像或评分规则已更新，请重新读取。"
        )
    rows = read_job_requirements_version(conn, profile["id"], profile["change_token"])
    from app.services.job.portrait.scoring import migration_review

    if migration_review(rows, profile["change_token"]):
        raise BusinessError(ErrorCode.VERSION_CONFLICT, "请先确认历史硬条件迁移。")
    try:
        new = score_policy(
            rows,
            prior,
            version=version + 1,
            match_points=body.match_points,
            duties=duty_lines(conn, job_id, rows),
            checks={
                item.requirement_id: item.check.model_dump(mode="json")
                if item.check
                else None
                for item in body.items
                if item.requirement_id.startswith("core-")
                and "check" in item.model_fields_set
            },
            assignments={item.requirement_id: item.points for item in body.items},
        )
    except ValueError as e:
        raise BusinessError(ErrorCode.INVALID_REQUEST, str(e)) from e
    _append(
        conn,
        job_id,
        profile["id"],
        profile["change_token"],
        profile["facts_token"],
        prior,
        new,
        actor,
        body.request_id,
        request_digest,
    )
    return True
