"""Populate language descriptions using explicit terminology and the maintained catalog hierarchy."""
import argparse
from collections import Counter
import json
from pathlib import Path
from sqlalchemy import bindparam,create_engine,select
from app.core.config import Settings
from app.common.util.knowledge_util import catalog_array
from app.models.knowledge import CATALOGS
from app.services.knowledge.management import receipt
from app.services.knowledge.mapping_catalog import catalog_transaction,next_revision

COMMON={
    "汉语":"本库的宏语言词条，归集普通话及已建立层级的汉语方言，不代表掌握任意一个具体方言。",
    "普通话":"现代标准汉语的口语标准；用于标识普通话沟通、教学或水平测试，不与全部官话方言等同。",
    "英语":"英语语种，用于英语听说读写、教育及商务使用场景，不区分地区变体或能力级别。",
    "阿拉伯语":"阿拉伯语语种的总称；需区分现代标准阿拉伯语与地区口语时另行核对具体要求。",
    "日语":"日语语种，用于标识日语沟通与文书能力，不将语种词条等同日语能力考试等级。",
    "韩语":"韩语语种，用于标识韩语口头和书面交流，不含具体能力等级。",
    "粤语":"汉语的粤方言相关叫法，具体使用情境可区分广州话、香港粤语等区域变体。",
    "广东话":"粤方言通称，也常称粤语；适用于粤语沟通的检索，粤语不同地方变体不自动等同。",
    "官话":"汉语的一组方言，涵盖本库登记的多种次方言；不是普通话能力的同义标签。",
    "西班牙语":"西班牙语语种；本词条不区分西班牙或拉丁美洲的表达差异。",
    "葡萄牙语":"葡萄牙语语种；本词条不区分葡萄牙及巴西等地的语音、用词差异。",
    "法语":"法语语种，用于法语书面和口头能力的检索，不预设具体地区或资格证书。",
    "德语":"德语语种，可用于识别德语交流要求；具体标准、口语变体和等级需另行说明。",
    "俄语":"俄语语种，本词条仅说明使用语言，不代表翻译专业资质或熟练度。",
    "乌克兰语":"乌克兰语语种，与俄语为不同词条，不按地理接近做等价匹配。",
    "意大利语":"意大利语语种，用于目录识别，不包含地区方言或具体熟练等级。",
    "印地语":"印地语语种；不同于作为地理统称的“印度语言”，不包含该国其他语种。",
    "泰语":"泰语语种；不应把本词条扩展至其他使用相近文字或分布在邻近地区的语言。",
    "越南语":"越南语语种，词条用于区分语言要求，不代表方言、听说或文书熟练度。",
    "马来语":"本库收录的马来语词条，与单列的印度尼西亚语分别检索，不自动互换。",
    "印度尼西亚语":"本库收录的印度尼西亚语词条，通常可检索到印尼语的常用表达。",
    "缅甸语":"缅甸语语种；不将国别标签当成其他缅甸境内语种的同义词。",
    "土耳其语":"土耳其语语种；不因语言亲属关系而等同其他突厥语族词条。",
    "波斯语":"波斯语词条；实际要求如需区分国别标准或地区变体，应单独注明。",
    "蒙古语":"蒙古语语种；不同文字系统及地区变体的能力需要结合具体使用场景。",
    "藏语":"藏语词条；在需区分具体方言或口语地区时，以已核实的词条或使用场景为准。",
    "壮语":"壮语词条；地区语音和表达可能不同，本词条不代表了解任一指定变体。",
    "闽南话":"本库闽语下的方言词条；闽南语不同地域变体不能自动认定为相同。",
    "上海话":"本库吴语下的地方方言词条，可用沪语等别名查找，不泛指全部吴语。",
    "世界语":"人工规划的国际辅助语言，用于识别世界语学习及交流场景。",
    "拉丁语":"古典文献及部分学术、宗教场景使用的历史语言，不能按名称推断现代口语能力。",
}


def describe(r, parents):
    title=r["concept_name"]; kind=r["language_kind"]; parent=parents.get(r["parent_code"])
    if title in COMMON:return COMMON[title]
    if kind=="地区检索称谓":
        return f"“{title}”是本库按地名收录的地方话检索称谓。它不等于已经核实的语种或方言归属；同一地区可能通行多种语言。"
    if kind=="地区通称":
        return f"“{title}”是按地域使用的方言通称。"+(
            f"本库将它编入“{parent}”下用于检索，不据此认定该地区所有口音都相同。"
            if parent else "具体指向因使用场景而异，不作为独立语种的确定归属。")
    if parent:
        return f"本库将“{title}”作为“{parent}”下的{kind or '语言变体'}收录，用于检索相应的语言使用场景；不与上级或其他地区变体视为等价。"
    aliases=[a for a in catalog_array(r["aliases"]) if isinstance(a,str) and a.strip()!=title][:2]
    if aliases:
        return f"本库收录的{kind or '语言'}词条，别称包括{'、'.join(aliases)}。具体地区变体与熟练程度需随实际场景标注。"
    return f"“{title}”是本库单独登记的{kind or '语言'}词条，用于语种检索与标注；本词条不额外判断口音、书写能力或地域变体。"


def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("--schema",required=True)
    p.add_argument("--output",required=True,type=Path)
    p.add_argument("--apply",action="store_true")
    a=p.parse_args()
    e=create_engine(Settings().require_database_url())
    if e.url.host not in ("localhost","127.0.0.1","::1") or e.url.database!=a.schema:
        p.error("choose an explicitly selected local database")
    kb=CATALOGS["language"].table
    with e.connect() as c,catalog_transaction(c,"language"):
        rows=list(c.execute(select(kb).where(kb.c.is_deleted==0)).mappings())
        parents={r["concept_code"]:r["concept_name"] for r in rows}
        counts=Counter(); output=[]
        for r in rows:
            if r["description"]:continue
            description=describe(r,parents)
            if not 8<=len(description)<=512:raise ValueError("invalid language description")
            counts[r["language_kind"] or "目录语种"]+=1
            output.append({"id":r["id"],"code":r["concept_code"],"description":description})
        if a.apply and output:
            actor="system:language-description-review"
            rev=next_revision(c,kb)
            stmt=kb.update().where(kb.c.id==bindparam("row_id"),kb.c.description.is_(None)).values(
                description=bindparam("notes"),updated_by=actor,catalog_revision=rev)
            for start in range(0,len(output),500):
                batch=output[start:start+500]
                if c.execute(stmt,[{"row_id":r["id"],"notes":r["description"]} for r in batch]).rowcount!=len(batch):
                    raise RuntimeError("description update count mismatch")
            receipt(c,catalog="language",action="edit",target="language-description-backfill",
                    source="judge",scope="catalog",actor=actor,reason="补语种和方言说明；地区检索称谓不推断方言归属。",
                    result={"rows":len(output),"categories":dict(counts),"catalogRevision":rev})
        a.output.write_text(json.dumps(dict(total=len(rows),added=output,counts=counts),
                                       ensure_ascii=False,indent=2)+"\n")
    print(dict(total=len(rows),added=len(output),categories=dict(counts)))

if __name__=="__main__":
    main()
