#!/usr/bin/env python3
"""Audit Ankang public bulletin structure without exporting prose or contact data."""
import argparse, csv, hashlib, json, re
from collections import Counter, defaultdict
from html.parser import HTMLParser
from pathlib import Path

class Tables(HTMLParser):
    def __init__(self):
        super().__init__(convert_charrefs=True)
        self.tables=[]; self.depth=0; self.table=None; self.row=None; self.cell=None
    def handle_starttag(self,tag,attrs):
        if tag=='table':
            self.depth+=1
            if self.depth==1: self.table=[]
        if self.depth!=1: return
        if tag=='tr':
            assert self.row is None
            self.row=[]
        if tag in ('td','th') and self.row is not None:
            assert self.cell is None
            d=dict(attrs)
            spans=[int(d.get(key,'1')) for key in ('rowspan','colspan')]
            assert all(1<=n<=300 for n in spans)
            self.cell=[spans,[]]
        if self.cell is not None and tag in ('br','p','div'): self.cell[1].append(' ')
    def handle_endtag(self,tag):
        if self.depth==1:
            if tag in ('td','th') and self.cell is not None:
                spans,chunks=self.cell
                self.row.append((*spans,' '.join(''.join(chunks).replace('\u200b','').split())))
                self.cell=None
            if tag=='tr' and self.row is not None:
                self.table.append(self.row); self.row=None
            if tag=='table':
                assert self.row is None and self.cell is None
                self.tables.append(self.table)
                self.table=None
        if tag=='table': self.depth-=1
    def handle_data(self,text):
        if self.depth==1 and self.cell is not None: self.cell[1].append(text)

def grid(table):
    carry={}
    for i,row in enumerate(table,1):
        ans={k:v[1] for k,v in carry.items()}
        carry={k:(n-1,t) for k,(n,t) in carry.items() if n>1}
        c=0
        for rspan,cspan,t in row:
            while c in ans: c+=1
            for k in range(c,c+cspan):
                assert k not in ans,(i,k)
                ans[k]=t
                if rspan>1: carry[k]=(rspan-1,t)
            c+=cspan
        if ans: yield i,[ans.get(k,'') for k in range(max(ans)+1)]
    assert not carry

PROFILES={
 'ak7': {'employer':'单位名称','role':'岗位名称','requirement':'岗位要求','location':'工作地址'},
 'ak2': {'employer':'企业名称','role':'招聘岗位','requirement':'基本要求','location':'工作地点'},
}
def scan(path):
    raw=path.read_bytes()
    p=Tables(); p.feed(raw.decode('utf-8-sig'));p.close()
    assert len(p.tables)==1
    h=PROFILES[path.stem]
    e=None; entries=[]; skipped=Counter()
    for ordinal,row in grid(p.tables[0]):
        if e is None:
            if all(s in row for s in h.values()):
                e={k:row.index(v) for k,v in h.items()}
                number=row.index('序号')
            continue
        if len(row)<=max((*e.values(),number)):
            skipped['other_structure']+=1
            continue
        rawnum=row[number]
        values={k:row[j] for k,j in e.items()}
        if not values['role'] or not values['employer'] or not rawnum.isdecimal():
            skipped['no_number_employer_or_title']+=1
            continue
        entries.append((ordinal,int(rawnum),*values.values()))
    assert e and entries
    return raw,entries,skipped

def run(files,out):
    out.mkdir(exist_ok=True,parents=True)
    totals={}
    cross=defaultdict(set)
    with (out/'posting_locators.tsv').open('w',newline='',encoding='utf-8') as f:
        w=csv.writer(f,delimiter='\t',lineterminator='\n')
        w.writerow(('bulletin','html_row','employer_number','requirement_field_kind','has_location','within_bulletin_exact_duplicate'))
        for path in files:
            raw,entries,skipped=scan(path)
            seen=set(); seen_listing=set(); nums=set(); content=Counter(); with_location=0; gd=0; pref_template=0
            for ordinal,num,employer,role,req,location in entries:
                key=(employer,role,req,location)
                kind=('missing' if not req or req in {'-','—','/','无','暂无'}
                    else 'generic_only' if req in {'有经验者优先','有经验优先','不限','无要求','面议','详谈','男女不限','有相关经验者优先','有相关工作经验者优先','有相关工作经验优先','有相关工作经验，有责任心','无需经验，能吃苦耐劳，积极肯干。','1. 身心健康；2. 反应灵活，做事麻利，责任心强，服从性好。','能吃苦耐劳，身体健康，服从安排','相关工作经验，具体电联或面议','身体健康，吃苦耐劳','能吃苦耐劳，无皮肤过敏者。'}
                    else 'unreviewed_other')
                if key not in seen:
                    content[kind]+=1
                    with_location+=bool(location)
                    gd+=location.startswith('广东省')
                    pref_template+=req=='有相关工作经验优先'
                w.writerow((path.stem,ordinal,num,kind,int(bool(location)),int(key in seen)))
                nums.add(num);seen.add(key);seen_listing.add((employer,role,location));cross[key].add(path.stem)
            totals[path.stem]=dict(sha256=hashlib.sha256(raw).hexdigest(),parsed_rows=len(entries),unique_exact_rows=len(seen),employer_numbers=len(nums),first_employer_number=min(nums),last_employer_number=max(nums),unique_employer_role_location_cells=len(seen_listing),unique_rows_with_location=with_location,unique_rows_with_guangdong_prefix=gd,unique_rows_with_most_common_generic_preference=pref_template,field_kinds=dict(sorted(content.items())),nonposting_rows_after_header=dict(skipped))
    result=dict(sources=totals,exact_cross_bulletin_overlap=sum(len(k)>1 for k in cross.values()),unique_exact_rows_across_bulletins=len(cross))
    (out/'audit.json').write_text(json.dumps(result,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
    print(json.dumps(result,ensure_ascii=False,indent=2))
if __name__=='__main__':
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument('files',type=Path,nargs='+');ap.add_argument('--out',type=Path,required=True)
    args=ap.parse_args();run(args.files,args.out)
