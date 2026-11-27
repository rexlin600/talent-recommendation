#!/usr/bin/env python3
"""Extract numbered skill-column locators from PDFKit geometry output for lodging 2024."""
import csv
import re
import sys
from collections import Counter

levels = {p: (5 if p < 14 else 4 if p < 17 else 3 if p < 20 else 2 if p < 24 else 1) for p in range(11, 28)}
clauses = []
seen = set()
for ln in open(sys.argv[1],encoding="utf-8"):
    parts = ln.rstrip("\n").split("\t", 4)
    if len(parts) != 5:
        continue
    page, left, right, y = map(int,parts[:4])
    if page not in levels or not 151<=left<=162 or right>260:
        continue
    m=re.match(r"^\s*(\d+)\.\s*(\d+)\.\s*(\d+)\s+能",parts[4])
    if not m:
        continue
    number=".".join(m.groups())
    key=(levels[page],number)
    if key in seen:
        raise ValueError(f"duplicate within grade: {key}")
    seen.add(key)
    clauses.append((page,y,levels[page],number))
assert Counter(x[2] for x in clauses)=={5:26,4:33,3:32,2:43,1:38}
writer=csv.writer(sys.stdout, delimiter="\t",lineterminator="\n")
writer.writerow(("profile_code","published_version","grade","pdf_page","clause","kind"))
for page,y,grade,number in sorted(clauses,key=lambda x:(x[0],-x[1],x[3])):
    writer.writerow(("4-03-01-03",2024,grade,page,number,"skill_column_locator"))
