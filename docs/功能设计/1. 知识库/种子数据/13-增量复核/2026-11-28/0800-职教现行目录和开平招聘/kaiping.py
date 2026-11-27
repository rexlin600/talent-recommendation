#!/usr/bin/env python3
"""Audit Kaiping public bulletin structure without exporting prose or contact data."""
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

mark=re.compile(r"(?i)(?<![a-z0-9])(?:TIG|GMP|ERP|MES|WMS|PLC|CAD|CNC|Excel|Word|SolidWorks|Office|SAP)(?![a-z0-9])|投诉|客诉|六面钻|量具|卡尺|保洁流程|拣货|压铸|丝印|绕线")
def run(files,out):
    out.mkdir(exist_ok=True,parents=True)
    meta={}
    across_role=defaultdict(set)
    across_exact=defaultdict(set)
    across_evidence=defaultdict(set)
    with (out/'kp_locators.tsv').open('w',encoding='utf-8',newline='') as f:
        w=csv.writer(f,delimiter='\t',lineterminator='\n')
        w.writerow(('source','html_row','employer_ordinal','published_headcount_if_numeric','literal_marker','within_issue_exact_duplicate','within_issue_heading_and_evidence_repeat'))
        for path in files:
            raw=path.read_bytes();p=Tables();p.feed(raw.decode('utf-8-sig'));p.close()
            assert len(p.tables)==1
            a=list(grid(p.tables[0]));h=a.pop(0)[1]
            off=int(h[0]=='序号')
            assert [''.join(s.split()) for s in h[off:off+4]]==['企业名称','岗位名称','需求人数','学历、专业、岗位职责、任职条件'],h
            exact=set(); evid=set(); pairs=set(); firms={};c=Counter()
            for i,row in a:
                assert len(row)==7+off
                firm,role,qty,description=row[off:off+4]
                assert firm and role and qty,(path,i,row[:off+4])
                key=(firm,role); ev=(*key,description); exact_key=(*ev,qty)
                if firm not in firms: firms[firm]=len(firms)+1
                eth=int(row[0]) if off else firms[firm]
                marker=int(bool(mark.search(description)))
                c['num_posts_with_literal_marker']+=marker
                c['rows_exact_duplicate']+=exact_key in exact
                c['rows_same_evidence']+=ev in evid
                c['numeric_headcount_sum']+=int(qty) if qty.isdecimal() else 0
                c['non_numeric_headcount_rows']+=not qty.isdecimal()
                w.writerow((path.stem,i,eth,qty if qty.isdecimal() else '',marker,int(exact_key in exact),int(ev in evid)))
                exact.add(exact_key);evid.add(ev);pairs.add(key)
                across_role[key].add(path.stem);across_exact[exact_key].add(path.stem);across_evidence[ev].add(path.stem)
            meta[path.stem]=dict(sha256=hashlib.sha256(raw).hexdigest(),physical_post_rows=len(a),exact_rows=len(exact),exact_employer_role_pairs=len(pairs),unique_companies=len(firms),unique_employer_role_evidence=len(evid),**dict(c))
    ans=dict(issues=meta,exact_rows_across_issues=len(across_exact),exact_employer_role_pairs_across_issues=len(across_role),employer_role_repeat_in_multiple_issues=sum(len(v)>1 for v in across_role.values()),exact_row_repeat_in_multiple_issues=sum(len(v)>1 for v in across_exact.values()),same_role_text_group_count=len(across_evidence))
    (out/'kp_audit.json').write_text(json.dumps(ans,indent=2,ensure_ascii=False)+'\n')
if __name__=='__main__':
    ap=argparse.ArgumentParser()
    ap.add_argument('files',type=Path,nargs='+')
    ap.add_argument('--out',type=Path,required=True)
    args=ap.parse_args();run(args.files,args.out)
