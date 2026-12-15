"""Apply reviewed, non-gating metadata to newly staged position skill proposals."""
import argparse
from collections import defaultdict
import json
from pathlib import Path

from sqlalchemy import create_engine, select
from app.core.config import Settings
from app.common.util.knowledge_util import catalog_array
from app.models.knowledge import CATALOGS
from app.services.knowledge.management import receipt, write_changes
from app.services.knowledge.mapping_catalog import catalog_transaction


def adjust(c, actions, apply):
    kb=CATALOGS["skill"].table
    rows={r["concept_code"]:r for r in c.execute(select(kb).where(kb.c.is_deleted==0)).mappings()}
    names=defaultdict(list)
    for code,r in rows.items():
        if r["state"] in (1,3):
            names[r["concept_name"]].append(code)

    def target(name, exact=None):
        if exact:
            row=rows.get(exact)
            if row and row["state"] in (1,3) and row["concept_name"]==name:
                return exact
            return None
        refs=names[name]
        return refs[0] if len(refs)==1 else None

    all_links=defaultdict(dict)
    parents={}
    skipped=[]
    for a in actions:
        source=target(a["child"]); dest=target(a["target"],a.get("target_ref"))
        if (not source or not dest or source==dest or rows[source]["state"]!=3
            or rows[source]["created_by"]!="system:position-skill-lexicon"):
            skipped.append({"child":a["child"],"target":a["target"]});continue
        if a["type"]=="related":
            all_links[source][dest]=a["reason"]
        elif a["type"]=="parent":
            child=rows[source];parent=rows[dest]
            if parent["state"]!=1 or child["skill_kind"]!=parent["skill_kind"]:
                skipped.append({"child":a["child"],"target":a["target"]});continue
            seen={source}
            cur=dest
            while cur:
                if cur in seen:
                    raise ValueError("技能层级存在循环")
                seen.add(cur)
                row=rows.get(cur)
                if not row or row["state"]!=1:
                    raise ValueError("上级链存在无效引用")
                cur=row["parent_code"]
            if source in parents and parents[source][0]!=dest:
                raise ValueError("不允许同批为技能选择两个上级")
            parents[source]=(dest,a["reason"])
        else:
            raise ValueError("仅支持 RELATED 或 BROADER，不能发布硬匹配")
    changes=[]
    for ref in sorted(all_links.keys() | parents.keys()):
        row=rows[ref]; edit={};evidence={}
        already=catalog_array(row["related_json"])
        new=[dst for dst in all_links[ref] if dst not in already
             and dst!=row["parent_code"] and dst!=parents.get(ref,(None,))[0]]
        if new:
            edit["related_json"]=[*already,*new]
            evidence["related"]={k:all_links[ref][k] for k in new}
        if ref in parents:
            dest,why=parents[ref]
            if row["parent_code"] and row["parent_code"]!=dest:
                raise ValueError("不得覆盖已有技能上级")
            if row["parent_code"]!=dest:
                edit.update(parent_code=dest,level_no=int(rows[dest]["level_no"])+1)
                evidence["parent"]=why
        if not edit:
            continue
        if apply:
            actor="system:position-skill-lexicon"
            result=write_changes(c,"skill",ref,row,edit,actor)
            receipt(c,catalog="skill",action="edit",target=ref,source="judge",scope="catalog",
                    actor=actor,reason="岗位词表候选元数据；关联与上级不用于硬条件",
                    result={**result,"basis":evidence})
        changes.append(dict(code=ref, name=row["concept_name"], related_added=len(new),
                            parent_added=int("parent_code" in edit), changes=edit))
    return dict(rows=changes,skipped=skipped,related_added=sum(r["related_added"] for r in changes),
                parents_added=sum(r["parent_added"] for r in changes))


def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("--schema",required=True)
    p.add_argument("--input",required=True,type=Path)
    p.add_argument("--output",required=True,type=Path)
    p.add_argument("--apply",action="store_true")
    a=p.parse_args()
    e=create_engine(Settings().require_database_url())
    if e.url.host not in {"localhost","127.0.0.1","::1"} or e.url.database!=a.schema:
        p.error("select the explicitly intended local schema")
    with e.connect() as c,catalog_transaction(c,"skill"):
        result=adjust(c,json.loads(a.input.read_text()),a.apply)
    a.output.write_text(json.dumps(result,ensure_ascii=False,indent=2)+"\n")
    print(json.dumps({k:v for k,v in result.items() if k not in {"rows","skipped"}},ensure_ascii=False))

if __name__=="__main__":
    main()
