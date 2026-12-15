"""Publish per-entity business descriptions and derive supported industry tags atomically."""
import argparse
from collections import Counter, defaultdict
import json
from pathlib import Path
from urllib.parse import urlsplit

from sqlalchemy import create_engine, select
from app.core.config import Settings
from app.common.util.knowledge_util import catalog_array
from app.models.knowledge import CATALOGS
from app.services.knowledge.management import receipt, write_changes
from app.services.knowledge.mapping_catalog import catalog_transaction

ACTOR = "system:company-disclosure-review"


def review(c, records, *, apply):
    company, industry = (CATALOGS[n].table for n in ("company", "industry"))
    valid = defaultdict(list)
    for code, name in c.execute(select(industry.c.concept_code,industry.c.concept_name).where(
        industry.c.state==1,industry.c.is_deleted==0)):
        valid[name].append(code)
    changes=[]
    seen=set()
    for name, credit, business, sectors, url, evidence in records:
        if credit in seen or len(credit)!=18 or urlsplit(url).scheme!="https":
            raise ValueError("企业身份或披露来源不合规")
        seen.add(credit)
        rows=list(c.execute(select(company).where(company.c.unified_code==credit,
                                                   company.c.state==1,company.c.is_deleted==0)).mappings())
        if len(rows)!=1 or rows[0]["company_name"]!=name:
            raise ValueError(f"企业名称和信用代码不能唯一核对：{name}")
        row=rows[0]
        sectors=sectors.split("、")
        if not sectors or any(len(valid[s])!=1 for s in sectors) or len(set(sectors))!=len(sectors):
            raise ValueError(f"行业目标不能唯一核对：{name}")
        ref=str(row["id"])
        before={"main_business":row["main_business"],"industry_json":catalog_array(row["industry_json"])}
        after={"main_business":business,"industry_json":[valid[s][0] for s in sectors]}
        if before==after:
            continue
        if apply:
            # Both writes share the catalog write transaction. A failure rolls back both.
            if before["main_business"]!=business:
                write_changes(c,"company",ref,row,{"main_business":business},ACTOR)
            if before["industry_json"]!=after["industry_json"]:
                write_changes(c,"company",ref,row,{"industry_json":after["industry_json"]},ACTOR)
            receipt(c,catalog="company",action="edit",target=ref,source="judge",scope="catalog",
                    actor=ACTOR,reason=evidence,result={"original":before,"reviewed":after,
                    "public_disclosure_url":url,"validated_company_code":credit})
        changes.append({"company":name,"credit_code":credit,"before":before,"after":after,
                        "industry_names":sectors,"public_disclosure_url":url,"basis":evidence})
    return changes


def census(c):
    company=CATALOGS["company"].table
    items=list(c.execute(select(company.c.id,company.c.unified_code,company.c.company_name,
        company.c.main_business,company.c.industry_json,company.c.updated_by).where(
            company.c.state==1,company.c.is_deleted==0)).mappings())
    frequencies=Counter(x["main_business"] for x in items)
    counts=Counter()
    audit=[]
    for row in items:
        has_industry=bool(catalog_array(row["industry_json"]))
        repeated=frequencies[row["main_business"]]
        if row["updated_by"] == ACTOR and has_industry:
            state = "verified_disclosure"
        elif repeated > 1:
            state = "review_existing_template" if has_industry else "source_needed_template"
        else:
            state = "review_existing_industry" if has_industry else "source_needed_industry"
        counts[state]+=1
        audit.append({"id":row["id"],"credit_code":row["unified_code"],"name":row["company_name"],
                      "review_status":state,"description_reuse_count":repeated,
                      "industry_json":catalog_array(row["industry_json"])})
    return {"total":len(items),"distinct_business_descriptions":len(frequencies),
            "current_status":dict(counts),"worklist":audit}


def main():
    cli=argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--schema",required=True)
    cli.add_argument("--input",required=True,type=Path)
    cli.add_argument("--output",required=True,type=Path)
    cli.add_argument("--census",required=True,type=Path)
    cli.add_argument("--apply",action="store_true")
    a=cli.parse_args()
    engine=create_engine(Settings().require_database_url())
    if engine.url.host not in {"127.0.0.1","localhost","::1"} or engine.url.database!=a.schema:
        cli.error("choose the explicitly intended local schema")
    records=[line.split("|") for line in a.input.read_text().splitlines() if line.strip()]
    with engine.connect() as c,catalog_transaction(c,"company"):
        data=review(c,records,apply=a.apply)
        inventory=census(c)
    a.output.write_text(json.dumps(data,ensure_ascii=False,indent=2)+"\n")
    a.census.write_text(json.dumps(inventory,ensure_ascii=False,indent=2)+"\n")
    print(json.dumps({"change_count":len(data),**{k:v for k,v in inventory.items() if k!="worklist"}},
                     ensure_ascii=False))


if __name__=="__main__":
    main()
