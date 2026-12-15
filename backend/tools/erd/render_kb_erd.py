"""Render docs/ER图/知识库ER图.svg from the baseline DDL."""

from __future__ import annotations

import argparse
import itertools
import re
from html import escape
from textwrap import wrap

from render_archive_erd import (
    DOCS,
    PALETTE,
    SCHEMA,
    Diagram,
    Node,
    SchemaTable,
    read_tables,
)

OUTPUT = DOCS / "ER图/知识库ER图.svg"
CAPTIONS = {
    "kb_position": "职位族与具体职位",
    "kb_industry": "行业门类与行业",
    "kb_company": "公司主数据",
    "kb_certificate": "证书主数据",
    "kb_major": "专业目录",
    "kb_school": "院校主数据",
    "kb_function": "职能词典",
    "kb_skill": "技能标准词与候选",
    "kb_language": "语种与方言",
    "kb_region": "地区知识库",
    "audit_kb_mapping_review": "治理决定与幂等回执",
    "audit_kb_mapping_occurrence": "词条出现项与处理状态",
    "resume": "简历域 · 简历对象",
    "job": "岗位域 · 岗位对象",
    "talent": "人才域 · 人才对象",
    "parse_snapshot": "共用域 · 简历解析快照",
}
FIELDS = {
    "kb_position": "id concept_code concept_name aliases industry_json function_json parent_code standard_code level_no state",
    "kb_industry": "id concept_code concept_name aliases parent_code level_no state review_status",
    "kb_company": "id company_code company_name unified_code industry_json fortune_cn_year fortune_cn_rank fortune_global_year fortune_global_rank state is_deleted",
    "kb_certificate": "id certificate_name certificate_type issuer_name validity_months usage_scope industry_json state",
    "kb_major": "id major_code major_name school_json catalog_kind parent_code level_no state",
    "kb_school": "id school_code school_name aliases school_category school_level is_985 is_211 is_double qs_rank qs_year state is_deleted",
    "kb_function": "id concept_code concept_name aliases parent_code standard_code level_no state",
    "kb_skill": "id concept_code concept_name aliases skill_kind review_note implies_json related_json parent_code level_no state is_deleted",
    "kb_language": "id concept_code concept_name aliases language_kind parent_code level_no state",
    "kb_region": "id region_code region_name aliases parent_code level_no state",
    "audit_kb_mapping_review": "id subject_type request_key request_hash catalog action decision_source decision_scope target_reference reason result created_by created_at",
    "audit_kb_mapping_occurrence": "id subject_type subject_id source_resume_id job_portrait_token job_requirement_id job_requirement_term_id path source_field parse_task_id catalog original term_key status mapping_method issue_type sense_key suggestion_json reference review_id auto_revision review_note source_hash is_active active_key",
    "resume": "id status",
    "job": "id",
    "talent": "id",
    "parse_snapshot": "id instance_id",
}
NOTES = {
    "kb_position": ("上级、归一目标引用本表编码。职能引用 kb_function。",),
    "kb_industry": ("parent_code → 本表 concept_code",),
    "kb_function": ("parent_code、standard_code → 本表 concept_code",),
    "kb_major": ("parent_code → 本表 major_code",),
    "kb_skill": ("parent_code → 本表 concept_code",),
    "kb_language": ("parent_code → 本表 concept_code",),
    "kb_region": ("parent_code → 本表 region_code",),
}
RELATED = {
    "industry_json",
    "school_json",
    "parent_code",
    "standard_code",
    "parse_task_id",
    "subject_id",
    "source_resume_id",
    "job_portrait_token",
    "job_requirement_id",
    "job_requirement_term_id",
    "review_id",
    "reference",
    "related_json",
    "implies_json",
    "function_json",
    "target_reference",
}
COLUMN = re.compile(
    r"^\s{1,2}`?(\w+)`?\s+([A-Z]+(?:\([\d, ]+\))?(?: UNSIGNED)?)(?=[ ,]|$)"
)
COMMENT = re.compile(r"COMMENT '((?:[^']|'')*)'")
DDL = re.compile(
    r"^CREATE TABLE (?:IF NOT EXISTS )?(\w+) \(\n(.*?)^\)\s*ENGINE=",
    re.MULTILINE | re.DOTALL,
)
KEY = re.compile(r"^\s+(PRIMARY KEY|UNIQUE KEY \w+) \(([^)]*)\)", re.MULTILINE)


def kb_schema():
    """Read the KB tables, including DDL containing tab-indented columns."""
    schema = SCHEMA / "5. schema_kb.sql"
    result = {}
    for name, sql in DDL.findall(schema.read_text()):
        cols = {}
        active = None
        for line in sql.splitlines():
            match = COLUMN.match(line)
            if (
                match
                and match[1].upper()
                not in {
                    "PRIMARY",
                    "UNIQUE",
                    "KEY",
                    "INDEX",
                    "CHECK",
                    "CONSTRAINT",
                    "FOREIGN",
                }
                and match[1].islower()
            ):
                active = match[1]
                dtype = match[2]
                cols[active] = (dtype, "NOT NULL" not in line, "")
            elif KEY.match(line) or re.match(
                r"\s+(?:KEY|CONSTRAINT|CHECK|FOREIGN) ", line
            ):
                active = None
            if active and (comment := COMMENT.search(line)):
                col_type, nullable, _ = cols[active]
                cols[active] = (col_type, nullable, comment[1].replace("''", "'"))
        keys = [
            (kind, tuple(cols_.replace("`", "").replace(" ", "").split(",")))
            for kind, cols_ in KEY.findall(sql)
        ]
        primary = set(next(columns for kind, columns in keys if kind == "PRIMARY KEY"))
        for field in primary:
            kind, _, comment = cols[field]
            cols[field] = (kind, False, comment)
        result[name] = SchemaTable(
            schema.name,
            cols,
            primary,
            [", ".join(columns) for kind, columns in keys if kind.startswith("UNIQUE")],
        )
    return result


class KnowledgeDiagram(Diagram):
    def group(self, *args):
        super().group(*args, mark_background=True)

    def node(self, name, x, y, width, group, theme):
        table = self.tables[name]
        fields = FIELDS[name].split()
        if "catalog_revision" in table.columns:
            fields.extend(
                f
                for f in (
                    "standard_code",
                    "related_json",
                    "relation_rules",
                    "catalog_revision",
                )
                if f not in fields
            )
        if unknown := set(fields) - table.columns.keys():
            raise ValueError(f"{name}: invalid columns {sorted(unknown)}")
        uniques = [
            wrap(key, width=(width - 42 - 14) // 8, break_long_words=False)
            for key in table.uniques
            if set(key.replace(" ", "").split(",")) <= set(fields)
        ]
        notes = NOTES.get(name, ())
        h = (
            58
            + 17 * len(fields)
            + 15 * len(notes)
            + sum(16 * len(key) for key in uniques)
        )
        if uniques or notes:
            h += 14
        n = Node(name, x, y, width, h)
        _, _, header, ink = PALETTE[theme]
        self.bottom = max(self.bottom, n.bottom)
        domain = "local" if name.startswith(("kb_", "audit_kb_")) else "external"
        caption = escape(CAPTIONS[name])
        out = [
            f'<g id="{name}" data-graph-role="node" data-node-id="{name}" data-graph-bounds="{x} {y} {n.right} {n.bottom}" data-section="{group}" data-schema="{escape(table.file)}" data-domain="{domain}">',
            f"<title>{name} · {caption}</title>",
            f'<rect x="{x}" y="{y}" width="{width}" height="{h}" fill="#ffffff" rx="8"/>',
            f'<path d="M {x} {y + 46} V {y + 8} Q {x} {y} {x + 8} {y} H {n.right - 8} Q {n.right} {y} {n.right} {y + 8} V {y + 46} Z" fill="{header}"/>',
            f'<rect x="{x}" y="{y}" width="{width}" height="{h}" fill="none" stroke="#cbd5e1" stroke-width="1.4" rx="8"/>',
            f'<line x1="{x + 1}" y1="{y + 46}" x2="{n.right - 1}" y2="{y + 46}" stroke="#e2e8f0"/>',
            f'<text x="{x + 15}" y="{y + 21}" class="table">{name}</text>',
            f'<text x="{x + 15}" y="{y + 37}" class="caption" fill="{ink}">{caption}</text>',
        ]
        for i, key in enumerate(fields):
            dtype, nullable, comment = table.columns[key]
            baseline = y + 64 + i * 17
            if key in table.primary:
                out.append(
                    f'<text x="{x + 15}" y="{baseline}" class="pk-tag">PK</text>'
                )
            style = "column" + (
                " pk" if key in table.primary else " ref" if key in RELATED else ""
            )
            tooltip = f"<title>{escape(comment)}</title>" if comment else ""
            out += [
                f'<text x="{x + 40}" y="{baseline}" class="{style}" data-column="{key}" data-nullable="{str(nullable).lower()}">{tooltip}{key}</text>',
                f'<text x="{n.right - 15}" y="{baseline}" class="type" text-anchor="end">{escape(dtype)}{" ?" if nullable else ""}</text>',
            ]
        baseline = y + 64 + 17 * len(fields) + 7
        if notes or uniques:
            out.append(
                f'<line x1="{x + 15}" y1="{baseline - 13}" x2="{n.right - 15}" y2="{baseline - 13}" stroke="#e2e8f0"/>'
            )
        for key in uniques:
            out.append(f'<text x="{x + 15}" y="{baseline}" class="uk-tag">UK</text>')
            for line in key:
                out.append(
                    f'<text x="{x + 40}" y="{baseline}" class="unique">{escape(line)}</text>'
                )
                baseline += 16
        for note in notes:
            out.append(
                f'<text x="{x + 15}" y="{baseline}" class="note">{escape(note)}</text>'
            )
            baseline += 15
        self.entities.append("\n    ".join(out) + "\n  </g>")
        return n

    def link(
        self,
        src,
        dst,
        field,
        points,
        *,
        label="",
        count="0..*",
        origin="1",
        style="logic",
        condition=None,
        show_counts=True,
    ):
        self.edge(src, dst, field, points, count=count, origin=origin, label=False)
        if style != "logic":
            for (a, b), (x, y) in itertools.pairwise(points):
                k = ("V", a) if a == x else ("H", b)
                pair = tuple(sorted((b, y) if a == x else (a, x)))
                self.segments[("logic", *k)].remove(pair)
                self.segments[(style, *k)].append(pair)
        edge_id = f"{src.name}--{dst.name}--{field}"
        if condition:
            self.edges[-1] = (
                self.edges[-1][:-2] + f' data-condition="{escape(condition)}"/>'
            )
        if show_counts:
            for near, neighbor, value in (
                (points[0], points[1], origin),
                (points[-1], points[-2], count),
            ):
                x, y = near
                a, b = neighbor
                if x == a:
                    tx, ty, anchor = x + 8, y + (14 if b > y else -7), "start"
                else:
                    tx, ty, anchor = (
                        x + (7 if a > x else -7),
                        y - 7,
                        ("start" if a > x else "end"),
                    )
                self.labels.append(
                    f'<text x="{tx}" y="{ty}" class="cardinality" data-graph-role="label" data-owner="{edge_id}" text-anchor="{anchor}">{value}</text>'
                )
        if label:
            tx, ty, anchor, value = label
            self.labels.append(
                f'<text x="{tx}" y="{ty}" class="note" data-graph-role="label" data-owner="{edge_id}" text-anchor="{anchor}">{escape(value)}</text>'
            )

    def render(self):
        svg = self.content()
        svg = svg.replace(
            "</style>",
            "    .json { fill: none; stroke: #2c7a59; stroke-width: 1.6; stroke-dasharray: 4 4; }\n    .derived { fill: none; stroke: #7c63a9; stroke-width: 1.6; stroke-dasharray: 3 4; }\n  </style>",
        )
        # The standard footer reserves a narrow wording slot; use a distinct legend for this domain.
        begin = svg.index('  <g id="legend"')
        y = self.bottom + 38
        return (
            svg[:begin]
            + f'''  <g id="legend" data-graph-role="reserved">
    <line x1="42" y1="{y}" x2="90" y2="{y}" class="logic"/>
    <text x="101" y="{y + 4}" class="note">应用层逻辑关联</text>
    <line x1="245" y1="{y}" x2="293" y2="{y}" class="json"/>
    <text x="304" y="{y + 4}" class="note">JSON 数组关联</text>
    <text x="760" y="{y + 4}" class="note">PK 主键 · UK 唯一键 · ? 允许为空 · 1 / 0..1 / 0..* 基数</text>
    <text x="42" y="{y + 26}" class="source">字段定义见 docs/schema/5. schema_kb.sql · {sum(name.startswith(("kb_", "audit_kb_")) for name in FIELDS)} 张本域表与 4 张引用表 · 展示关键字段，业务字段说明可悬停查看</text>
  </g>
</svg>
'''
        )


def render():
    tables = read_tables() | kb_schema()
    own = {key for key in FIELDS if key.startswith(("kb_", "audit_kb_"))}
    if own != {key for key in tables if key.startswith(("kb_", "audit_kb_"))}:
        raise ValueError("The diagram coverage no longer matches the knowledge DDL")
    d = KnowledgeDiagram(
        "知识库 ER 图",
        "从岗位与行业主链到标准目录、映射审核、别名与召回关系",
        2040,
        tables,
    )
    core = "kb-master-chain"
    pos, ind, co, cert, major, school = [
        d.node(name, x, y, 540, core, theme)
        for name, x, y, theme in (
            ("kb_position", 70, 194, "blue"),
            ("kb_industry", 750, 194, "blue"),
            ("kb_company", 1430, 194, "teal"),
            ("kb_certificate", 70, 620, "blue"),
            ("kb_major", 750, 620, "teal"),
            ("kb_school", 1430, 620, "teal"),
        )
    ]
    core_end = max(n.bottom for n in (cert, major, school)) + 28
    d.group(
        core,
        40,
        122,
        1960,
        core_end - 122,
        "岗位、行业与实体主链",
        "职位、企业和证书引用行业编码，专业引用院校编码。企业和院校各自保留当前排名与年度。",
        "blue",
    )
    d.link(
        pos,
        ind,
        "industry_json",
        [(pos.right, 316), (ind.x, 316)],
        origin="0..*",
        count="1..*",
        label=(680, 334, "middle", "行业编码"),
        style="json",
    )
    d.link(
        co,
        ind,
        "industry_json",
        [(co.x, 316), (ind.right, 316)],
        origin="0..*",
        label=(1360, 334, "middle", "行业编码"),
        style="json",
    )
    d.link(
        cert,
        ind,
        "industry_json",
        [(cert.cx, cert.y), (cert.cx, 575), (ind.cx, 575), (ind.cx, ind.bottom)],
        origin="0..*",
        label=(680, 568, "middle", "行业编码"),
        style="json",
    )
    d.link(
        major,
        school,
        "school_json",
        [(major.right, 735), (school.x, 735)],
        origin="0..*",
        label=(1360, 753, "middle", "院校编码"),
        style="json",
    )

    vocab = "kb-vocabularies"
    vocab_y = core_end + 21
    vocab_nodes = [
        d.node(name, x, vocab_y + 72, 430, vocab, "teal")
        for name, x in zip(
            ("kb_function", "kb_skill", "kb_language", "kb_region"),
            (70, 560, 1050, 1540),
        )
    ]
    vocab_end = max(n.bottom for n in vocab_nodes) + 28
    d.group(
        vocab,
        40,
        vocab_y,
        1960,
        vocab_end - vocab_y,
        "能力与通用词典",
        "10 类词条用 standard_code 表示等价归一，related_json 表示弱关联，relation_rules 记录例外。按词库修订号计算推荐扩展。",
        "teal",
    )

    review = "kb-review-and-sources"
    top = vocab_end + 21
    review_card = d.node("audit_kb_mapping_review", 70, top + 72, 380, review, "amber")
    occurrence = d.node(
        "audit_kb_mapping_occurrence", 560, top + 72, 398, review, "amber"
    )
    source_x, source_w = 1150, 338
    r = d.node("resume", source_x, top + 72, source_w, review, "gray")
    j = d.node("job", source_x, r.bottom + 19, source_w, review, "gray")
    t = d.node("talent", source_x, j.bottom + 19, source_w, review, "gray")
    p = d.node("parse_snapshot", source_x, t.bottom + 28, source_w, review, "gray")
    mapping_end = max(occurrence.bottom, p.bottom) + 28
    d.group(
        review,
        40,
        top,
        1960,
        mapping_end - top,
        "词条映射审核与业务来源",
        "业务来源保留原词及标准引用。同对象、同字段路径仅一条活动记录。目录维护与映射决定共用审计表。",
        "amber",
    )
    yy = review_card.y + 139
    d.link(
        review_card,
        occurrence,
        "review_id",
        [(review_card.right, yy), (occurrence.x, yy)],
        origin="0..1",
        label=(505, yy + 18, "middle", "审核决定"),
    )
    for src, description in ((r, "简历"), (j, "岗位"), (t, "人才")):
        port_y = src.y + 38
        d.link(
            src,
            occurrence,
            "subject_id",
            [(src.x, port_y), (occurrence.right, port_y)],
            label=(1054, port_y + 18, "middle", description + "来源"),
            condition=f"subject_type={src.name}",
        )
    py = p.y + 22
    d.link(
        p,
        occurrence,
        "parse_task_id",
        [(p.x, py), (occurrence.right, py)],
        origin="0..1",
        label=(1054, py + 18, "middle", "来源快照"),
        condition="subject_type=resume",
    )
    nx, ny = 1540, top + 72
    d.labels.append(f'''<g data-graph-role="reserved" data-graph-bounds="{nx} {ny} 1957 {ny + 186}">
      <rect x="{nx}" y="{ny}" width="417" height="186" rx="8" fill="#ffffff" stroke="#dbe2e9"/>
      <text x="{nx + 17}" y="{ny + 25}" class="section">读图提示</text>
      <text x="{nx + 17}" y="{ny + 49}" class="note">业务对象由 subject_type 和 subject_id 共同确定。</text>
      <text x="{nx + 17}" y="{ny + 73}" class="note">人才可引用证据简历，岗位可定位画像版本及条件子项。</text>
      <text x="{nx + 17}" y="{ny + 97}" class="note">parse_task_id 是历史列名，此处保存解析快照 ID。</text>
      <text x="{nx + 17}" y="{ny + 121}" class="note">mention. 路径表示画像技能原词，共用审核结果字段。</text>
      <text x="{nx + 17}" y="{ny + 145}" class="note">自动处理保留结论与备注，人工复核关联 review_id。</text>
      <text x="{nx + 17}" y="{ny + 169}" class="note">词条通过 catalog + reference 引用对应的知识库。</text>
    </g>''')
    return d.render()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--check", action="store_true", help="检查现有 SVG 是否与生成结果一致"
    )
    args = parser.parse_args()
    svg = render()
    if args.check:
        if OUTPUT.read_text() != svg:
            raise SystemExit(f"{OUTPUT.name} out of date")
    else:
        OUTPUT.write_text(svg)


if __name__ == "__main__":
    main()
