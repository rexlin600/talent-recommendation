#!/usr/bin/env python3
"""Use PDFKit extracted line coordinates to index numbered criteria only."""
from collections import Counter, defaultdict
import argparse, csv, re
from pathlib import Path
ap=argparse.ArgumentParser()
ap.add_argument('input',type=Path)
ap.add_argument('--package',action='store_true')
ap.add_argument('--unit',default='')
args=ap.parse_args()
pages=defaultdict(list)
for row in args.input.read_text().splitlines():
    a=row.split('\t',4)
    if len(a)==5:
        p,x,z,y=map(int,a[:4])
        pages[p].append((x,z,y,a[-1].strip()))
assert max(pages)==1335 if args.package else bool(args.unit)
headers={p:next((m.group(1) for x,z,y,t in lines if x==70 and y>760 and
                 (m:=re.match(r'^(SIR[A-Z]{4,6}\d{3})\b',t))),None)
         for p,lines in pages.items()} if args.package else dict.fromkeys(pages,args.unit)
groups=defaultdict(list)
starts={}
for p,lines in sorted(pages.items()):
    k=headers[p]
    if not k:
        continue
    criteria=next((y for x,z,y,t in lines if t=='Elements and Performance Criteria'),None)
    stop=next((y for x,z,y,t in lines if t in {'Foundation Skills','Unit Mapping Information'} and x<95),None)
    if criteria is not None:
        assert k not in starts,k
        starts[k]=p
    if k not in starts or k in groups and groups[k] and groups[k][-1]['closed']:
        continue
    eligible=sorted([(x,y,t) for x,z,y,t in lines if (180<=x<=274 or (65<=x<180 and z>=210 and re.search(r"(?<!\d)[1-9]\d*\s*\.\s*[1-9]\d*\s*\.",t))) and 44<y<759 and
                     (criteria is None or y<criteria) and (stop is None or y>stop)],key=lambda r:-r[1])
    for x,y,t in eligible:
        if x<180:
            t=t[re.search(r'(?<!\d)[1-9]\d*\s*\.\s*[1-9]\d*\s*\.',t).start():]
        m=re.match(r'^([1-9]\d*)\s*\.\s*([1-9]\d*)(?:\s*\.\s*|\s+)(.*)$',t)
        if m:
            g,n=map(int,m.groups()[:2])
            groups[k].append(dict(g=g,n=n,p=p,y=y,closed=False))
    if stop is not None and groups[k]:
        groups[k][-1]['closed']=True
problems=[]
for k in starts:
    entries=groups[k]
    expected=[(i,j) for i in range(1,max((e['g'] for e in entries),default=0)+1)
             for j in range(1,1+max((e['n'] for e in entries if e['g']==i),default=0))]
    if not entries or not entries[-1]['closed'] or [(e['g'],e['n']) for e in entries]!=expected:
        problems.append((k,len(entries),[(e['g'],e['n']) for e in entries]))
if args.package:
    toc=Counter(m.group(1) for p,lines in pages.items() if p<13
                for x,z,y,t in lines
                if (m:=re.match(r'Assessment Requirements for (SIR[A-Z]{4,6}\d{3})\b',t)))
    assert len(toc)==148 and set(toc)==set(starts) and set(toc.values())=={1}
if problems:
    import sys
    print('Review needed:',problems,file=sys.stderr)
    raise SystemExit(2)
import sys
w=csv.writer(sys.stdout,delimiter='\t',lineterminator='\n')
w.writerow(['unit_code','criterion','pdf_page','line_y_pt'])
for k,entries in groups.items():
    for e in entries:
        w.writerow([k,f"{e['g']}.{e['n']}",e['p'],e['y']])
print(f'{len(starts)} units; {sum(map(len,groups.values()))} numbered criterion locators',file=sys.stderr)
