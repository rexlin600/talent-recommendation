"""Build reproducible introductory descriptions from local industry names and taxonomy."""
import argparse
from collections import Counter, defaultdict
import json
from pathlib import Path
import re

from sqlalchemy import create_engine, select
from app.core.config import Settings
from app.models.knowledge import CATALOGS
from app.services.knowledge.management import receipt, write_changes
from app.services.knowledge.mapping_catalog import catalog_transaction

# Ordered: longer, industry-specific activity signatures take precedence.
RULES = (
    (r"(.+?)研究和试验发展", "{0}领域的应用或基础研究、试验验证及研发成果转化服务。"),
    (r"(.+?)制造$", "生产{0}及配套制品，主要覆盖原材料或零部件准备、加工装配和成品检验。"),
    (r"(.+?)机(械)?$", "用于{0}相关作业的机械设备，业务包括设备研发制造、销售和配套维护。"),
    (r"(.+?)批发$", "面向零售商、企业或机构批量供应{0}，涉及采购、库存和渠道分销。"),
    (r"(.+?)零售$", "通过门店或线上渠道向消费者销售{0}，涉及选品、陈列和售后服务。"),
    (r"(.+?)加工$", "围绕{0}开展生产加工，通常包括来料准备、工序控制和成品质量检验。"),
    (r"(.+?)工程$", "围绕{0}实施建设、设备安装或技术改造，涉及施工管理、质量验收和现场交付。"),
    (r"(.+?)学校?教育$", "提供{0}阶段的教育活动，包括教学组织、课程实施和学校服务。"),
    (r"(.+?)培训$", "面向相关学习者提供{0}培训，包括课程安排、训练实施和学习效果评估。"),
    (r"(.+?)租赁$", "向个人或机构提供{0}的有偿使用，主要包括租赁交付、合同履行和资产维护。"),
    (r"(.+?)维修$", "对{0}提供故障检查、修理更换及维护服务，帮助设备恢复正常使用。"),
    (r"(.+?)修理$", "对{0}进行检查与修复，业务包括故障确认、配件更换和完工检测。"),
    (r"(.+?)运输$", "组织{0}运输与途中保障，业务涉及运力调配、运输执行和到达交接。"),
    (r"(.+?)供应$", "组织{0}的采购或生产及供给，包括配套设施运行、供应保障和交付管理。"),
    (r"(.+?)经营$", "围绕{0}开展经营和日常运营管理，涉及资源配置、客户服务及履约交付。"),
    (r"(.+?)采选$", "对{0}资源开展开采和矿物分选，主要包括矿石采出、破碎筛分和选矿。"),
    (r"(.+?)勘查$", "对{0}相关资源或地质条件进行调查、取样测绘及地质评价。"),
    (r"(.+?)咨询$", "面向相关主体提供{0}方面的专业分析、方案建议和实施支持。"),
    (r"(.+?)代理$", "受委托处理{0}业务，包括材料准备、办理协调与进度跟踪。"),
    (r"(.+?)制造业$", "以{0}的工业生产、加工、装配和成品质量控制为主要业务。"),
    (r"(.+?)教育$", "围绕{0}开展课程教学、学习支持与教务服务，面向对应的学习阶段或群体。"),
    (r"(.+?)住宿$", "提供{0}形式的住宿接待，涉及客房管理、预订办理和住客服务。"),
    (r"(.+?)种植$", "开展{0}的栽培、田间养护和采收，形成农产品供给。"),
    (r"(.+?)饲养$", "从事{0}的养殖、饲养管理和出栏供应等生产活动。"),
    (r"(.+?)开发$", "从事{0}的设计、研发或项目建设，并提供成果交付及配套支持。"),
    (r"(.+?)治理$", "针对{0}开展问题调查、治理实施、运行维护与效果监测。"),
    (r"(.+?)管理$", "提供{0}管理相关业务，主要包括日常运营、资源协调和服务质量管理。"),
    (r"(.+?)部件$", "为{0}提供配套部件，活动涉及部件设计制造、供应和质量控制。"),
)


def description(row, rows, children, overrides):
    title = row["concept_name"]
    if title in overrides:
        return overrides[title], "业务范围释义"
    examples = children.get(row["concept_code"], [])
    if examples:
        labels = list(dict.fromkeys(x["concept_name"] for x in examples if x["concept_name"] != title))[:4]
        if labels:
            return f"围绕{title}开展行业经营和专业服务。目录中的细分范围包括{'、'.join(labels)}。", "目录下级举例"
    for pattern, template in RULES:
        if m := re.fullmatch(pattern, title):
            return template.format(m[1]), "行业名称与活动类型"
    parent = rows.get(row["parent_code"])
    if parent and parent["concept_name"] != title:
        prefix = f"{parent['concept_name']}下的细分行业。"
    else:
        prefix = ""
    if title.endswith("平台"):
        return prefix + f"通过{title}组织供需对接、在线服务和平台运营。", "目录语义初稿"
    if title.endswith("发电"):
        return prefix + f"以{title[:-2]}为主要能源或技术路径发电，涉及发电设施运行与电能输出。", "目录语义初稿"
    if title.endswith("服务"):
        return prefix + f"面向有相应需求的客户提供{title}，涵盖业务受理、专业服务实施及结果交付。", "目录语义初稿"
    if title.endswith(("材料", "制品", "设备", "仪器", "用品", "工具", "产品")):
        return prefix + f"围绕{title}的设计、生产和供应开展经营，并提供质量检验或必要的配套服务。", "目录语义初稿"
    if title.endswith("技术"):
        return prefix + f"围绕{title}的研发、工程应用和技术服务开展经营。", "目录语义初稿"
    return prefix + f"覆盖以{title}为主要业务对象的经营活动；与上位行业及并列词条分别记录。", "目录边界初稿"


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--schema", required=True)
    p.add_argument("--overrides", required=True, type=Path)
    p.add_argument("--output", required=True, type=Path)
    p.add_argument("--apply", action="store_true")
    args = p.parse_args()
    engine = create_engine(Settings().require_database_url())
    if engine.url.host not in {"127.0.0.1", "localhost", "::1"} or engine.url.database != args.schema:
        p.error("select the explicitly intended local schema")
    overrides = {}
    for line in args.overrides.read_text().splitlines():
        if line.strip() and not line.startswith("#"):
            name, value = line.split("|", 1)
            if name in overrides or not 12 <= len(value) <= 512:
                raise ValueError(f"释义重复或长度不合理：{name}")
            overrides[name] = value
    kb = CATALOGS["industry"].table
    with engine.connect() as c, catalog_transaction(c, "industry"):
        rows = {r["concept_code"]: r for r in c.execute(select(kb).where(kb.c.is_deleted == 0)).mappings()}
        children = defaultdict(list)
        for row in rows.values():
            children[row["parent_code"]].append(row)
        for child_rows in children.values():
            child_rows.sort(key=lambda x: x["concept_name"])
        missing = set(overrides) - {r["concept_name"] for r in rows.values()}
        if missing:
            raise ValueError("释义标题不存在：" + "、".join(sorted(missing)))
        entries, stats = [], Counter()
        for ref, row in sorted(rows.items()):
            if row["description"]:
                stats["已保留原描述"] += 1
                continue
            value, basis = description(row, rows, children, overrides)
            stats[basis] += 1
            entries.append({"code": ref, "name": row["concept_name"], "description": value, "basis": basis})
            if args.apply:
                actor = "system:industry-description-review"
                outcome = write_changes(c, "industry", ref, row, {"description": value}, actor)
                receipt(c, catalog="industry", action="edit", target=ref, source="judge",
                        scope="catalog", actor=actor, reason="补充行业业务说明；依据：" + basis,
                        result=outcome)
        args.output.write_text(json.dumps({"stats": dict(stats), "rows": entries},
                                         ensure_ascii=False, indent=2) + "\n")
    print(json.dumps({"catalog_rows": len(rows), "changed": len(entries), "stats": dict(stats)},
                     ensure_ascii=False))


if __name__ == "__main__":
    main()
