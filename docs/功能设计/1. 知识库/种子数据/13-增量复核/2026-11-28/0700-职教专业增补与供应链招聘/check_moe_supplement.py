#!/usr/bin/env python3
"""Usage: textutil -convert txt -stdout supplement.doc > supplement.txt; then pass text and major seed."""
import csv, re, sys
from collections import Counter
from pathlib import Path
source, seed=map(Path,sys.argv[1:])
t=source.read_text(encoding="utf-8")
t=t.replace("交通运输\n大类","交通运输大类")
parts=re.split(r"(?m)^([1-9][0-9]?)\s*\n",t)
assert "2025年职业教育专业目录增补清单" in parts[0]
labels={"中职":"VS","高职专科":"VC","职业本科":"VU"}
sector=group=None
rows=[]
for i,(ordinal,block) in enumerate(zip(parts[1::2],parts[2::2]),1):
    assert int(ordinal)==i
    f=[s.strip() for s in block.splitlines() if s.strip()]
    if f[0].endswith("大类"): sector=f.pop(0)
    if f[0].endswith("类"): group=f.pop(0)
    level,code,name=f
    assert level in labels and re.fullmatch(r'\d{6}[A-Z]?',code),(i,code,f)
    rows.append((i,sector,group,level,code,name))
assert len(rows)==57 and len({r[4] for r in rows})==57
assert sum(r[4].endswith("K") for r in rows)==1
seed_rows={}
for code,name,parent in re.findall(r"(?m)^\(\d+, '(MAJOR-(?:VS|VC|VU)-[^']+)', '([^']*)', (?:NULL|'[^']*'), (NULL|'[^']*'), ",seed.read_text(encoding="utf-8")):
    assert code not in seed_rows,code
    seed_rows[code]=(name,parent.strip("'"))
w=csv.writer(sys.stdout,delimiter="\t",lineterminator="\n")
w.writerow(("source_row","sector","group","level","official_code","official_name","comparison_seed_code","seed_status","parent_code","parent_status","seed_name","seed_parent"))
counts=Counter()
for i,sector,group,level,code,name in rows:
    comparison=f"MAJOR-{labels[level]}-{code}"
    parent=comparison[:-len(code)]+code[:4]
    present=seed_rows.get(comparison)
    parent_present=seed_rows.get(parent)
    parent_status="parent_missing" if not parent_present else ("exact_name" if parent_present[0]==group else "parent_title_difference")
    status="candidate_missing" if not present else ("existing_exact" if present==(name,parent) else "existing_conflict")
    counts[level,status,parent_status]+=1
    w.writerow((i,sector,group,level,code,name,comparison,status,parent,parent_status,*(present or ("",""))))
print(dict(counts),file=sys.stderr)
