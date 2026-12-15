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
    return result.outerjoin(
        basic, and_(basic.c.resume_id == r.id, basic.c.is_deleted == 0)
    )


def _legacy_region_path(code):
    leaf, parent, root = (_REGION.alias() for _ in range(3))
    separator = literal("/")
    return (
        select(
            case(
                (
                    and_(leaf.c.level_no == 1, leaf.c.parent_code.is_(None)),
                    leaf.c.region_name,
                ),
                (
                    and_(parent.c.level_no == 1, parent.c.parent_code.is_(None)),
                    parent.c.region_name + separator + leaf.c.region_name,
                ),
                (
                    and_(root.c.level_no == 1, root.c.parent_code.is_(None)),
                    root.c.region_name
                    + separator
                    + parent.c.region_name
                    + separator
                    + leaf.c.region_name,
                ),
            )
        )
        .select_from(
            leaf.outerjoin(
                parent,
                and_(
                    parent.c.region_code == leaf.c.parent_code,
                    parent.c.level_no < leaf.c.level_no,
                    parent.c.state == 1,
                    parent.c.is_deleted == 0,
                ),
            ).outerjoin(
                root,
                and_(
                    root.c.region_code == parent.c.parent_code,
                    root.c.level_no < parent.c.level_no,
                    root.c.state == 1,
                    root.c.is_deleted == 0,
                ),
            )
        )
        .where(leaf.c.region_code == code, leaf.c.state == 1, leaf.c.is_deleted == 0)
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
