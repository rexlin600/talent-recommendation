#!/usr/bin/env python3
"""Locate position rows and ability-column headers, not raw text, in the 2026 Chengdu guide."""
import csv,re,sys
from collections import Counter,defaultdict
from pathlib import Path
chains = [
    '人工智能','集成电路','新型显示','低空经济','航空航天','轨道交通','智能网联汽车','生物医药','先进能源',
    '新型材料','绿色食品精深加工','软件和信息服务','银发经济','文化旅游（数字文创领域）','平台经济','现代物流','通信及量子科技',
]
expected=[34,38,32,32,42,29,30,34,27,22,16,37,15,41,21,27,30]
rows=defaultdict(dict)
headers=Counter()
for line in Path(sys.argv[1]).read_text(encoding='utf-8').splitlines():
    a=line.split('\t',4)
    if len(a)!=5: continue
    p,x,_,y=map(int,a[:4]);t=a[4].strip()
    if not 12<=p<=126: continue # Chengdu only; other cities have separate chapters
    if 350<=x<=420 and t=='能力要求': headers[p]+=1
    if 78<=x<=91 and y>65 and (m:=re.fullmatch(r'(\d{1,2})(?:\s+\D.*)?',t)):
        assert y not in rows[p],(p,y)
        rows[p][y]=int(m[1])
assert set(rows)<=headers.keys()
sections=[]
for p,d in sorted(rows.items()):
    for y,n in sorted(d.items(),reverse=True):
        if n==1: sections.append([])
        assert sections and n==len(sections[-1])+1,(p,n)
        sections[-1].append((p,y,n))
assert [len(s) for s in sections]==expected and sum(expected)==507
w=csv.writer(sys.stdout,delimiter='\t',lineterminator='\n')
w.writerow(('chain_no','published_chain_label','row_no','pdf_page','printed_page','row_center_y_pt','ability_header_present_on_page'))
for idx,(label,numbered) in enumerate(zip(chains,sections),1):
    for p,y,n in numbered:
        w.writerow((idx,label,n,p,p-4,y,1))
