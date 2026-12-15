"""Populate only unambiguous company industry codes from reviewed business descriptions."""
import argparse
from collections import Counter, defaultdict
from hashlib import sha256
import json
from pathlib import Path
import unicodedata

from sqlalchemy import bindparam, create_engine, select
from app.core.config import Settings
from app.common.util.knowledge_util import catalog_array
from app.models.knowledge import CATALOGS
from app.services.knowledge.management import receipt
from app.services.knowledge.mapping_catalog import catalog_transaction, next_revision


def key(t):
    return " ".join(unicodedata.normalize("NFKC", t or "").split())


def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("--schema",required=True)
    p.add_argument("--rules",required=True,type=Path)
    p.add_argument("--output",required=True,type=Path)
    p.add_argument("--apply",action="store_true")
    a=p.parse_args()
    engine=create_engine(Settings().require_database_url())
    if engine.url.host not in {"localhost","127.0.0.1","::1"} or engine.url.database!=a.schema:
        p.error("select the explicitly intended local database")
    comp, sector = (CATALOGS[cat].table for cat in ("company","industry"))
    source_rules={}
    for line in a.rules.read_text().splitlines():
        text, labels=line.split("|",1)
        if not (text.strip() and labels.strip()) or key(text) in source_rules:
            raise ValueError("规则必须有公司主营业务原文、行业名称且不得重复")
        source_rules[key(text)]=labels.split("、")
    with engine.connect() as c,catalog_transaction(c,"company"):
        names=defaultdict(list)
        for ref,title in c.execute(select(sector.c.concept_code,sector.c.concept_name).where(
            sector.c.is_deleted==0,sector.c.state==1)):
            names[title].append(ref)
        unresolved=sorted({label for labels in source_rules.values() for label in labels if len(names[label])!=1})
        if unresolved:
            raise ValueError("行业名称缺失或非唯一："+"、".join(unresolved))
        data=[]; remaining=Counter(); repeated=Counter(); previous=0
        for row in c.execute(select(comp.c.id,comp.c.company_code,comp.c.main_business,comp.c.industry_json)
                              .where(comp.c.is_deleted==0,comp.c.state==1)).mappings():
            if catalog_array(row["industry_json"]):
                previous+=1;continue
            k=key(row["main_business"])
            if k not in source_rules:
                remaining[k]+=1;continue
            labels=source_rules[k]
            data.append(dict(rowid=row["id"],company_code=row["company_code"],
                             rule_fingerprint=sha256(k.encode()).hexdigest(),
                             industries=[names[label][0] for label in labels]))
            repeated[k]+=1
        report=dict(prior_with_industry=previous,backfill=len(data),unresolved=sum(remaining.values()),
                    hit_patterns=len(repeated),details=data,
                    unresolved_description_frequencies=remaining.most_common())
        if data and a.apply:
            actor="system:company-industry-review"
            revision=next_revision(c,comp)
            stmt=comp.update().where(comp.c.id==bindparam("key_id")).values(
                industry_json=bindparam("codes"),catalog_revision=revision,updated_by=actor)
            for start in range(0,len(data),500):
                batch=data[start:start+500]
                n=c.execute(stmt,[dict(key_id=r["rowid"],codes=r["industries"]) for r in batch]).rowcount
                if n!=len(batch):
                    raise RuntimeError("企业行业写入条数和预检不一致")
            receipt(c,catalog="company",action="edit",target="company-industry-backfill",
                    source="judge",scope="catalog",actor=actor,
                    reason="仅按本地维护的明确主营业务精确归类；不等于个人工作证据",
                    result={"rows":len(data),"catalogRevision":revision,
                            "rules_sha256":sha256(a.rules.read_bytes()).hexdigest()})
        a.output.write_text(json.dumps(report,ensure_ascii=False,indent=2)+"\n")
    print(json.dumps({k:v for k,v in report.items() if k not in {"details","unresolved_description_frequencies"}},
                     ensure_ascii=False))


if __name__=="__main__":
    main()
