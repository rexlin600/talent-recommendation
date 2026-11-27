#!/usr/bin/env python3
"""Read two PDFKit geometry TSVs; preserve printed IDs, including anomalies."""
import csv
import re
import sys
from collections import Counter
from pathlib import Path

profiles = [
    ("property", "4-06-01-01", 2023, [(14,17),(18,23),(24,30),(31,36)], (151,161), [39,62,76,64]),
    ("cnc", "6-18-01-07", 2021, [(10,14),(15,20),(21,26),(27,32)], (148,172), [60,64,62,58]),
]
pattern = re.compile(r"^\s*(\d+)\s*[.．]\s*(\d+)\s*[.．]\s*(\d+)(?![\d.])")
out = csv.writer(sys.stdout, delimiter="\t", lineterminator="\n")
out.writerow(("occupation_code", "edition_year", "grade", "pdf_page", "page_y_pt", "printed_clause", "issue"))
for name, code, edition, pages, (lo, hi), expected in profiles:
    rows = []
    for line in (Path(sys.argv[1]) / (name+".lines")).read_text().splitlines():
        fields = line.split("\t", 4)
        if len(fields) < 5:
            continue
        page, x, _, y = map(int, fields[:4])
        grade = next((g for g,(start,end) in zip(range(4,0,-1), pages) if start <= page <= end), 0)
        m = pattern.match(fields[-1])
        if grade and lo <= x <= hi and m:
            rows.append((grade, page, y, ".".join(m.groups())))
    counts = Counter(g for g,_,_,_ in rows)
    assert [counts[g] for g in range(4,0,-1)] == expected
    assert len({(p,y) for _,p,y,_ in rows}) == len(rows)
    dup = Counter((g,n) for g,_,_,n in rows)
    assert [k for k,v in dup.items() if v>1] == ([(1,"3.2.2")] if name=="cnc" else [])
    for g,p,y,n in sorted(rows,key=lambda row:(row[1],-row[2])):
        issue = "printed_id_reused" if dup[g,n]>1 else ""
        out.writerow((code,edition,g,p,y,n,issue))
