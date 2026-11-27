#!/usr/bin/env python3
"""Audit numbered records against rendered source grid borders. No source prose export."""
from collections import Counter,defaultdict
from pathlib import Path
from PIL import Image
import csv,json,re,sys
configs={1:(35,45,399,535,371,556,56,14,'core_capability'),
         2:(38,47,399,525,367,543,21,6,'core_capability'),
         3:(38,47,276,400,261,428,86,11,'occupation_description'),
         4:(68,82,702,763,695,772,26,4,'evaluation_route_code')}
out=Path(sys.argv[1]);out.mkdir(exist_ok=True)
counts={}
def lines(q):
 for s in Path(q).read_text().splitlines():
  a=s.split('\t',4)
  if len(a)==5: yield (*map(int,a[:4]),a[4].strip())
with (out/'locators.tsv').open('w',newline='',encoding='utf-8') as f:
 w=csv.writer(f,delimiter='\t',lineterminator='\n')
 w.writerow(['appendix','source_row','pdf_page','row_y_pt','grid_top_px','grid_bottom_px','source_cell_type','visual_text_lines'])
 for a,(nlo,nhi,sl,sr,xlo,xhi,num,np,kind) in configs.items():
  D=defaultdict(list)
  for p,x,z,y,t in lines(f'{a}.lines'): D[p].append((x,z,y,t))
  h={int(p):float(y) for p,_,y in (s.split('\t') for s in Path(f'grid{a}/dim.tsv').read_text().splitlines())}
  assert len(D)==np
  seen=[];tc=0
  for p,A in sorted(D.items()):
   im=Image.open(f'grid{a}/{p}.png').convert('L')
   assert im.size==(842,595)
   pix=im.load()
   yy=lambda v:im.height*(1-(v+4)/h[p])
   segments=[]
   for y in range(42,im.height-37):
    total=sum(pix[x,y]<215 for x in range(sl,sr))
    if total>=.93*(sr-sl):
     if not segments or y>segments[-1][-1][0]+1:segments.append([])
     segments[-1].append((y,total))
   borders=[max(g,key=lambda j:j[1])[0] for g in segments]
   used=set()
   for x,z,y,t in A:
    if not(nlo<=x<=nhi and (m:=re.fullmatch(r'(\d{1,3})(?:\s+.*)?',t))):continue
    n=int(m[1])
    ranges=[(i,j) for i,j in zip(borders,borders[1:]) if i<yy(y)<j]
    assert len(ranges)==1,(a,p,n,y,borders)
    i,j=ranges[0]
    assert (i,j) not in used,(a,p,n,i,j)
    used.add((i,j))
    vals=sorted({y0 for x0,z0,y0,t0 in A if xlo<=x0<xhi and z0<=xhi+1 and i<yy(y0)<j},reverse=True)
    assert vals,(a,p,n,i,j)
    seen.append(n);tc+=len(vals)
    w.writerow((a,n,p,y,i,j,kind,len(vals)))
  assert seen==list(range(1,num+1)),(a,seen)
  counts[a]={'pdf_pages':np,'rows':num,'source_cell_type':kind,'rendered_text_lines':tc}
(out/'audit.json').write_text(json.dumps(counts,indent=2,ensure_ascii=False)+'\n')
