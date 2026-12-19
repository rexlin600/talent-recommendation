"""Build rule inputs offline. Deliberately skip any unconfirmed employer, industry or vocabulary inference."""

import re
import unicodedata

from app.common.fact_definitions import DEFINITIONS_DIGEST
from app.common.util.search_document import Redactor, recall_tie
from app.common.util.work_duration import ongoing_confirmed_ym
from app.dao.job.requirements import requirement_uses
from app.schemas.recommendation.workspace import RecommendationProfileSummary
from app.schemas.talent.profile import ProfileEvidence
from app.services.job import search as job_search
from app.services.job.portrait.duties import ACTION
from app.services.job.portrait.facts import (
    PortraitOriginal,
    prepare_portrait_inputs,
    validated_conditions,
)
from app.services.job.portrait.occupational_target import build_occupational_target
from app.services.job.portrait.rules import (
    condition_metadata,
    project_conditions,
    selection_rows,
)
from app.services.job.portrait.scoring import score_policy
from app.services.job.search.documents import _encode
from app.services.recommendation import kb_hints
from app.services.recommendation.compiled_match import publication_schedule
from app.services.recommendation.demographic_qualification import PublishedDemographics
from app.services.recommendation.es_evidence import split_talent
from app.services.recommendation.kb_projection import title_hint, work_recall_hints
from app.services.recommendation.occupation_terms import episode_terms, job_terms
from app.services.recommendation.occupational_index import OCCUPATIONAL_INDEX_VERSION
from app.services.recommendation.plan import VERSION, digest
from app.services.recommendation.relevance import _own_clauses
from app.services.search.es_sync import _add_birth_bounds
from app.services.talent import search as talent_search
from app.services.talent.profile.career import career_metrics
from app.services.talent.profile.dimensions import generate_dimensions
from app.services.talent.profile.facet_projection import (
    PublishedMatchFacts,
    _feature_groups,
)
from app.services.talent.profile.findings import summarize
from app.services.talent.profile.occupational_facts import occupational_facts
from app.services.talent.search.documents import _encode_talent
from tools.rule_replay.catalog import city, employer_codes, job_regions, local_catalog


def vacancy(owner, parsed, text):
    p = parsed.profile.copy()
    # The job worker takes industry declarations from field evidence, not
    # directly from the profile. Never infer employer industry from duties.
    industry = local_catalog("industry")
    labels = {
        r.get("value") or r["quote"]
        for r in parsed.snapshot["parsed_json"]["evidence"].get("industry_name", ())
    }
    if len(labels) == 1:
        label = next(iter(labels))
        p.setdefault("industry_name", label)
        if code := industry.resolve(label):
            p["industry_concept_code"] = code
    # The live compiler takes default residence from the adopted address
    # rows. Passing the profile's city to project_conditions alone drops it.
    addresses = []
    for n, row in enumerate(parsed.details.get("job_work_address", ()), 1):
        address = dict(row, id=n)
        job_regions().resolve(address)
        if address.get("work_city"):
            addresses.append(address)
    if addresses:
        first = min(addresses, key=lambda row: row.get("sort_order") or row["id"])
        p.update(work_city=first["work_city"], work_city_code=first.get("city_code"))
    qualifications = p.get("qualifications")
    fact = p | {
        "id": owner,
        "facts_token": 1,
        "qualification_text": "\n".join(qualifications)
        if isinstance(qualifications, list)
        else qualifications,
    }
    source = prepare_portrait_inputs(
        fact,
        {"job_work_address": addresses},
        field_source_ids={
            k: owner for k in ["job_basic", "job_qualification", "job_duty"]
        },
        original=PortraitOriginal(owner, "input_text", text),
        qualification_edited=False,
        industry_name=p.get("industry_name"),
    )
    rows = selection_rows(
        project_conditions(
            validated_conditions(source, '{"conditions":[]}'),
            work_city=p.get("work_city"),
            work_city_code=p.get("work_city_code"),
        )
    )
    for n, row in enumerate(rows, 1):
        row.update(id=n, enabled=True, sort_order=n)
        row["use_gate"], row["use_rank"], row["use_recall"] = requirement_uses(row)
        row.update(condition_metadata(row))
    title = p["title"]
    target = build_occupational_target(
        {
            **fact,
            "basic_id": owner,
            "duty_id": owner,
            "snapshot_id": owner,
            "input_text": text,
        },
        rows,
        industry.labels.get(p.get("industry_concept_code")),
    )
    for dimension, lookup in (
        ("industries", industry),
        ("positions", local_catalog("position")),
    ):
        for term in target[dimension]:
            if not term.get("concept_code"):
                term["concept_code"] = lookup.resolve(term["label"])
    context = {"school_groups": {}, "definitions": DEFINITIONS_DIGEST}
    doc = {
        "job_id": owner,
        "title": title,
        "ready": True,
        "requirements": _encode(rows),
        "expansions": [],
        "header": {
            "job_id": owner,
            "title": title,
            "occupational_target": target,
            "portrait_token": str(owner),
            "facts_token": 1,
        },
        "condition_context": context,
        "recall_version": VERSION,
        "portrait_token": str(owner),
        "facts_token": 1,
        "index_version": OCCUPATIONAL_INDEX_VERSION,
        "skill_refs": [],
        "practice_refs": [],
        "skill_hint_refs": [],
        "business_refs": [],
        "query_tokens": {},
        "generation": 1,
    }
    doc.update(
        job_search.build(
            doc,
            {
                "basic": {
                    k: p[k]
                    for k in ("industry_name", "industry_concept_code")
                    if p.get(k)
                },
                "duty": {
                    "id": owner,
                    "responsibilities": p.get("responsibilities"),
                    "summary_text": p.get("summary_text"),
                },
                "contact_names": [p.get("company_name")],
            },
        )
    )
    skill = local_catalog("skill")
    muted = [r for r in rows if not r.get("use_recall")]
    sources = {f"job_duty.{owner}": [d["text"] for d in doc["duties"]]}
    doc.update(
        kb_hints._encode(
            local_catalog("industry"),
            skill,
            sources,
            [],
            job=True,
            muted=muted,
            conditions=kb_hints._conditions(skill, rows),
        )
    )
    doc["skill_refs"] = sorted(
        {item["ref"] for item in doc["kb_evidence"] if item["kind"] == "skill"}
    )
    doc["basic"]["title_concept_code"] = local_catalog("position").resolve(title)
    if hint := title_hint(local_catalog, title, p.get("work_city")):
        doc["condition_context"]["position_hint"] = hint
    policy = score_policy(
        rows, duties=[dict(line, job_title=title) for line in doc["duties"]]
    )
    doc.update(
        score_policy=policy,
        policy_version=policy["version"],
        policy_digest=policy["policy_digest"],
        condition_version=policy["condition_digest"],
        policy_state=policy["state"],
        rules_version=policy["rules_version"],
    )
    doc.update(job_terms(doc, local_catalog, city=p.get("work_city")))
    doc["execution_plan"] = publication_schedule(doc)
    doc["vector_count"] = int(doc["input_state"] == "eligible")
    doc["source_key"] = doc["proof_key"] = digest([owner, policy["policy_digest"]])
    return doc


# These are closed sets of occupational phrases. They are used to make irreversible
# test features locally, never to assign points or supply additional qualifications.
_WORDS = """
的 时 向 给 由 在 进行 负责 相关 现场 环节 过程 过程中
进出库 出入库 货物 物料 原料 成品 验收 模块 功能 程序 报告 报表 单据 制度 规范 测试 表格 审批
记录 文件 清单 归档 统计 分析 培训 关于 追踪 资料 对接 监督 技巧 课程 调研 调查 管理 规划 名单
零售 进店 到店 入店 顾客 客人 货品 商品 走访 新客 渠道 咨询 问题 疑问 介绍 回答 方案 计划 统计 目标 数据
直播 出镜 上镜 直播间 开播 带货 卖货 讲解 主播 助播 跟播 选品 设备 运营 平台 场控 排期 培训 开发商 工具 软件
本人 个人 独立 主导 亲自 直接 负责 合作 协助 支持 参与 团队 部门 公司 我们 主要 从事 配合 协同 完成 负责过
不是 不能 未曾 从未 未能 没有 实际 计划 通过 未参与 目标 熟悉 了解 学习 预计 防止 参加 技术栈 完成 结果 工作 课程
业绩 经验 数据 用户 需求 设计师 客户 销售员 财务 咨询 专员 产品 商务 市场 招商 服务 采购 客服 线上 线下 互联网
企业 宣传 新媒体 餐饮 产线 工厂 机器 机械 生产 运营 维护 店铺 商品 门店 拓客 物流 仓库 入库 订单 库存 材料
业务 办公 渠道 项目 商场 品牌 区域 工程 信息 质量 成本 安全 方案 技术 管理 系统 文档 合同 工作 报表 开发 前端 后端
平台 建设 工程师 数据库 算法 软件 应用 金融 保险 电商 教育 校园 行政 数据分析 人员 研发 设备 安装 内部 国际
设计 开展 带领 流程 实施 需求 调研 审核 检查 标准 门店 客户 直接 驾驶 驾车 证书 驾照 出差 营销 销售 团队
"""
_FIELDS = {
    "resume_basic": (
        "basic",
        "gender_code birth_year birth_month birth_day total_work_months work_start_year work_start_month",
    ),
    "resume_work_experience": (
        "work",
        "position_title responsibilities work_content work_achievements start_date start_precision end_date end_precision is_ongoing employment_type",
    ),
    "resume_project_experience": (
        "projects",
        "position_title responsibilities role_name project_content project_achievements tech_stack start_date start_precision end_date end_precision is_ongoing",
    ),
    "resume_education": (
        "education",
        "education_level degree_name is_ongoing start_date end_date start_precision end_precision",
    ),
    "resume_skill": ("skills", "skill_name skill_type proficiency_code"),
    "resume_intent": (
        "intents",
        "travel_acceptance max_travel_days_per_month is_primary",
    ),
    "resume_certificate": (
        "certificates",
        "certificate_name valid_from valid_until perpetual",
    ),
}
_DATES = {"start_date", "end_date", "valid_from", "valid_until"}


def vocabulary(jobs):
    # Lookahead exclusions in the verb regex are not standalone vocabulary.
    terms = set(
        _WORDS.split() + re.sub(r"\(\?![^()]*\)", "", ACTION.pattern).split("|")
    )
    terms.update(
        [
            "大专",
            "本科",
            "高中",
            "硕士",
            "中专",
            "博士",
            "学士",
            "研究生",
            "初中",
            "专科",
            "大学",
            "大学本科",
            "技校",
        ]
    )
    for doc in jobs:
        for item in doc.get("score_policy", {}).get("items", ()):
            for action in (item.get("check") or {}).get("actions", ()):
                terms.update(
                    [
                        action["action"],
                        *action.get("aliases", ()),
                        *action.get("objects", ()),
                    ]
                )
        for d in [doc["title"], *(r["text"] for r in doc["duties"])]:
            for word in re.findall(
                r"[\u4e00-\u9fff]{2,}|[A-Za-z][A-Za-z+#]{1,18}",
                unicodedata.normalize("NFKC", d),
            ):
                if word.isascii():
                    terms.add(word)
                else:
                    terms.update(word[n : n + 2] for n in range(len(word) - 1))
    skills = local_catalog("skill")
    terms.update(k for k in skills.names if 2 <= len(k) <= 40)
    terms.update(
        [
            "不",
            "未",
            "无",
            "只",
            "仅",
            "非",
            "我",
            "曾",
            "经",
            "没",
            "限",
            "前",
            "现",
            "是",
            "为",
            "由",
            "否",
            "对",
            "报表",
            "考核",
            "面试",
            "拒绝",
            "仅限",
            "从事",
            "亲自",
            "本人",
            "管理",
            "报告",
            "业务",
            "拿到",
            "保险",
            "客服",
            "统计",
            "薪资",
            "只做",
            "仅做",
            "从来",
            "统计",
            "司机",
            "他人",
            "主管",
            "交付",
            "培训",
            "只学",
            "已经",
            "协助",
            "旁听",
            "负责过",
            "参与过",
            "记录",
            "整理",
            "接触",
            "归档",
            "签约",
            "实际",
            "开车",
            "驾车",
            "接送",
            "专人",
            "独自",
            "出差",
            "岗位",
            "同事",
            "行政",
            "项目组",
            "承担",
        ]
    )
    keep = {w.casefold() for w in terms}
    lengths = {}
    for term in keep:
        lengths.setdefault(term[0], set()).add(len(term))
    sizes = {k: sorted(v, reverse=True) for k, v in lengths.items()}

    redactor = Redactor(())

    def extract(value):
        # Apply the normal release policy before masking. Otherwise a previously
        # private line could reappear, or shortened gaps join unrelated words.
        value = redactor.scrub(redactor.source(value))
        text = unicodedata.normalize("NFKC", value).casefold()
        allowed = [c if c in " ，,。；：!?、;:\n！/？" else "□" for c in text]
        for start in range(len(text)):
            for size in sizes.get(text[start], ()):
                if size > len(text) - start:
                    continue
                word = text[start : start + size]
                if word in keep:
                    allowed[start : start + size] = word
                    break
        safe = "".join(allowed)
        return safe.strip() if re.search("[a-z一-龥]", safe) else None

    return extract, skills


def features(owner, p, extract, skills):
    # Mask known entities before the conservative private-line filter. Without
    # this, one named employer drops the entire clause, including its action.
    # The names stay local even when the caller uses unmasked rule vocabulary.
    redactor = Redactor(
        [
            p.basic.name,
            *(w.company_name for w in p.work),
            *(w.project_name for w in p.projects),
            *(w.school_name for w in p.education),
        ]
    )
    archive = {}
    for table, (name, fields) in _FIELDS.items():
        entries = getattr(p, name)
        rows = archive[table] = []
        for n, item in enumerate([entries] if name == "basic" else entries, 1):
            row = {"id": n, "resume_id": owner, "source_revision": 1, "sort_no": n}
            for field in fields.split():
                value = getattr(item, field, None)
                if isinstance(value, str) and field not in _DATES:
                    value = extract(redactor.source(value))
                elif value is not None and field in _DATES:
                    value = value.isoformat()
                row[field] = int(value) if isinstance(value, bool) else value
            if name == "basic":
                code, label = city(item.current_location_raw or item.current_location)
                row.update(current_city_code=code, current_location=label)
            if name == "intents":
                code, label = city(
                    item.expected_city_raw or item.expected_city, "expected_city"
                )
                row.update(
                    expected_city_code=code,
                    expected_city=label,
                    expected_city_raw=label,
                )
                if not label and row.get("travel_acceptance") is None:
                    continue
            if name in {"projects", "work"}:
                row["position_concept_code"] = local_catalog("position").resolve(
                    item.position_title
                )
                if code := local_catalog("industry").resolve(item.industry_name):
                    row.update(
                        industry_concept_code=code,
                        industry_name=local_catalog("industry").labels[code],
                    )
            if table == "resume_skill":
                if not row.get("skill_name"):
                    continue
                row["concept_code"] = skills.resolve(item.skill_name)
            if table == "resume_certificate" and not row.get("certificate_name"):
                continue
            if (
                table == "resume_project_experience"
                and item.work_index is not None
                and 0 <= item.work_index < len(p.work)
            ):
                row["work_experience_id"] = item.work_index + 1
            rows.append(row)
    return archive


def _knowledge(archive, profile):
    # The employer identity stays in this process. The ordinary dimensions
    # builder receives only a per-profile ordinal and enabled industry codes.
    labels = local_catalog("industry").labels
    companies, industries = {}, {}
    for row, work in zip(archive["resume_work_experience"], profile.work, strict=True):
        if code := row.get("industry_concept_code"):
            industries[code] = {"reference": code, "label": labels[code]}
        if codes := employer_codes(work.company_name):
            ordinal = row["id"]
            row["company_id"] = ordinal
            companies[str(ordinal)] = {
                "id": ordinal,
                "reference": f"{row['resume_id']}/{ordinal}",
                "label": "□",
                "industry_json": list(codes),
            }
            for term in codes:
                industries[term] = {"reference": term, "label": labels[term]}
    return {"industry": industries, "company": companies}


def talent(owner, profile, complete, vocab, as_of):
    archive = features(owner, profile, *vocab)
    frozen = {
        "primary_resume_id": owner,
        "sources": [{"resume_id": owner, "revision": 1}],
        "facts": archive,
        "knowledge": _knowledge(archive, profile),
        "work_confirmed_on": as_of.date().isoformat(),
    }
    dimensions = generate_dimensions(frozen, as_of)
    occupation = occupational_facts(frozen, dimensions, as_of)
    # Mirror the published practice signal. A keyword in the job or résumé
    # vocabulary alone must never set the practice flag.
    catalog = vocab[1]
    practiced = {
        code
        for episode in occupation.experiences
        if not episode.historical
        for skill in episode.skills
        if skill.evidence
        and (code := skill.concept_code or catalog.resolve(skill.name))
        and code in catalog.labels
    }
    summary = summarize(frozen, dimensions, as_of)
    metrics = career_metrics(frozen, summary, as_of.date())
    months = metrics["total_work_months"]
    proof = []
    if months is not None:
        archive_basis = metrics["total_work_basis"] == "RESUME_ARCHIVE"
        table = "resume_basic" if archive_basis else "resume_work_experience"
        for row in archive[table]:
            claim = (
                str(row["total_work_months"])
                if archive_basis
                else f"{row['start_date']}—{row['end_date'] or '至今'}"
            )
            proof.append(
                ProfileEvidence(
                    resume_id=str(owner),
                    revision=1,
                    source_type=table,
                    record_id=str(row["id"]),
                    snippet=claim,
                )
            )
    snapshot = PublishedMatchFacts(
        feature_groups=_feature_groups(frozen, summary),
        occupational_facts=occupation,
        facet_version=1,
        lexicon_version=1,
        total_work_months=months,
        ongoing_confirmed_ym=ongoing_confirmed_ym(frozen),
        work_evidence=proof,
    )
    basics = PublishedDemographics(
        owner,
        1,
        1,
        current_city_code=archive["resume_basic"][0].get("current_city_code"),
        current_location=archive["resume_basic"][0].get("current_location"),
        **{
            k: getattr(profile.basic, k)
            for k in ["gender_code", "birth_year", "birth_month", "birth_day"]
        },
    )
    doc = _encode_talent(
        {"id": owner, "retention_until": None, "next_recheck_on": None},
        {
            "profile_id": owner,
            "profile_version": 1,
            "published_resume_id": owner,
            "published_resume_revision": 1,
            "source_manifest": {"sources": frozen["sources"]},
        },
        1,
        snapshot,
        basics,
        (None, RecommendationProfileSummary()),
    )
    doc.update(
        source_key=digest(archive),
        recall_tie=recall_tie(owner),
        source_generation=1,
        signals=[],
        kb_evidence=[],
        practices=[],
        skills=sorted(
            practiced
            | {
                row["concept_code"]
                for row in archive["resume_skill"]
                if row.get("concept_code")
            }
        ),
        practiced_skills=sorted(practiced),
        business_refs=[],
        practice_refs=[],
        skill_hints=[],
    )
    sources = {
        f"{e.source.source_type}.{e.source.record_id}": list(_own_clauses(e))
        for e in occupation.experiences
        if not e.historical
    }
    doc.update(
        kb_hints._encode(
            local_catalog("industry"), local_catalog("skill"), sources, [], job=False
        )
    )
    # Align with talent_documents. An approved occurrence in the cited work
    # can retrieve a profile even without the stronger practice signal.
    doc["skills"] = sorted(
        set(doc["skills"])
        | {item["ref"] for item in doc["kb_evidence"] if item["kind"] == "skill"}
    )
    _add_birth_bounds(doc, as_of.date())
    light, proof = split_talent(doc, as_of.date(), store_packet=False)
    doc.update(light)
    doc.update(proof)
    data = {
        "archive": archive,
        "metrics": {"assessed_at": as_of.isoformat()},
        "sources": {owner: 1},
        "primary_id": owner,
        "facts": [],
        "name": None,
        "companies": {},
        "status": {},
        "basic": {},
        "coverage_scores": [],
        "findings": [],
        "evidence": [],
    }
    doc.update(talent_search.build(doc, data))
    for unit in doc["experiences"]:
        if unit["kind"] != "work":
            unit.update(episode_terms(unit, local_catalog))
            continue
        # Derive only the retrieval codes from the same in-memory work row.
        # The unmasked employer, department and title never enter the index.
        work = profile.work[int(unit["scope_id"].rsplit("/", 1)[-1]) - 1]
        candidate = unit | {
            "company": work.company_name,
            "department": work.department_name,
            "position": work.position_title,
            "role": work.role_name,
        }
        work_recall_hints(candidate, local_catalog)
        # Retain only public catalog terms in the masked replay. Unregistered
        # titles, companies and excerpts cannot be copied from a source document.
        keywords = episode_terms(candidate, local_catalog)
        # Cues can span arbitrary text between two controlled tokens. Do not
        # carry the original match from an employer, title or department.
        keywords["occupation_basis"] = [
            {k: v for k, v in record.items() if k != "matched"}
            for record in keywords["occupation_basis"]
            if record["code"] or record["basis"] in {"cue", "activity", "action"}
        ]
        for kind in ("position", "skill", "industry"):
            safe = {r["key"] for r in keywords["occupation_basis"] if r["kind"] == kind}
            keywords[kind + "_keywords"] = [
                k for k in keywords[kind + "_keywords"] if k in safe
            ]
        keywords["position_keys"] = [
            k for k in keywords["position_keys"] if k in keywords["position_keywords"]
        ]
        unit.update(keywords)
        for name in ("employer_industry_hint_code", "position_hint_code"):
            if name in candidate:
                unit[name] = candidate[name]
    talent_search.compact_facts(doc)
    doc["vector_count"] = sum(
        u["input_state"] == "eligible" for u in doc["experiences"]
    )
    if not complete:
        for section in doc["evidence_coverage"].values():
            section["incomplete"] = True
    talent_search.material_summary(doc)
    return doc
