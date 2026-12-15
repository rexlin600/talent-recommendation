"""Fill certificate domain and documented validity without inferring an issuer by title alone."""
import argparse
from collections import Counter,defaultdict
import json,re
from pathlib import Path

from sqlalchemy import create_engine, select
from app.core.config import Settings
from app.common.util.knowledge_util import catalog_array
from app.models.knowledge import CATALOGS
from app.services.knowledge.management import receipt,write_changes
from app.services.knowledge.mapping_catalog import catalog_transaction

LEVEL_SOURCE = "https://jshrss.jiangsu.gov.cn/art/2026/7/15/art_93529_11804116.html"
TEACHER_SOURCE = "https://zwdt.sh.gov.cn/govPortals/bsfw/item/d131c4b8-4047-44b4-b293-8ffd74990a08"


def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("--schema",required=True)
    p.add_argument("--rules",required=True,type=Path)
    p.add_argument("--output",required=True,type=Path)
    p.add_argument("--apply",action="store_true")
    a=p.parse_args()
    engine=create_engine(Settings().require_database_url())
    if engine.url.host not in {"localhost","127.0.0.1","::1"} or engine.url.database!=a.schema:
        p.error("choose the explicitly intended local schema")
    kb, industry=(CATALOGS[n].table for n in ("certificate","industry"))
    patterns=[(re.compile(pat),sector.split("、")) for pat,sector in
              (line.rsplit("|",1) for line in a.rules.read_text().splitlines() if line.strip())]
    counts=Counter(); recorded=[]
    with engine.connect() as c,catalog_transaction(c,"certificate"):
        names=defaultdict(list)
        for ref,label in c.execute(select(industry.c.concept_code,industry.c.concept_name).where(
            industry.c.is_deleted==0,industry.c.state==1)):
            names[label].append(ref)
        missing={s for _,ss in patterns for s in ss if len(names[s])!=1}
        if missing:
            raise ValueError("行业未唯一命中："+"、".join(sorted(missing)))
        rows=list(c.execute(select(kb).where(kb.c.is_deleted==0,kb.c.state==1)).mappings())
        counts["total"]=len(rows)
        for r in rows:
            title=r["certificate_name"]
            changes={};evidence={}
            sectors=next((nameset for pat,nameset in patterns if pat.search(title)),[])
            if not catalog_array(r["industry_json"]) and sectors:
                changes["industry_json"]=[names[label][0] for label in sectors]
                evidence["industry_basis"]="按证书名称中的明确职业场景配置适用行业，不限制持证人从业范围"
                counts["industry_added"]+=1
            if r["validity_months"] is None:
                if title.startswith("职业技能等级证书（") and r["issuer_name"].strip():
                    changes["validity_months"]=0;evidence["validity_url"]=LEVEL_SOURCE
                elif re.match(r"^教师资格证书（(?:幼儿园|小学|初级中学|高级中学|中等职业学校)",title):
                    changes["validity_months"]=0;evidence["validity_url"]=TEACHER_SOURCE
                    evidence["qualification_note"]="仅资格证本身；定期注册要求另行核验。"
                if "validity_months" in changes:
                    counts["validity_added"]+=1
            if not changes: continue
            rec=dict(code=r["concept_code"],name=title,issuer=r["issuer_name"],
                     before={k:r[k] for k in changes},after=changes,evidence=evidence)
            recorded.append(rec)
            if a.apply:
                actor="system:certificate-metadata-review"
                result=write_changes(c,"certificate",str(r["id"]),r,changes,actor)
                receipt(c,catalog="certificate",action="edit",target=str(r["id"]),source="judge",
                        scope="catalog",actor=actor,reason="根据业务范围及正式证书有效期规则补辅助信息",
                        result={**result,**evidence})
        a.output.write_text(json.dumps(dict(counts=counts,changes=recorded),ensure_ascii=False,indent=2)+"\n")
    print(json.dumps(dict(counts),ensure_ascii=False))

if __name__=="__main__":
    main()
