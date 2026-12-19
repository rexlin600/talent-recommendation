"""Render the four owned ER diagrams from baseline MySQL DDL in the classic ER style."""

from __future__ import annotations

import argparse
import re
from collections import defaultdict
from dataclasses import dataclass
from html import escape
from pathlib import Path

DOCS = Path(__file__).resolve().parents[3] / "docs"
SCHEMA = DOCS / "schema"
SQL_TABLE = re.compile(
    r"^CREATE TABLE `?(\w+)`? \(\n(.*?)^\)\s*ENGINE=", re.MULTILINE | re.DOTALL
)
SQL_COLUMN = re.compile(
    r"(?im)^(?:  |\t)`?(\w+)`? ([A-Z]+(?:\([\d,]+\))?(?: UNSIGNED)?)(?=[ ,\n])"
)
SQL_KEY = re.compile(r"(?m)^(?:  |\t)(PRIMARY KEY|UNIQUE KEY `?\w+`?) \(([^)]*)\)")
PALETTE = {
    "blue": ("#f5f9ff", "#bfdbfe", "#dbeafe", "#1e40af"),
    "teal": ("#f5faf9", "#c7e2de", "#dcefeb", "#115e59"),
    "violet": ("#faf8ff", "#ddd6fe", "#ede9fe", "#5b21b6"),
    "green": ("#f5faf6", "#c7e3ce", "#dcf0e0", "#27633b"),
    "amber": ("#fdf7ed", "#e6c89d", "#f9e8cc", "#754820"),
    "gray": ("#f8fafc", "#dbe2e9", "#edf2f7", "#334155"),
}
STYLE = """
    text { font-family: "Helvetica Neue", Helvetica, Arial, "PingFang SC", "Microsoft YaHei", "Noto Sans CJK SC", sans-serif; }
    .title, .table, .column { fill: #111827; }
    .title { font-size: 34px; font-weight: 700; }
    .subtitle { font-size: 15px; fill: #475569; }
    .table, .column, .type, .unique, .cardinality { font-family: "SFMono-Regular", Menlo, Consolas, "Liberation Mono", monospace; }
    .table { font-size: 15px; font-weight: 700; }
    .caption { font-size: 12px; font-weight: 600; }
    .column, .type, .unique { font-size: 12px; }
    .type, .source { fill: #475569; }
    .pk { font-weight: 700; text-decoration: underline; }
    .ref, .cardinality { fill: #1e40af; }
    .cardinality { font-size: 12px; font-weight: 600; paint-order: stroke; stroke: white; stroke-width: 4px; stroke-linejoin: round; }
    .note { font-size: 12px; fill: #334155; }
    .source { font-size: 13px; }
    .pk-tag, .uk-tag { font-size: 10px; font-weight: 700; fill: #1e40af; }
    .logic, .physical { fill: none; stroke: #577394; stroke-width: 1.6; stroke-linecap: round; }
    .logic { stroke-dasharray: 4 4; }
    .group-title { font-size: 18px; font-weight: 700; }
    .group-detail { font-size: 14px; fill: #475569; }
"""
CARDS = {
    "resume": (
        "来源文档",
        "id channel_code platform_code source_key file_id sha256 status",
    ),
    "resume_archive_state": (
        "独立档案流程状态",
        "resume_id revision confirmed_at profile_parse_task_id portrait_knowledge_snapshot manual_profile_protection backfill_review_task_id identity_match_allowed",
    ),
    "resume_basic": (
        "基本信息 · 联系方式密文",
        "id resume_id name gender_code birth_year birth_month ethnicity current_location work_duration_years native_place political_status contact_entries self_evaluation",
    ),
    "resume_intent": (
        "求职意向",
        "id resume_id expected_industry expected_title expected_city salary_text salary_min salary_max notice_period_days",
    ),
    "resume_education": (
        "教育经历",
        "id resume_id start_date end_date school_name major_name degree_name education_level is_full_time is_unified_admission activity_description",
    ),
    "resume_work_experience": (
        "工作经历",
        "id resume_id start_date end_date company_name department_name position_title role_name team_size employment_type work_city responsibilities work_content work_achievements",
    ),
    "resume_project_experience": (
        "项目经历",
        "id resume_id work_experience_id start_date end_date project_name position_title role_name tech_stack project_content project_achievements",
    ),
    "resume_award": (
        "奖项与证书",
        "id resume_id kind award_name issuer_name perpetual awarded_on valid_from valid_until certificate_id",
    ),
    "resume_language": (
        "语言证据 · 画像使用",
        "id resume_id language_name ability_name proficiency_code valid_until",
    ),
    "resume_skill": (
        "技能与经验",
        "id resume_id concept_code skill_name proficiency_code source_proficiency_code",
    ),
    "resume_link": (
        "个人作品与附件",
        "id resume_id link_type title file_id file_name url",
    ),
    "job": (
        "岗位主表",
        "id status source_system source_job_key current_input_id parse_snapshot_id facts_token confirmed_at",
    ),
    "job_basic": (
        "基本信息与招聘计划",
        "id job_id title company_name industry_name title_concept_code industry_concept_code urgency recruitment_purpose employment_type work_mode position_coefficient performance_coefficient planned_headcount open_headcount expected_start_date recruiting_started_on recruiting_ends_on",
    ),
    "job_duty": (
        "岗位职责",
        "id job_id summary_text responsibilities work_context job_notes",
    ),
    "job_qualification": (
        "任职资格",
        "id job_id qualification_summary qualifications qualification_notes",
    ),
    "job_work_content": (
        "工作内容",
        "id job_id content_summary content_items content_notes",
    ),
    "job_work_time": (
        "工作时间",
        "id job_id schedule_text start_time end_time break_text rest_text",
    ),
    "job_work_address": (
        "工作地址 · 支持多条",
        "id job_id province_name city_name district_name address_detail location_text",
    ),
    "job_compensation": (
        "薪酬与福利",
        "id job_id salary_min salary_max salary_currency salary_period benefits salary_notes benefit_notes",
    ),
    "job_interview": (
        "面试流程",
        "id job_id round_no mode contact_id location_text schedule_text feedback_time materials notes",
    ),
    "job_contact": (
        "招聘联系人 · 联系方式密文",
        "id job_id interview_round_no contact_type name department role_name phone_ciphertext wechat_ciphertext email_ciphertext notes",
    ),
    "job_onboarding": ("入职清单", "id job_id need_offer items notes"),
    "job_plan": (
        "试用、试岗与培训",
        "id job_id stage_type duration_value duration_unit pay_description off_job_training assessment_items assessment_text notes",
    ),
    "job_portrait": ("岗位画像 · 发布版本", "id job_id facts_token change_token state"),
    "job_portrait_requirement": (
        "条件 · 硬性 / 优先 / 加分",
        "id job_profile_id portrait_token kind facet_code tier label group_operator enabled priority",
    ),
    "job_portrait_requirement_term": (
        "条件子项 · 比较面与阈值",
        "id requirement_id facet_code catalog concept_ref min_proficiency_code recency_months unit",
    ),
    "job_portrait_requirement_evidence": (
        "条件原文证据",
        "id requirement_id source_table source_id source_field quote",
    ),
    "talent": (
        "人才主档",
        "id resume_primary_id state job_search_status do_not_contact",
    ),
    "talent_resume": (
        "简历的当前与历史归属",
        "id talent_id resume_id bind_method bind_reason",
    ),
    "talent_identity": (
        "身份指纹",
        "id talent_id key_type key_variant key_hash source_type source_record_id",
    ),
    "talent_match_candidate": (
        "绑定记录 · 待审核 / 已绑定 / 已拒绝",
        "id resume_id talent_id status bind_type score reviewed_by reviewed_at",
    ),
    "talent_contact_preference": (
        "联系权限 · 独立维护",
        "talent_id consent_status consent_at",
    ),
    "talent_portrait": (
        "人才画像",
        "id talent_id published_resume_id published_resume_revision state profile_version",
    ),
    "talent_portrait_signal": (
        "职业信号",
        "id profile_id profile_version facet_code signal_type value_code details_json",
    ),
    "talent_portrait_finding": (
        "优势与风险提示",
        "id profile_id profile_version finding_type verdict title finding_text",
    ),
    "talent_portrait_supplement": (
        "补充事实采纳",
        "id talent_id source_resume_id source_record_id source_type supplement_type",
    ),
    "talent_portrait_evidence": (
        "画像事实证据",
        "id profile_id profile_version source_resume_id source_record_id source_type parse_snapshot_id redacted_snippet",
    ),
    "parse_task": (
        "共用解析批次 · 1 简历、2 岗位",
        "id batch_type batch_key batch_label submitted_at batch_status total_count succeeded_count failed_count",
    ),
    "parse_snapshot": (
        "共用解析快照 · 每次尝试一行",
        "id batch_type parse_task_id instance_id input_id file_id file_name sha256 raw_text parsed_json status started_at finished_at failure_code failure_reason",
    ),
    "sys_operation_log": (
        "业务对象操作历史",
        "id domain subject_id action reason created_by created_at",
    ),
}


@dataclass
class SchemaTable:
    file: str
    columns: dict
    primary: set[str]
    uniques: list[str]


def read_tables():
    tables = {}
    for file in sorted(SCHEMA.glob("*.sql")):
        for name, sql in SQL_TABLE.findall(file.read_text()):
            matches = [
                m
                for m in SQL_COLUMN.finditer(sql)
                if m[1]
                not in {
                    "PRIMARY",
                    "UNIQUE",
                    "KEY",
                    "INDEX",
                    "CHECK",
                    "CONSTRAINT",
                    "FOREIGN",
                }
            ]
            columns = {}
            for i, m in enumerate(matches):
                line = sql[
                    m.end() : matches[i + 1].start()
                    if i + 1 < len(matches)
                    else len(sql)
                ]
                # A declaration may wrap; indexes and checks are never considered part of it.
                line = re.split(
                    r",\n|\n  (?:PRIMARY|UNIQUE|KEY|INDEX|CHECK|CONSTRAINT|FOREIGN) ",
                    line,
                    1,
                )[0]
                comment = re.search(r"COMMENT '((?:[^']|'')*)'", line)
                columns[m[1]] = (
                    m[2].upper(),
                    not re.search(r"\bNOT NULL\b", line),
                    comment[1].replace("''", "'") if comment else "",
                )
            keys = SQL_KEY.findall(sql)
            primary = set(
                next(
                    (
                        c.replace("`", "").replace(" ", "").split(",")
                        for t, c in keys
                        if t == "PRIMARY KEY"
                    ),
                    [],
                )
            )
            uniques = [c.replace("`", "") for t, c in keys if t.startswith("UNIQUE")]
            for col in primary:
                if col in columns:
                    kind, _, comment = columns[col]
                    columns[col] = (kind, False, comment)
            tables[name] = SchemaTable(file.name, columns, primary, uniques)
    return tables


@dataclass
class Node:
    name: str
    x: int
    y: int
    w: int
    h: int

    @property
    def right(self):
        return self.x + self.w

    @property
    def bottom(self):
        return self.y + self.h

    @property
    def cx(self):
        return self.x + self.w // 2


class Diagram:
    def __init__(self, title, subtitle, width, tables, background="#ffffff"):
        self.title, self.subtitle, self.width, self.tables = (
            title,
            subtitle,
            width,
            tables,
        )
        self.background = background
        self.groups, self.edges, self.labels, self.entities = [], [], [], []
        self.segments = defaultdict(list)
        self.has_compact_cards = False
        self.bottom = 110

    def group(self, id_, x, y, w, h, title, detail, theme, *, mark_background=False):
        bg, stroke, _, ink = PALETTE[theme]
        role = ' data-graph-role="background"' if mark_background else ""
        self.bottom = max(self.bottom, y + h)
        self.groups.append(
            f'<g id="{id_}" data-graph-role="container" data-graph-bounds="{x} {y} {x + w} {y + h}">'
            f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="12" fill="{bg}" stroke="{stroke}"{role}/>'
            f'<text x="{x + 22}" y="{y + 28}" class="group-title" fill="{ink}">{escape(title)}</text>'
            f'<text x="{x + 22}" y="{y + 50}" class="group-detail">{escape(detail)}</text></g>'
        )

    def card(
        self, name, x, y, w, category, theme, *, external=False, fields=None, notes=None
    ):
        table = self.tables[name]
        caption, declared = CARDS[name]
        selected = (fields or declared).split()
        # Join keys must be shown even if other fields are reduced to fit.
        actual = selected
        related = {
            "id",
            "resume_id",
            "job_id",
            "talent_id",
            "parse_task_id",
            "instance_id",
            "requirement_id",
            "portrait_id",
            "job_profile_id",
            "parse_snapshot_id",
            "subject_id",
        }
        absent = set(actual) - table.columns.keys()
        if not actual or absent:
            raise ValueError(f"{name}: invalid configured columns: {sorted(absent)}")
        uniques = [
            uk
            for uk in table.uniques
            if all(c in actual for c in uk.replace(" ", "").split(","))
        ][:1]
        spacing = 27 if notes else 17
        h = 60 + len(actual) * spacing + (23 if uniques else 0)
        n = Node(name, x, y, w, h)
        _, _, header, ink = PALETTE[theme]
        self.bottom = max(self.bottom, n.bottom)
        local = "external" if external else "local"
        compact = w <= 330
        self.has_compact_cards |= compact
        card_class = ' class="compact"' if compact else ""
        column_x = x + (35 if compact else 42)
        parts = [
            f'<g id="{name}"{card_class} data-graph-role="node" data-node-id="{name}" data-graph-bounds="{x} {y} {n.right} {n.bottom}" data-section="{category}" data-schema="{escape(table.file)}" data-domain="{local}">',
            f"<title>{escape(name + ' · ' + caption)}</title>",
            f'<rect x="{x}" y="{y}" width="{w}" height="{h}" fill="#ffffff" rx="8"/>',
            f'<path d="M {x} {y + 46} V {y + 8} Q {x} {y} {x + 8} {y} H {n.right - 8} Q {n.right} {y} {n.right} {y + 8} V {y + 46} Z" fill="{header}"/>',
            f'<rect x="{x}" y="{y}" width="{w}" height="{h}" fill="none" stroke="#d1d5db" stroke-width="1.5" rx="8"/>',
            f'<line x1="{x + 1}" y1="{y + 46}" x2="{n.right - 1}" y2="{y + 46}" stroke="#e2e8f0"/>',
            f'<text x="{x + 15}" y="{y + 21}" class="table">{name}</text>',
            f'<text x="{x + 15}" y="{y + 37}" class="caption" fill="{ink}">{escape(caption)}</text>',
        ]
        for i, key in enumerate(actual):
            kind, nullable, comment = table.columns[key]
            baseline = y + 65 + i * spacing
            kind = escape(kind + (" ?" if nullable else ""))
            style = (
                "column pk"
                if key in table.primary
                else "column ref"
                if key in related or key.endswith("_id")
                else "column"
            )
            if key in table.primary:
                parts.append(
                    f'<text x="{x + 15}" y="{baseline}" class="pk-tag">PK</text>'
                )
            if notes:
                comment = notes[key]
                parts.append(
                    f'<text x="{x + 218}" y="{baseline}" class="note">{escape(comment)}</text>'
                )
            tooltip = f"<title>{escape(comment)}</title>" if comment else ""
            parts.append(
                f'<text x="{column_x}" y="{baseline}" class="{style}" data-column="{key}" data-nullable="{str(nullable).lower()}">{tooltip}{key}</text>'
            )
            parts.append(
                f'<text x="{n.right - 15}" y="{baseline}" text-anchor="end" class="type">{kind}</text>'
            )
        if uniques:
            yy = n.bottom - 10
            parts.extend(
                [
                    f'<line x1="{x + 15}" y1="{yy - 14}" x2="{n.right - 15}" y2="{yy - 14}" stroke="#e2e8f0"/>',
                    f'<text x="{x + 15}" y="{yy}" class="uk-tag">UK</text>',
                    f'<text x="{column_x}" y="{yy}" class="unique">{escape(uniques[0])}</text>',
                ]
            )
        self.entities.append("".join(parts) + "</g>")
        return n

    def edge(
        self,
        source,
        target,
        field,
        points,
        count="0..*",
        origin="1",
        solid=False,
        label=True,
    ):
        self.bottom = max(self.bottom, *[y for x, y in points])
        d = "M " + " L ".join(f"{x} {y}" for x, y in points)
        id_ = f"{source.name}--{target.name}--{field}"
        style = "physical" if solid else "logic"
        for (x1, y1), (x2, y2) in zip(points, points[1:]):  # noqa: RUF007 (macOS Python 3.9)
            if (x1, y1) == (x2, y2):
                continue
            if x1 == x2:
                self.segments[style, "V", x1].append(tuple(sorted((y1, y2))))
            elif y1 == y2:
                self.segments[style, "H", y1].append(tuple(sorted((x1, x2))))
            else:
                raise ValueError(f"{id_}: diagonal relation")
        self.edges.append(
            f'<path id="{id_}" d="{d}" visibility="hidden" data-graph-role="edge" data-source="{source.name}" data-target="{target.name}" data-relation-field="{field}" data-source-cardinality="{origin}" data-target-cardinality="{count}"/>'
        )
        if label:
            (x, y), (last_x, last_y) = points[-2:]
            if x == last_x:
                tx, ty, anchor = (
                    last_x + 7,
                    last_y + (-8 if y < last_y else 16),
                    "start",
                )
            else:
                tx, ty, anchor = (
                    last_x + (-8 if x < last_x else 8),
                    last_y - 7,
                    ("end" if x < last_x else "start"),
                )
            self.labels.append(
                f'<text x="{tx}" y="{ty}" class="cardinality" data-graph-role="label" data-owner="{id_}" text-anchor="{anchor}">{count}</text>'
            )

    def direct(self, a, b, field, y, count="0..*", **kwargs):
        left = a.x < b.x
        self.edge(
            a,
            b,
            field,
            [(a.right if left else a.x, y), (b.x if left else b.right, y)],
            count,
            **kwargs,
        )

    def wires(self):
        """Draw overlapping logical paths once, without sacrificing per-edge metadata."""
        layer = []
        for (style, direction, coordinate), ranges in sorted(self.segments.items()):
            merged = []
            for start, end in sorted(ranges):
                if merged and start <= merged[-1][1]:
                    merged[-1][1] = max(merged[-1][1], end)
                else:
                    merged.append([start, end])
            for start, end in merged:
                x1, y1, x2, y2 = (
                    (coordinate, start, coordinate, end)
                    if direction == "V"
                    else (start, coordinate, end, coordinate)
                )
                layer.append(
                    f'<line x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}" class="{style}"/>'
                )
        return '<g id="relation-wires" aria-hidden="true">' + "".join(layer) + "</g>"

    def content(self):
        h = self.bottom + 82
        styles = STYLE
        if self.has_compact_cards:
            styles += "    .compact .column, .compact .type, .compact .unique { font-size: 11px; }\n"
        blocks = "\n".join(
            "  " + item
            for item in [
                *self.groups,
                self.wires(),
                *self.edges,
                *self.entities,
                *self.labels,
            ]
        )
        return f'''<svg xmlns="http://www.w3.org/2000/svg" role="img" aria-labelledby="diagram-title diagram-desc" data-style-id="1" data-diagram-type="er" data-quality-profile="standard" viewBox="0 0 {self.width} {h}" width="{self.width}" height="{h}">
  <title id="diagram-title">{escape(self.title)}</title>
  <desc id="diagram-desc">{escape(self.subtitle)}。表与字段来自基准 DDL，保留关键字段、基数和逻辑关联。省略常规审计字段。</desc>
  <style>{styles}</style>
  <rect x="0" y="0" width="{self.width}" height="{h}" fill="{self.background}" data-graph-role="background"/>
  <g id="heading" data-graph-role="reserved">
    <text x="40" y="62" class="title">{escape(self.title)}</text>
    <text x="41" y="91" class="subtitle">{escape(self.subtitle)}</text>
  </g>
  <line x1="40" y1="110" x2="{self.width - 40}" y2="110" stroke="#e2e8f0"/>
{blocks}
  <g id="legend" data-graph-role="reserved">
    <line x1="42" y1="{h - 43}" x2="90" y2="{h - 43}" class="logic"/>
    <text x="101" y="{h - 39}" class="note">应用层逻辑关联</text>
    <line x1="228" y1="{h - 43}" x2="276" y2="{h - 43}" class="physical"/>
    <text x="287" y="{h - 39}" class="note">数据库外键</text>
    <text x="425" y="{h - 39}" class="note">PK 主键 · UK 唯一键 · ? 允许为空 · 1 / 0..1 / 0..* 基数</text>
    <text x="42" y="{h - 18}" class="source">字段定义：docs/schema/ · 展示关键字段，业务字段说明可悬停查看</text>
  </g>
</svg>
'''


def resume(t):
    g = Diagram("简历 ER 图", "上方读来源和解析，下方读简历明细", 2540, t)
    main = "resume-main"
    r = g.card("resume", 410, 184, 390, main, "blue")
    snapshot = g.card(
        "parse_snapshot",
        1338,
        184,
        438,
        main,
        "violet",
        external=True,
        fields="id batch_type parse_task_id instance_id status parsed_json evidence_context_id",
    )
    batch = g.card("parse_task", 1887, 184, 448, main, "violet", external=True)
    state = g.card("resume_archive_state", 865, 394, 435, main, "blue")
    # The top row is the principal relationship chain. Workflow state belongs
    # on a short, lower branch; it is not an intermediate parsing table.
    g.group(
        main,
        40,
        122,
        2456,
        state.bottom - 96,
        "简历主表与解析来源",
        "",
        "gray",
    )
    g.direct(r, snapshot, "instance_id", 252)
    g.direct(batch, snapshot, "parse_task_id", 252, solid=True)
    g.edge(
        r,
        state,
        "resume_id",
        [(r.right, 320), (830, 320), (830, 457), (state.x, 457)],
        "0..1",
    )
    g.edge(
        state,
        snapshot,
        "profile_parse_task_id",
        [(state.right, 461), (snapshot.cx, 461), (snapshot.cx, snapshot.bottom)],
        "0..1",
        origin="0..1",
    )

    # Seven lanes share one visible horizontal rail. The last two lanes each
    # carry two sibling tables, with the lower branch routed in the side gutter.
    details = "archive-details"
    columns = (
        ("resume_basic",),
        ("resume_intent",),
        ("resume_education",),
        ("resume_work_experience",),
        ("resume_project_experience",),
        ("resume_skill", "resume_language"),
        ("resume_award", "resume_link"),
    )
    top_y = state.bottom + 132
    rail_y = top_y - 30
    primary, support = [], []
    for i, tables in enumerate(columns):
        x = 67 + i * 350
        card = g.card(tables[0], x, top_y, 322, details, "teal")
        primary.append(card)
        if len(tables) > 1:
            support.append(g.card(tables[1], x, top_y + 285, 322, details, "teal"))

    gy = top_y - 87
    g.group(
        details,
        40,
        gy,
        2456,
        max(n.bottom for n in [*primary, *support]) + 24 - gy,
        "当前档案明细",
        "同一份简历的明细均从 resume_id 干线分出。",
        "teal",
    )
    for n in primary:
        g.edge(
            r,
            n,
            "resume_id",
            [(r.cx, r.bottom), (r.cx, rail_y), (n.cx, rail_y), (n.cx, n.y)],
            "0..1" if n.name == "resume_basic" else "0..*",
        )
    for n in support:
        side_x = n.x - 13
        g.edge(
            r,
            n,
            "resume_id",
            [
                (r.cx, r.bottom),
                (r.cx, rail_y),
                (side_x, rail_y),
                (side_x, n.y + 67),
                (n.x, n.y + 67),
            ],
            label=False,
        )
    work, project = primary[3:5]
    g.direct(
        work, project, "work_experience_id", work.y + 111, origin="0..1", label=False
    )
    return g


def job(t):
    g = Diagram("岗位详情 ER 图", "上方读岗位和解析，下方读档案明细和画像规则", 2540, t)
    master, details, portrait = "job-main", "job-details", "portrait-domain"
    r = g.card("job", 410, 184, 425, master, "blue")
    snapshot = g.card(
        "parse_snapshot",
        1338,
        184,
        438,
        master,
        "violet",
        external=True,
        fields="id batch_type parse_task_id instance_id input_id attempt_no status quality_status parsed_json",
    )
    batch = g.card("parse_task", 1887, 184, 448, master, "violet", external=True)
    top_end = max(r.bottom, snapshot.bottom, batch.bottom) + 27
    g.group(
        master,
        40,
        122,
        2456,
        top_end - 122,
        "岗位主表与解析来源",
        "job.status 保存招聘状态。按 batch_type = 2 和当前输入查最新解析尝试。",
        "gray",
        mark_background=True,
    )
    g.direct(r, snapshot, "instance_id", 250)
    g.direct(r, snapshot, "parse_snapshot_id", 303, "0..1", origin="0..1")
    g.direct(batch, snapshot, "parse_task_id", 250, solid=True)

    top_y = top_end + 184
    core = g.card("job_basic", 100, top_y, 384, details, "blue")
    pay = g.card("job_compensation", 100, core.bottom + 52, 384, details, "blue")
    rows = []
    y = top_y
    names = (
        (
            "job_duty",
            "job_qualification",
            "job_work_content",
            "job_work_time",
            "job_work_address",
        ),
        ("job_contact", "job_interview", "job_onboarding", "job_plan"),
    )
    for keys in names:
        row = [
            g.card(key, 550 + i * 388, y, 338, details, "blue")
            for i, key in enumerate(keys)
        ]
        rows.append(row)
        y = max(n.bottom for n in row) + 60
    end = max(y - 60, pay.bottom)
    gy = top_y - 82
    g.group(
        details,
        40,
        gy,
        2456,
        end + 26 - gy,
        "岗位档案",
        "各表按 job_id 关联岗位。",
        "blue",
        mark_background=True,
    )
    single = {
        name: "0..1"
        for name in (
            "job_duty",
            "job_qualification",
            "job_work_content",
            "job_work_time",
            "job_onboarding",
        )
    }
    # Keep the links from job distinct. Alternate top-row ports with the
    # gutters leading to the second row, in their physical left-to-right order.
    g.edge(
        r,
        core,
        "job_id",
        [
            (484, r.bottom),
            (484, top_end + 20),
            (core.cx, top_end + 20),
            (core.cx, top_y),
        ],
        "0..1",
    )
    g.edge(
        r,
        pay,
        "job_id",
        [
            (456, r.bottom),
            (456, top_end - 10),
            (30, top_end - 10),
            (30, pay.y + 72),
            (pay.x, pay.y + 72),
        ],
        "0..1",
    )
    for i, upper in enumerate(rows[0]):
        x = 548 + 68 * i
        y = top_y - 26 - 36 * i
        g.edge(
            r,
            upper,
            "job_id",
            [(x, r.bottom), (x, y), (upper.cx, y), (upper.cx, top_y)],
            single.get(upper.name, "0..*"),
        )
        if i < len(rows[1]):
            lower = rows[1][i]
            gutter = upper.x - 36 if i == 0 else upper.x - 25
            points = (
                [(gutter, r.bottom)]
                if not i
                else [(x - 34, r.bottom), (x - 34, y + 18), (gutter, y + 18)]
            )
            points.extend(
                [(gutter, lower.y - 26), (lower.cx, lower.y - 26), (lower.cx, lower.y)]
            )
            g.edge(r, lower, "job_id", points, single.get(lower.name, "0..*"))
    contact, interview = rows[1][:2]
    g.direct(contact, interview, "contact_id", contact.y + 112, origin="0..1")

    lower_y = end + 142
    p = g.card("job_portrait", 280, lower_y, 410, portrait, "amber")
    req = g.card("job_portrait_requirement", 758, lower_y, 451, portrait, "amber")
    term = g.card(
        "job_portrait_requirement_term", 1280, lower_y, 470, portrait, "amber"
    )
    evidence = g.card(
        "job_portrait_requirement_evidence", 1823, lower_y, 495, portrait, "amber"
    )
    g.group(
        portrait,
        40,
        lower_y - 88,
        2456,
        max(n.bottom for n in (p, req, term, evidence)) - lower_y + 118,
        "岗位画像与推荐条件",
        "画像发布后，按版本读取硬性、优先和加分条件及原文证据。",
        "amber",
        mark_background=True,
    )
    anchor = r.x + 18
    g.edge(
        r,
        p,
        "job_id",
        [
            (anchor, r.bottom),
            (anchor, top_end - 28),
            (12, top_end - 28),
            (12, lower_y + 76),
            (p.x, lower_y + 76),
        ],
        "0..1",
    )
    g.direct(p, req, "job_profile_id", lower_y + 76)
    g.direct(req, term, "requirement_id", lower_y + 98)
    g.edge(
        req,
        evidence,
        "requirement_id",
        [
            (req.cx, req.y),
            (req.cx, req.y - 20),
            (evidence.cx, evidence.y - 20),
            (evidence.cx, evidence.y),
        ],
    )
    return g


def talent(t):
    g = Diagram(
        "人才 ER 图",
        "上方读简历、人才与画像的主关系，下方沿干线查归属、审核及证据。",
        2180,
        t,
    )
    main, identity, profile = "talent-main", "talent-identity", "portrait-domain"

    # Primary navigation: selected résumé and the sole current portrait both
    # attach directly to the talent anchor, not to a proposal or a detail row.
    resume = g.card(
        "resume",
        130,
        196,
        420,
        main,
        "green",
        external=True,
        fields="id channel_code source_key file_id sha256 status",
    )
    talent_card = g.card("talent", 820, 196, 450, main, "blue")
    portrait = g.card("talent_portrait", 1560, 196, 474, main, "violet")
    g.group(
        main,
        40,
        122,
        2100,
        max(resume.bottom, talent_card.bottom, portrait.bottom) - 104,
        "简历、人才与画像",
        "先看主简历与当前画像。",
        "gray",
    )
    g.direct(talent_card, resume, "resume_primary_id", 251, "0..1")
    g.direct(talent_card, portrait, "talent_id", 251, "0..1")

    # Lower rails are separate: résumé pointers, talent-owned bindings and
    # fingerprints, and the portrait's versioned children.
    state = g.card(
        "resume_archive_state",
        68,
        507,
        355,
        identity,
        "green",
        external=True,
        fields="resume_id revision confirmed_at profile_parse_task_id",
    )
    association = g.card("talent_resume", 474, 507, 355, identity, "teal")
    fingerprints = g.card("talent_identity", 880, 507, 369, identity, "teal")
    ledger = g.card("talent_match_candidate", 474, 793, 355, identity, "teal")
    consent = g.card("talent_contact_preference", 880, 793, 369, identity, "teal")
    signals = g.card("talent_portrait_signal", 1332, 507, 360, profile, "violet")
    finding = g.card("talent_portrait_finding", 1738, 507, 370, profile, "violet")
    supplement = g.card("talent_portrait_supplement", 1332, 793, 360, profile, "violet")
    evidence = g.card("talent_portrait_evidence", 1738, 793, 370, profile, "violet")
    lower_top = 422
    floor = max(ledger.bottom, evidence.bottom, supplement.bottom) + 28
    g.group(
        identity,
        40,
        lower_top,
        1237,
        floor - lower_top,
        "简历归属与身份",
        "档案状态、归属、审核与联系许可。",
        "teal",
    )
    g.group(
        profile,
        1303,
        lower_top,
        837,
        floor - lower_top,
        "画像与证据",
        "信号、结论和证据依附画像版本。",
        "violet",
    )

    # The middle column is the junction: résumé ports face left and
    # talent ports face right. Keep the two trunks apart from one another.
    rx, tx, resume_rail, talent_rail = resume.cx, talent_card.cx, 448, 854
    g.edge(
        resume,
        state,
        "resume_id",
        [(rx, resume.bottom), (rx, 484), (state.cx, 484), (state.cx, state.y)],
        "0..1",
    )
    for target in (association, ledger):
        port_y = target.y + 68
        g.edge(
            resume,
            target,
            "resume_id",
            [
                (rx, resume.bottom),
                (rx, 484),
                (resume_rail, 484),
                (resume_rail, port_y),
                (target.x, port_y),
            ],
        )
        g.edge(
            talent_card,
            target,
            "talent_id",
            [
                (tx, talent_card.bottom),
                (tx, 488),
                (talent_rail, 488),
                (talent_rail, port_y),
                (target.right, port_y),
            ],
            origin="0..1" if target == ledger else "1",
        )
    g.edge(
        talent_card,
        fingerprints,
        "talent_id",
        [
            (tx, talent_card.bottom),
            (tx, 488),
            (fingerprints.cx, 488),
            (fingerprints.cx, fingerprints.y),
        ],
    )
    g.edge(
        talent_card,
        consent,
        "talent_id",
        [
            (tx, talent_card.bottom),
            (tx, 488),
            (talent_rail, 488),
            (talent_rail, consent.y - 27),
            (consent.cx, consent.y - 27),
            (consent.cx, consent.y),
        ],
        "0..1",
    )
    # Supplements refer to talent directly. Route around the portrait group
    # so that their source is not mistaken for the profile-version rail.
    g.edge(
        talent_card,
        supplement,
        "talent_id",
        [
            (talent_card.right - 35, talent_card.bottom),
            (talent_card.right - 35, 396),
            (1289, 396),
            (1289, 746),
            (supplement.cx, 746),
            (supplement.cx, supplement.y),
        ],
    )
    px = portrait.cx
    for target in (signals, finding):
        g.edge(
            portrait,
            target,
            "profile_id",
            [(px, portrait.bottom), (px, 488), (target.cx, 488), (target.cx, target.y)],
        )
    g.edge(
        portrait,
        evidence,
        "profile_id",
        [
            (px, portrait.bottom),
            (px, 488),
            (2121, 488),
            (2121, 771),
            (evidence.cx, 771),
            (evidence.cx, evidence.y),
        ],
    )
    return g


def system(t):
    g = Diagram(
        "共用业务 ER 图",
        "简历与岗位共用解析批次和快照，操作流水按业务域和对象 ID 关联。",
        2380,
        t,
    )
    parse, subjects, logs = "parse-domain", "subjects", "operation-domain"
    g.group(
        parse,
        40,
        122,
        1060,
        500,
        "简历与岗位统一解析",
        "每个批次可包含多份输入，每次解析尝试保留一份快照。",
        "violet",
        mark_background=True,
    )
    g.group(
        subjects,
        1140,
        122,
        476,
        500,
        "业务对象",
        "快照的 instance_id 由批次类型确定。",
        "gray",
        mark_background=True,
    )
    g.group(
        logs,
        1656,
        122,
        684,
        500,
        "操作流水",
        "domain 区分业务域，subject_id 指向域内的对象。",
        "teal",
        mark_background=True,
    )
    batch = g.card("parse_task", 68, 256, 412, parse, "violet")
    snap = g.card("parse_snapshot", 594, 202, 440, parse, "violet")
    job = g.card(
        "job",
        1165,
        190,
        426,
        subjects,
        "gray",
        external=True,
        fields="id source_job_key parse_snapshot_id",
    )
    resume = g.card(
        "resume",
        1165,
        337,
        426,
        subjects,
        "gray",
        external=True,
        fields="id source_key status",
    )
    talent = g.card(
        "talent",
        1165,
        484,
        426,
        subjects,
        "gray",
        external=True,
        fields="id state resume_primary_id",
    )
    op = g.card(
        "sys_operation_log",
        1780,
        267,
        510,
        logs,
        "teal",
        notes={
            "id": "操作记录 ID",
            "domain": "业务域",
            "subject_id": "业务对象 ID",
            "action": "操作动作",
            "reason": "操作原因",
            "created_by": "操作人",
            "created_at": "操作时间",
        },
    )
    g.direct(batch, snap, "parse_task_id", 343, solid=True)
    g.direct(snap, job, "instance_id:job", 265, "0..1", origin="0..*")
    g.direct(snap, resume, "instance_id:resume", 405, "0..1", origin="0..*")
    g.direct(resume, op, "subject_id:resume", 405)
    for parent, start, end in ((job, 265, 338), (talent, 550, 473)):
        g.edge(
            parent,
            op,
            f"subject_id:{parent.name}",
            [(parent.right, start), (1690, start), (1690, end), (op.x, end)],
        )
    return g


CARDS.update(
    {
        "job_recommend_policy": (
            "岗位评分策略 · 每版一份明细",
            "id job_id policy_version policy_mode state match_points items condition_digest policy_digest rules_version",
        ),
        "recommend_window": (
            "每次推荐 · 同岗位同范围仅一个活动版",
            "id job_id scope_hash request_key batch_key job_facts_token job_portrait_token target_rev run_state active_slot lease_epoch lease_until next_check_at valid_until content_rev content_digest progress route_stats missing_parts scan_complete window_size",
        ),
        "recommend_window_item": (
            "合并去重成员 · 候补与待核也留存",
            "id window_id talent_id profile_version match_id decision position full_rank evidence_digest route_hits check_summary",
        ),
        "recommend_match": (
            "可复用的逐项核实与分值",
            "id job_id talent_id profile_version job_facts_token job_portrait_token policy_version calc_key check_digest score score_detail reason_summary assessed_on valid_until",
        ),
        "recommend_match_item": (
            "历史条件核验明细",
            "id window_item_id requirement_id facet_code verdict qualification result",
        ),
        "recommend_match_feedback": (
            "历史推荐反馈",
            "id window_item_id request_key requirement_id kind verdict reason",
        ),
    }
)


def recommend(t):
    if {k for k, v in t.items() if v.file == "4. schema_recommend.sql"} != {
        k for k in CARDS if k.startswith("recommend_")
    }:
        raise ValueError("Recommendation ER coverage differs from baseline")
    g = Diagram(
        "人才推荐 ER 图",
        "推荐窗口按名次分页，核实结论按证据复用。召回来源与个人事实分开保存。",
        2350,
        t,
    )
    group = "release"
    g.group(
        group,
        40,
        135,
        2270,
        566,
        "01　当前推荐　·　发布与读取",
        "岗位行串行分配目标版本。一次计算对应一个窗口，按人才去重。活动版的 position 对应前 200 名，full_rank 保留全部合格名次。",
        "blue",
        mark_background=True,
    )
    j = g.card(
        "job",
        68,
        226,
        380,
        group,
        "teal",
        external=True,
        fields="id status facts_token confirmed_at valid_until",
    )
    basic = g.card(
        "job_basic",
        68,
        449,
        380,
        group,
        "teal",
        external=True,
        fields="id job_id title title_concept_code industry_concept_code",
    )
    w = g.card("recommend_window", 502, 226, 415, group, "blue")
    i = g.card("recommend_window_item", 971, 226, 416, group, "blue")
    m = g.card("recommend_match", 1441, 226, 404, group, "green")
    p = g.card("talent_portrait", 1899, 226, 382, group, "teal", external=True)
    g.direct(j, w, "job_id", 310)
    g.direct(w, i, "window_id", 310)
    g.direct(m, i, "match_id", 370, "0..*", origin="0..1")
    g.direct(p, m, "talent_id+profile_version", 310)
    g.edge(j, basic, "job_id", [(j.cx, j.bottom), (j.cx, basic.y)], "0..1")
    group = "policy"
    g.group(
        group,
        40,
        733,
        907,
        417,
        "02　岗位依据　·　每岗每版",
        "items 保存核心、优先和加分明细。关键组与核实条件变化后重新校验。",
        "teal",
        mark_background=True,
    )
    profile = g.card("job_portrait", 68, 824, 380, group, "teal", external=True)
    policy = g.card("job_recommend_policy", 502, 824, 415, group, "teal", external=True)
    g.direct(profile, policy, "job_id+portrait_token", 913)
    g.edge(
        policy, w, "job_id+portrait_token", [(860, policy.y), (860, w.bottom)], "0..*"
    )
    group = "historical"
    g.group(
        group,
        970,
        733,
        1340,
        417,
        "03　历史引用　·　兼容旧版",
        "新规则读取 score_detail，反馈与已读回执存 ES。",
        "gray",
        mark_background=True,
    )
    details = g.card("recommend_match_item", 1010, 824, 580, group, "gray")
    feedback = g.card("recommend_match_feedback", 1682, 824, 580, group, "gray")
    g.edge(
        i,
        details,
        "window_item_id:rule",
        [(1310, i.bottom), (1310, 669), (1538, 669), (1538, details.y)],
        "0..*",
    )
    g.edge(
        i,
        feedback,
        "window_item_id:feedback",
        [(1350, i.bottom), (1350, 635), (feedback.cx, 635), (feedback.cx, feedback.y)],
        "0..*",
    )
    return g


RENDERS = {
    "人才推荐": recommend,
    "简历": resume,
    "职位": job,
    "人才": talent,
    "共用业务": system,
}


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--check", action="store_true")
    check = p.parse_args().check
    tables = read_tables()
    stale = []
    for domain, render in RENDERS.items():
        f = DOCS / "ER图" / f"{domain}ER图.svg"
        data = render(tables).content()
        if check:
            if f.read_text() != data:
                stale.append(f.name)
        else:
            f.write_text(data)
    if stale:
        p.exit(1, "ER diagrams out of date: " + ", ".join(stale) + "\n")


if __name__ == "__main__":
    main()
