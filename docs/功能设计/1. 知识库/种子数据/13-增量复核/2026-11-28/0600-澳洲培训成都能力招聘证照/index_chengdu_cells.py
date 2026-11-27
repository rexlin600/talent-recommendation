#!/usr/bin/env python3
"""Bind each existing role index to actual rendered row edges and ability-column text."""
import argparse,csv,sys
from collections import Counter,defaultdict
from pathlib import Path
from PIL import Image
p=argparse.ArgumentParser()
p.add_argument("grids",type=Path)
p.add_argument("lines",type=Path)
p.add_argument("roles",type=Path)
p.add_argument("--raw-local",action="store_true")
a=p.parse_args()
dims={}
for s in (a.grids/"dim.tsv").read_text().splitlines():
    n,w,h=s.split("\t")
    dims[int(n)]=(float(w),float(h))
roles=defaultdict(list)
with a.roles.open() as f:
    for d in csv.DictReader(f,delimiter="\t"):
        roles[int(d["pdf_page"])].append(d)
lines=defaultdict(list)
for s in a.lines.read_text().splitlines():
    c=s.split("\t",4)
    if len(c)==5:
        n,x,z,y=map(int,c[:4])
        if n in roles: lines[n].append((x,z,y,c[4].strip()))
errors=[]
out=[]
for n,rr in sorted(roles.items()):
    im=Image.open(a.grids/f"{n}.png").convert("L")
    pix=im.load()
    pw,ph=dims[n]
    candidates=[]
    for y in range(76,im.height-66):
        total=sum(pix[x,y]<214 for x in range(320,507))
        if total>=176:
            candidates.append((y,total))
    groups=[]
    for y,total in candidates:
        if not groups or y>groups[-1][-1][0]+1: groups.append([])
        groups[-1].append((y,total))
    borders=[max(g,key=lambda z:z[1])[0] for g in groups]
    yy=lambda y: im.height*(1-(y+4.0)/ph)
    lookup={}
    for r in rr:
        c=yy(int(r["row_center_y_pt"]))
        near=[(i,j) for i,j in zip(borders,borders[1:]) if i<c<j]
        if not near or near[0] in lookup:
            errors.append((n,r["row_no"],c,"grid",borders))
            continue
        i,j=near[0]
        fragments=defaultdict(list)
        for x,z,y,t in lines[n]:
            if 288<=x<499 and z<=503 and i<yy(y)<j and t!="能力要求":
                fragments[y].append((x,t))
        cell=[(y,' '.join(t for _,t in sorted(fragments[y]))) for y in sorted(fragments,reverse=True)]
        if not cell or j-i<15:
            errors.append((n,r["row_no"],c,"cell",i,j,cell))
            continue
        lookup[i,j]=1
        out.append((r,i,j,cell))
    for x,z,y,t in lines[n]:
        if x!=292 or z>497 or not t or t=="能力要求": continue
        if not any(i<yy(y)<j for i,j in lookup):
            errors.append((n,"orphan",y,len(t)))
if errors:
    for x in errors: print(x,file=sys.stderr)
    raise SystemExit(2)
assert len(out)==507
w=csv.writer(sys.stdout,delimiter='\t',lineterminator='\n')
w.writerow(["chain_no","published_chain_label","row_no","pdf_page","printed_page","grid_top_620px","grid_bottom_620px","first_ability_line_y_pt","last_ability_line_y_pt","ability_line_count"]+
           (["ability_cell_raw_local"] if a.raw_local else []))
for r,i,j,cell in out:
    w.writerow([r[k] for k in ("chain_no","published_chain_label","row_no","pdf_page","printed_page")]+
               [i,j,cell[0][0],cell[-1][0],len(cell)]+
               ([' '.join(t for _,t in cell)] if a.raw_local else []))
print(f"{len(out)} cells, {sum(len(c) for *_,c in out)} nonempty rendered text lines",file=sys.stderr)
