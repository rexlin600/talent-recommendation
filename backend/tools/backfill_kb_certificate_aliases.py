"""Apply scope-preserving names for exact certificate identifiers and levels."""
import argparse
from collections import defaultdict
import json,re
from pathlib import Path
from sqlalchemy import create_engine,select
from app.core.config import Settings
from app.common.util.knowledge_util import catalog_array
from app.common.util.resume_text_util import resume_lookup_key
from app.models.knowledge import CATALOGS
from app.services.knowledge.management import receipt
from app.services.knowledge.mapping_catalog import catalog_transaction,publish_alias


def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("--schema",required=True)
    p.add_argument("--input",required=True,type=Path)
    p.add_argument("--output",required=True,type=Path)
    p.add_argument("--apply",action="store_true")
    a=p.parse_args()
    e=create_engine(Settings().require_database_url())
    if e.url.host not in ('127.0.0.1','localhost','::1') or e.url.database!=a.schema:
        p.error('select the explicitly intended local schema')
    kb=CATALOGS['certificate'].table
    manual=defaultdict(list)
    for line in a.input.read_text().splitlines():
        title,alias=line.split('|',1);manual[title].append(alias)
    result=[];skipped=[]
    with e.connect() as c,catalog_transaction(c,'certificate'):
        rows=list(c.execute(select(kb).where(kb.c.is_deleted==0)).mappings())
        owners=defaultdict(set); plans=defaultdict(list)
        for row in rows:
            title=row['certificate_name']; code=row['id']
            for spelling in (title,*catalog_array(row['aliases'])):
                owners[resume_lookup_key(spelling)].add(code)
            if row['state']!=1:continue
            names=list(manual[title])
            if m:=re.fullmatch(r'计算机技术与软件专业技术资格（((?:初|中|高)级)·(.+?)）',title):
                names.append('软考'+m[1]+m[2]+'证书')
            if m:=re.fullmatch(r'教师资格证书（(.+?)）',title):
                names.append(m[1]+'教师资格证')
            if m:=re.fullmatch(r'(职业技能等级证书|国家职业资格证书)（(.+)·([一二三四五]级)）',title):
                names.append(m[2]+'·'+m[3]+m[1])
            for label in names:plans[resume_lookup_key(label)].append((row,title,label))
        for key,picks in plans.items():
            if len({row['id'] for row,_,_ in picks})!=1:
                skipped.append(key);continue
            row,title,label=picks[0]
            if owners[key]:
                if owners[key]!={row['id']}:skipped.append(key)
                continue
            if a.apply:
                actor='system:certificate-metadata-review'
                publish_alias(c,'certificate',str(row['id']),label,[{row['issuer_name']}],actor)
                receipt(c,catalog='certificate',action='alias',target=str(row['id']),source='judge',scope='catalog',
                        actor=actor,reason='明确名称简写，保留等级、方向和发证机构限定，不合并不同证书。',
                        result={'alias':key})
            result.append(dict(code=row['concept_code'],name=title,alias=label))
            owners[key].add(row['id'])
    a.output.write_text(json.dumps(dict(added=result,skipped=skipped),ensure_ascii=False,indent=2)+'\n')
    print(dict(aliases_added=len(result),unique_certs=len({r['code'] for r in result}),held=len(skipped)))


if __name__=='__main__':
    main()
