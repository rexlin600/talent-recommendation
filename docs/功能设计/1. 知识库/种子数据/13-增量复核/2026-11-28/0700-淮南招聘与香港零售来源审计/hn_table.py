#!/usr/bin/env python3
"""Audit Huainan public bulletin structure without exporting prose or contact data."""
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

MARKERS=re.compile(r"(?i)(?<![A-Za-z0-9])(?:Excel|Word|WPS|SolidWorks|PowerPoint|PPT|Office|SAP|WMS|ERP|CAD|PLC|CNC|GMP|VLOOKUP)(?![A-Za-z0-9])|金蝶|用友|浪潮|数据透视表|看[得]?懂.{0,6}图纸|刃磨|二氧化碳保护焊|气体保护焊|电弧焊|接线|激光切割|数控系统|调机|检测仪器|计量器具|电子秤|配货单|快递单")
def run(files,out):
    out.mkdir(exist_ok=True,parents=True)
    totals={}
    across_roles=defaultdict(set)
    across_exact=defaultdict(set)
    with (out/'posting_locators.tsv').open('w',newline='',encoding='utf-8') as f:
        w=csv.writer(f,delimiter='\t',lineterminator='\n')
        w.writerow(('bulletin','html_row','employer_number','bulletin_district','requirement_marker_hit','education_field_marker_hit','within_bulletin_exact_duplicate'))
        for path in files:
            raw=path.read_bytes()
            p=Tables();p.feed(raw.decode('utf-8-sig'));p.close()
            assert len(p.tables)==1
            g=list(grid(p.tables[0]))
            header=g.pop(0)[1]
            assert header[2:7]==['用人单位名称','岗位名称','招聘人数','岗位要求','学历专业要求']
            nums=set(); firmset=set(); roles=set(); rows=set()
            flags=Counter(); qty=Counter()
            for i,r in g:
                assert len(r)==10 and r[0].isdecimal() and all(r[j] for j in (1,2,3,4)),(path,i,r[:5])
                num,area,firm,role,head,req,edu=r[:7]
                # Internal exact keys use only source content, never contact info or private data.
                role_key=(firm,role)
                fact_key=(area,*role_key,head,req,edu)
                r_flag=bool(MARKERS.search(req))
                e_flag=bool(MARKERS.search(edu))
                flags['requirement_marker_rows']+=r_flag
                flags['education_field_marker_rows']+=e_flag
                flags['either_marker_rows']+=r_flag or e_flag
                flags['education_only_marker_rows']+=e_flag and not r_flag
                qty[head if not head.isdecimal() else 'numeric_total']+=int(head) if head.isdecimal() else 1
                w.writerow((path.stem,i,num,area,int(r_flag),int(e_flag),int(fact_key in rows)))
                nums.add(int(num));firmset.add(firm);roles.add(role_key);rows.add(fact_key)
                across_roles[role_key].add(path.stem)
                across_exact[fact_key].add(path.stem)
            assert nums==set(range(1,max(nums)+1))
            totals[path.stem]=dict(sha256=hashlib.sha256(raw).hexdigest(),physical_posting_rows=len(g),unique_exact_rows=len(rows),
                       employer_sections=len(nums),employer_names=len(firmset),unique_exact_employer_title_pairs=len(roles),
                       summed_numeric_openings_and_nonnumeric_row_counts=dict(qty),
                       exact_dedup_numeric_sum=sum(int(k[3]) for k in rows if k[3].isdecimal()),literal_markers=dict(flags))
    result=dict(sources=totals,shared_employer_title_keys=sum(len(v)>1 for v in across_roles.values()),
                shared_exact_rows=sum(len(v)>1 for v in across_exact.values()),
                combined_employer_title_keys=len(across_roles),combined_unique_exact_rows=len(across_exact))
    (out/'audit.json').write_text(json.dumps(result,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
if __name__=='__main__':
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument('files',type=Path,nargs='+')
    ap.add_argument('--out',type=Path,required=True)
    args=ap.parse_args();run(args.files,args.out)
