"""Read candidate facts from the currently confirmed primary résumé."""

from sqlalchemy import String, and_, case, column, func, literal, select, table

from app.common.enums.resume_enums import ResumeStatus
from app.models.resume import resume, resume_archive_state, resume_basic
from app.models.talent import talent, talent_resume

_REGION = table(
    "kb_region",
    column("region_code", String),
    column("region_name", String),
    column("parent_code", String),
    column("level_no"),
    column("state"),
    column("is_deleted"),
)


def confirmed_resume(document=resume):
    r = document.c
    state = resume_archive_state.alias()
    return and_(
        r.is_deleted == 0,
        r.status != ResumeStatus.INVALID,
        select(state.c.resume_id)
        .where(state.c.resume_id == r.id, state.c.confirmed_at.is_not(None))
        .correlate(document)
        .exists(),
    )


def primary_resume_source(source=talent, *, document=resume, basic=resume_basic):
    """Keep talents with no current primary and suppress facts on stale pointers."""
    r, t = document.c, talent.c
    # Use a distinct binding alias even when the caller has already joined one.
    b = talent_resume.alias().c
    belongs_to_talent = (
        select(b.id)
        .where(b.talent_id == t.id, b.resume_id == r.id, b.is_deleted == 0)
        .correlate(talent, document)
        .exists()
    )
    result = source.outerjoin(
        document,
        and_(
            r.id == t.resume_primary_id, confirmed_resume(document), belongs_to_talent
        ),
    )
    if document is resume:
        result = result.outerjoin(
            resume_archive_state, resume_archive_state.c.resume_id == r.id
        )
    return result.outerjoin(basic, and_(basic.c.resume_id == r.id, basic.c.is_deleted == 0))


def _legacy_region_path(code):
    leaf, parent, root = (_REGION.alias() for _ in range(3))
    l, p, r = leaf.c, parent.c, root.c
    separator = literal("/")
    return (
        select(
            case(
                (and_(l.level_no == 1, l.parent_code.is_(None)), l.region_name),
                (
                    and_(p.level_no == 1, p.parent_code.is_(None)),
                    p.region_name + separator + l.region_name,
                ),
                (
                    and_(r.level_no == 1, r.parent_code.is_(None)),
                    r.region_name
                    + separator
                    + p.region_name
                    + separator
                    + l.region_name,
                ),
            )
        )
        .select_from(
            leaf.outerjoin(
                parent,
                and_(
                    p.region_code == l.parent_code,
                    p.level_no < l.level_no,
                    p.state == 1,
                    p.is_deleted == 0,
                ),
            ).outerjoin(
                root,
                and_(
                    r.region_code == p.parent_code,
                    r.level_no < p.level_no,
                    r.state == 1,
                    r.is_deleted == 0,
                ),
            )
        )
        .where(l.region_code == code, l.state == 1, l.is_deleted == 0)
        .correlate_except(leaf, parent, root)
        .scalar_subquery()
    )


def primary_resume_city(code, raw, recorded):
    snapshot = resume_archive_state.c.portrait_knowledge_snapshot
    # The region code sits in a dynamic JSON path keyed by its stored text code.
    path = literal('$."knowledge"."region_paths".') + func.json_quote(code)
    resolved = case(
        (snapshot.is_(None), _legacy_region_path(code)),
        else_=snapshot[path].as_string(),
    )
    return func.coalesce(
        func.nullif(resolved, ""), func.nullif(raw, ""), func.nullif(recorded, "")
    )
