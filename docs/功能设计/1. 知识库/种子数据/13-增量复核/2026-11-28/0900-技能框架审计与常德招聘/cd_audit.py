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

def tidy(v):return ''.join(v.split())
def checksum(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def open_grid(p):
 t=Tables();t.feed(p.read_text());t.close();assert len(t.tables)==1
 a=list(grid(t.tables[0]))
 assert a[0][1]==['序号','招聘单位','单位简介','招聘岗位','人数','年龄','学历','工作要求','工作待遇','公司所在地','联系人及电话']
 for i,r in a[1:]:
  assert len(r)==11 and r[0].isdigit() and r[1] and r[3],i
  yield (str(i),int(r[0]),tidy(r[1]),tidy(r[3]),tidy(r[4]),tidy(r[7]))
def pdf_grid(p):
 with p.open() as f:g=list(csv.DictReader(f,delimiter='\t'))
 emps=[r for r in g if r['kind']=='employer' and r['serial']!='序号']
 assert [int(r['serial']) for r in emps]==list(range(1,48))
 jobs=[r for r in g if r['kind']=='posting' and r['role']!='招聘岗位']
 assert len(jobs)==125
 for j in jobs:
  matches=[x for x in emps if x['page']==j['page'] and int(x['top'])<=int(j['top'])+1 and int(x['bottom'])>=int(j['bottom'])-1]
  assert len(matches)==1,(j['page'],j['top'])
  (x,)=matches
  yield (j['page']+':'+j['top'],int(x['serial']),tidy(x['employer']),tidy(j['role']),tidy(j['qty']),tidy(j['text']))
if __name__=='__main__':
 base=Path(__file__).parent; root=Path(__import__('sys').argv[1]); alls={}; meta={}
 data={'dec':list(open_grid(root/'dec.html')),'jan':list(open_grid(root/'jan.html')),'apr':list(pdf_grid(root/'cells.tsv'))}
 for k,vv in data.items():
  pairs={(e,r) for _,_,e,r,_,_ in vv}; alls[k]=pairs
  meta[k]=dict(sha256=checksum(root/(k+'.'+('pdf' if k=='apr' else 'html'))),post_rows=len(vv),employer_serials=len({i for _,i,*_ in vv}),exact_employer_role_pairs=len(pairs),rows_with_observed_requirement_cell=sum(bool(x[-1]) for x in vv))
 with (base/'cd_facts.tsv').open(encoding='utf-8') as f:
  kinds=Counter(); locators=set()
  for r in csv.DictReader(f,delimiter='\t'):
   source=r['issue'];loc=r['locator']
   matches=[x for x in data[source] if x[0]==loc];(x,)=matches
   assert x[3]==tidy(r['role']) and tidy(r['source_token']) in x[-1],r
   kinds[r['type']]+=1
   locators.add((source,loc))
 periods=defaultdict(set)
 for k,ks in alls.items():
  for pair in ks:periods[pair].add(k)
 exact=defaultdict(set)
 for k in ('dec','jan'):
  for _,_,e,r,q,requirements in data[k]:exact[(e,r,q,requirements)].add(k)
 overlaps={a+'__'+b:len(alls[a]&alls[b]) for a,b in [('dec','jan'),('dec','apr'),('jan','apr')]}
 print(json.dumps(dict(sources=meta,total_exact_employer_role_pairs=len(periods),repeated_employer_role_pairs=sum(len(v)>1 for v in periods.values()),overlaps=overlaps,dec_jan_exact_rows=len(exact),dec_jan_exact_rows_in_both=sum(len(v)==2 for v in exact.values()),apr_pdf_geometry_input_sha256=checksum(root/'cells.tsv'),manually_sampled_job_locators=len(locators),manual_evidence=dict(kinds)),indent=2))
