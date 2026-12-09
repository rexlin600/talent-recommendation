"""Render docs/ER图/知识库ER图.svg from the baseline DDL."""
from __future__ import annotations

import argparse
import re
from html import escape
from textwrap import wrap

from render_archive_erd import DOCS, PALETTE, SCHEMA, Diagram, Node, SchemaTable, read_tables

OUTPUT = DOCS / "ER图/知识库ER图.svg"
CAPTIONS = {
    "kb_position": "职位族与具体职位",
    "kb_industry": "行业门类与行业",
    "kb_company": "公司主数据",
    "kb_entity_listing": "企业与院校榜单明细",
    "kb_certificate": "证书主数据",
    "kb_major": "专业目录",
    "kb_school": "院校主数据",
    "kb_function": "职能词典",
    "kb_skill": "技能知识库",
    "kb_language": "语种与方言",
    "kb_region": "地区知识库",
    "kb_ethnicity": "民族知识库",
    "kb_facet": "推荐字段与比较规则",
    "kb_release": "知识词库发布",
    "kb_concept_expansion": "按发布版本生成的概念扩展",
    "kb_concept_edge": "生成扩展前的有向概念边",
    "audit_kb_mapping_review": "审核决定与幂等回执",
    "audit_kb_mapping_occurrence": "词条出现项与处理状态",
    "resume": "简历域 · 简历对象",
    "job": "岗位域 · 岗位对象",
    "talent": "人才域 · 人才对象",
    "parse_snapshot": "共用域 · 简历解析快照",
}
FIELDS = {
    "kb_position": "id concept_code concept_name aliases industry_json parent_code standard_code level_no state",
    "kb_industry": "id concept_code concept_name aliases parent_code level_no state review_status",
    "kb_company": "id company_code company_name unified_code industry_json state is_deleted",
    "kb_entity_listing": "id catalog entity_id listing_key listing_name edition_year rank_no is_tied source_url state is_deleted",
    "kb_certificate": "id certificate_name certificate_type issuer_name validity_months usage_scope industry_json state",
    "kb_major": "id major_code major_name school_json catalog_kind parent_code level_no state",
    "kb_school": "id school_code school_name aliases school_category school_level state is_deleted",
    "kb_function": "id concept_code concept_name aliases parent_code standard_code level_no state",
    "kb_skill": "id concept_code concept_name aliases skill_kind implies_json related_json parent_code level_no state is_deleted",
    "kb_language": "id concept_code concept_name aliases language_kind parent_code level_no state",
    "kb_region": "id region_code region_name aliases parent_code level_no state",
    "kb_ethnicity": "id ethnicity_code ethnicity_name aliases state is_deleted",
    "kb_facet": "version facet_code facet_name dimension pair_kind value_kind comparator catalogs allowed_uses qualifier unit",
    "kb_release": "version change_summary",
    "kb_concept_expansion": "lexicon_version req_catalog req_ref cand_catalog cand_ref grade allow_gate",
    "kb_concept_edge": "from_catalog from_ref relation to_catalog to_ref origin allow_gate enabled",
    "audit_kb_mapping_review": "id subject_type request_key request_hash catalog action reason result created_by created_at",
    "audit_kb_mapping_occurrence": "id subject_type subject_id source_resume_id job_portrait_token job_requirement_id job_requirement_term_id path source_field parse_task_id catalog original term_key status reference review_id source_hash is_active active_key",
    "resume": "id status",
    "job": "id",
    "talent": "id",
    "parse_snapshot": "id instance_id",
}
NOTES = {
    "kb_position": ("parent_code、standard_code → 本表 concept_code",),
    "kb_industry": ("parent_code → 本表 concept_code",),
    "kb_function": ("parent_code、standard_code → 本表 concept_code",),
    "kb_major": ("parent_code → 本表 major_code",),
    "kb_skill": ("parent_code → 本表 concept_code",),
    "kb_language": ("parent_code → 本表 concept_code",),
    "kb_region": ("parent_code → 本表 region_code",),
    "kb_facet": ("字段字典版本独立于知识词库发布版本。",),
}
RELATED = {
    "industry_json", "school_json", "entity_id", "parent_code", "standard_code",
    "parse_task_id", "subject_id", "source_resume_id", "job_portrait_token",
    "job_requirement_id", "job_requirement_term_id", "review_id", "reference",
    "lexicon_version", "req_ref", "cand_ref", "from_ref", "to_ref",
}
COLUMN = re.compile(r"^\s{1,2}`?(\w+)`?\s+([A-Z]+(?:\([\d, ]+\))?(?: UNSIGNED)?)(?=[ ,]|$)")
COMMENT = re.compile(r"COMMENT '((?:[^']|'')*)'")
DDL = re.compile(r"^CREATE TABLE (\w+) \(\n(.*?)^\)\s*ENGINE=", re.MULTILINE | re.DOTALL)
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
            if match and match[1].upper() not in {
                "PRIMARY", "UNIQUE", "KEY", "INDEX", "CHECK", "CONSTRAINT", "FOREIGN"
            } and match[1].islower():
                active = match[1]
                dtype = match[2]
                cols[active] = (dtype, "NOT NULL" not in line, "")
            elif KEY.match(line) or re.match(r"\s+(?:KEY|CONSTRAINT|CHECK|FOREIGN) ", line):
                active = None
            if active and (comment := COMMENT.search(line)):
                col_type, nullable, _ = cols[active]
                cols[active] = (col_type, nullable, comment[1].replace("''", "'"))
        keys = [(kind, tuple(cols_.replace("`", "").replace(" ", "").split(","))) for kind, cols_ in KEY.findall(sql)]
        primary = set(next(columns for kind, columns in keys if kind == "PRIMARY KEY"))
        for field in primary:
            kind, _, comment = cols[field]
            cols[field] = (kind, False, comment)
        result[name] = SchemaTable(
            schema.name, cols, primary, [", ".join(columns) for kind, columns in keys if kind.startswith("UNIQUE")]
        )
    return result


class KnowledgeDiagram(Diagram):
    def node(self, name, x, y, width, group, theme):
        table = self.tables[name]
        fields = FIELDS[name].split()
        if unknown := set(fields) - table.columns.keys():
            raise ValueError(f"{name}: invalid columns {sorted(unknown)}")
        uniques = [
            wrap(key, width=(width - 42 - 14) // 8, break_long_words=False)
            for key in table.uniques
            if set(key.replace(" ", "").split(",")) <= set(fields)
        ]
        notes = NOTES.get(name, ())
        h = 58 + 17 * len(fields) + 15 * len(notes) + sum(16 * len(key) for key in uniques)
        if uniques or notes:
            h += 14
        n = Node(name, x, y, width, h)
        _, _, header, ink = PALETTE[theme]
        self.bottom = max(self.bottom, n.bottom)
        domain = "local" if name.startswith("kb_") else "external"
        caption = escape(CAPTIONS[name])
        out = [
            f'<g id="{name}" data-graph-role="node" data-node-id="{name}" data-graph-bounds="{x} {y} {n.right} {n.bottom}" data-section="{group}" data-schema="{escape(table.file)}" data-domain="{domain}">',
            f"<title>{name} · {caption}</title>",
            f'<rect x="{x}" y="{y}" width="{width}" height="{h}" fill="#ffffff" rx="8"/>',
            f'<path d="M {x} {y+46} V {y+8} Q {x} {y} {x+8} {y} H {n.right-8} Q {n.right} {y} {n.right} {y+8} V {y+46} Z" fill="{header}"/>',
            f'<rect x="{x}" y="{y}" width="{width}" height="{h}" fill="none" stroke="#cbd5e1" stroke-width="1.4" rx="8"/>',
            f'<line x1="{x+1}" y1="{y+46}" x2="{n.right-1}" y2="{y+46}" stroke="#e2e8f0"/>',
            f'<text x="{x+15}" y="{y+21}" class="table">{name}</text>',
            f'<text x="{x+15}" y="{y+37}" class="caption" fill="{ink}">{caption}</text>',
        ]
        for i, key in enumerate(fields):
            dtype, nullable, comment = table.columns[key]
            baseline = y + 64 + i * 17
            if key in table.primary:
                out.append(f'<text x="{x+15}" y="{baseline}" class="pk-tag">PK</text>')
            style = "column" + (" pk" if key in table.primary else " ref" if key in RELATED else "")
            tooltip = f"<title>{escape(comment)}</title>" if comment else ""
            out += [
                f'<text x="{x+40}" y="{baseline}" class="{style}" data-column="{key}" data-nullable="{str(nullable).lower()}">{tooltip}{key}</text>',
                f'<text x="{n.right-15}" y="{baseline}" class="type" text-anchor="end">{escape(dtype)}{" ?" if nullable else ""}</text>',
            ]
        baseline = y + 64 + 17 * len(fields) + 7
        if notes or uniques:
            out.append(f'<line x1="{x+15}" y1="{baseline-13}" x2="{n.right-15}" y2="{baseline-13}" stroke="#e2e8f0"/>')
        for key in uniques:
            out.append(f'<text x="{x+15}" y="{baseline}" class="uk-tag">UK</text>')
            for line in key:
                out.append(f'<text x="{x+40}" y="{baseline}" class="unique">{escape(line)}</text>')
                baseline += 16
        for note in notes:
            out.append(f'<text x="{x+15}" y="{baseline}" class="note">{escape(note)}</text>')
            baseline += 15
        self.entities.append("\n    ".join(out) + "\n  </g>")
        return n

    def link(self, src, dst, field, points, *, label="", count="0..*", origin="1", style="logic", condition=None, show_counts=True):
        self.edge(src, dst, field, points, count=count, origin=origin, label=False)
        if style != "logic":
            for (a,b),(x,y) in zip(points, points[1:]):
                k = ("V", a) if a == x else ("H", b)
                pair = tuple(sorted((b,y) if a == x else (a,x)))
                self.segments[("logic", *k)].remove(pair)
                self.segments[(style, *k)].append(pair)
        edge_id = f"{src.name}--{dst.name}--{field}"
        if condition:
            self.edges[-1] = self.edges[-1][:-2] + f' data-condition="{escape(condition)}"/>'
        if show_counts:
            for near, neighbor, value in ((points[0], points[1], origin), (points[-1], points[-2], count)):
                x,y = near
                a,b = neighbor
                if x == a:
                    tx, ty, anchor = x + 8, y + (14 if b > y else -7), "start"
                else:
                    tx, ty, anchor = x + (7 if a>x else -7), y-7, ("start" if a>x else "end")
                self.labels.append(f'<text x="{tx}" y="{ty}" class="cardinality" data-graph-role="label" data-owner="{edge_id}" text-anchor="{anchor}">{value}</text>')
        if label:
            tx, ty, anchor, value = label
            self.labels.append(f'<text x="{tx}" y="{ty}" class="note" data-graph-role="label" data-owner="{edge_id}" text-anchor="{anchor}">{escape(value)}</text>')

    def render(self):
        svg = self.content()
        svg = svg.replace("</style>", "    .json { fill: none; stroke: #2c7a59; stroke-width: 1.6; stroke-dasharray: 4 4; }\n    .derived { fill: none; stroke: #7c63a9; stroke-width: 1.6; stroke-dasharray: 3 4; }\n  </style>")
        # The standard footer reserves a narrow wording slot; use a distinct legend for this domain.
        begin = svg.index('  <g id="legend"')
        y = self.bottom + 38
        return svg[:begin] + f'''  <g id="legend" data-graph-role="reserved">
    <line x1="42" y1="{y}" x2="90" y2="{y}" class="logic"/>
    <text x="101" y="{y+4}" class="note">应用层逻辑关联</text>
    <line x1="245" y1="{y}" x2="293" y2="{y}" class="json"/>
    <text x="304" y="{y+4}" class="note">JSON 数组关联</text>
    <line x1="455" y1="{y}" x2="503" y2="{y}" class="derived"/>
    <text x="514" y="{y+4}" class="note">版本生成关系，非外键</text>
    <text x="760" y="{y+4}" class="note">PK 主键 · UK 唯一键 · ? 允许为空 · 1 / 0..1 / 0..* 基数</text>
    <text x="42" y="{y+26}" class="source">字段定义：docs/schema/5. schema_kb.sql · 18 张本域表与 4 张引用表 · 展示关键字段，业务字段说明可悬停查看</text>
  </g>
</svg>
'''


def render():
    tables = read_tables() | kb_schema()
    own = {key for key in FIELDS if key.startswith("kb_")}
    if own != {key for key in tables if key.startswith("kb_")}:
        raise ValueError("The diagram coverage no longer matches the knowledge DDL")
    d = KnowledgeDiagram(
        "知识库 ER 图", "上方读岗位与行业主链，下方查标准词典、推荐规则和映射审核",
        2040, tables,
    )
    core = "kb-master-chain"
    d.group(core, 40, 122, 1960, 659, "岗位、行业与实体主链",
            "从职位、行业到用人单位与榜单；证书与行业关联，专业与院校关联。", "blue")
    pos, ind, co, ls = [
        d.node(name, x, 194, 380, core, theme)
        for name, x, theme in zip(
            ("kb_position", "kb_industry", "kb_company", "kb_entity_listing"),
            (70, 560, 1050, 1540), ("blue", "blue", "teal", "teal"),
        )
    ]
    cert, major, school = [
        d.node(name, x, 521, 380, core, theme)
        for name, x, theme in zip(
            ("kb_certificate", "kb_major", "kb_school"), (560, 1050, 1540),
            ("blue", "teal", "teal"),
        )
    ]
    d.link(pos, ind, "industry_json", [(pos.right, 316), (ind.x, 316)], origin="0..*", count="1..*", label=(505, 334, "middle", "行业编码"), style="json")
    d.link(co, ind, "industry_json", [(co.x, 316), (ind.right, 316)], origin="0..*", label=(995, 334, "middle", "行业编码"), style="json")
    d.link(cert, ind, "industry_json", [(cert.cx, cert.y), (ind.cx, ind.bottom)], origin="0..*", label=(740, 467, "end", "行业编码"), style="json")
    d.link(major, school, "school_json", [(major.right, 644), (school.x, 644)], origin="0..*", label=(1485, 662, "middle", "院校编码"), style="json")
    d.link(co, ls, "entity_id", [(co.right, 316), (ls.x, 316)], label=(1485, 334, "middle", "公司榜单"), condition="catalog=company")
    d.link(school, ls, "entity_id", [(school.cx, school.y), (ls.cx, ls.bottom)], label=(1720, (ls.bottom+school.y)//2+3, "end", "院校榜单"), condition="catalog=school")

    vocab = "kb-vocabularies"
    vocab_y = 802
    vocab_nodes = [
        d.node(name, x, vocab_y+72, 336, vocab, "teal")
        for name, x in zip(
            ("kb_function", "kb_skill", "kb_language", "kb_region", "kb_ethnicity"),
            (70, 462, 854, 1246, 1638),
        )
    ]
    vocab_end = max(n.bottom for n in vocab_nodes) + 28
    d.group(vocab, 40, vocab_y, 1960, vocab_end-vocab_y, "能力与通用词典",
            "独立维护职能、技能、语言、地区、民族，作为档案字段和推荐规则的标准引用。", "teal")

    rules = "kb-recommendation-model"
    rules_y = vocab_end + 21
    facet, release, expansion, edge = [
        d.node(name, x, rules_y+72, 380, rules, "violet")
        for name, x in zip(
            ("kb_facet", "kb_release", "kb_concept_expansion", "kb_concept_edge"), (70,560,1050,1540)
        )
    ]
    rules_end = max(n.bottom for n in (facet, release, expansion, edge)) + 28
    d.group(rules, 40, rules_y, 1960, rules_end-rules_y, "推荐字段与版本化概念关系",
            "推荐字段定义可用比较规则；词库每次发布按概念边构建可复现扩展。", "violet")
    yy = release.y + 77
    d.link(release, expansion, "lexicon_version", [(release.right, yy), (expansion.x, yy)],
           label=(995, yy+18, "middle", "发布版本"))
    d.link(edge, expansion, "from_catalog", [(edge.x, yy), (expansion.right, yy)],
           label=(1485, yy+18, "middle", "构建扩展"), origin="0..*", style="derived")

    review = "kb-review-and-sources"
    top = rules_end + 21
    review_card = d.node("audit_kb_mapping_review", 70, top+72, 380, review, "amber")
    occurrence = d.node("audit_kb_mapping_occurrence", 560, top+72, 398, review, "amber")
    source_x, source_w = 1150, 338
    r = d.node("resume", source_x, top+72, source_w, review, "gray")
    j = d.node("job", source_x, r.bottom+19, source_w, review, "gray")
    t = d.node("talent", source_x, j.bottom+19, source_w, review, "gray")
    p = d.node("parse_snapshot", source_x, t.bottom+28, source_w, review, "gray")
    mapping_end = max(occurrence.bottom, p.bottom) + 28
    d.group(review, 40, top, 1960, mapping_end-top, "词条映射审核与业务来源",
            "先保留原词及来源，再记录审核决定和标准引用；同对象、同字段路径仅一条活动记录。", "amber")
    yy = review_card.y + 139
    d.link(review_card, occurrence, "review_id", [(review_card.right, yy), (occurrence.x, yy)],
           origin="0..1", label=(505, yy+18, "middle", "审核决定"))
    subject_x, subject_y = 1048, j.y + 38
    for src in (r,j,t):
        port_y = src.y + (22 if src is j else 38)
        points = [(src.x, port_y), (subject_x, port_y)]
        if port_y != subject_y:
            points.append((subject_x, subject_y))
        points.append((occurrence.right, subject_y))
        d.link(src, occurrence, "subject_id", points, condition=f"subject_type={src.name}", show_counts=False)
        d.labels.append(f'<text x="{src.x-8}" y="{port_y-7}" class="cardinality" text-anchor="end">1</text>')
    d.labels.append(f'<circle cx="{subject_x}" cy="{subject_y}" r="2.7" fill="#577394" aria-hidden="true"/>')
    d.labels.append(f'<text x="{occurrence.right+8}" y="{subject_y-7}" class="cardinality">0..*</text>')
    d.labels.append(f'<text x="{subject_x-8}" y="{subject_y+18}" text-anchor="end" class="note">业务对象</text>')
    py = p.y + 22
    d.link(p, occurrence, "parse_task_id", [(p.x, py), (occurrence.right, py)], origin="0..1",
           label=(1054, py+18, "middle", "来源快照"), condition="subject_type=resume")
    nx, ny = 1540, top+72
    d.labels.append(f'''<g data-graph-role="reserved" data-graph-bounds="{nx} {ny} 1957 {ny+186}">
      <rect x="{nx}" y="{ny}" width="417" height="186" rx="8" fill="#ffffff" stroke="#dbe2e9"/>
      <text x="{nx+17}" y="{ny+25}" class="section">读图提示</text>
      <text x="{nx+17}" y="{ny+49}" class="note">业务对象由 subject_type 和 subject_id 共同确定。</text>
      <text x="{nx+17}" y="{ny+73}" class="note">人才可引用证据简历，岗位可定位画像版本及条件子项。</text>
      <text x="{nx+17}" y="{ny+97}" class="note">parse_task_id 是历史列名，此处保存解析快照 ID。</text>
      <text x="{nx+17}" y="{ny+121}" class="note">地区通过六位行政区划编码归一，民族按标准名称归一。</text>
      <text x="{nx+17}" y="{ny+145}" class="note">简历保留来源原文，见简历 ER 图。</text>
      <text x="{nx+17}" y="{ny+169}" class="note">词条通过 catalog + reference 引用对应的知识库。</text>
    </g>''')
    return d.render()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="检查现有 SVG 是否与生成结果一致")
    args = parser.parse_args()
    svg = render()
    if args.check:
        if OUTPUT.read_text() != svg:
            raise SystemExit(f"{OUTPUT.name} out of date")
    else:
        OUTPUT.write_text(svg)


if __name__ == "__main__":
    main()
