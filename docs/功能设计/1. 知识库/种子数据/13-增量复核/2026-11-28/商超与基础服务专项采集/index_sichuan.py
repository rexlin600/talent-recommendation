"""Index published provincial modules, and number lines in reviewed operation cells."""
import csv, re, sys
from collections import defaultdict
from pathlib import Path
rows = defaultdict(list)
for line in Path(sys.argv[1]).read_text().splitlines():
    fields = line.split("\t",4)
    if len(fields) != 5:
        continue
    p, x, _, y = map(int, fields[:4])
    rows[p].append((x,y,fields[4]))
out = Path(sys.argv[2])
out.mkdir(exist_ok=True, parents=True)
def table(name, head, data):
    with (out/name).open("w", encoding="utf-8",newline="") as f:
        w=csv.writer(f, delimiter="\t",lineterminator="\n")
        w.writerow(head)
        w.writerows(data)
cat = []
for p in range(1,6):
    for x,y,t in rows[p]:
        if x==88 and (m:=re.fullmatch(r"(\d+)、\s*《(.+)》\s*",t)):
            cat.append((int(m[1]),p,m[2]))
assert [r[0] for r in cat]==list(range(1,113))
table("module_catalog.tsv",("module","pdf_toc_page","title_as_printed"),cat)
specs = {
    62:(136,143,[6,6,7]), 64:(139,134,[2,4,4]),
    93:(197,147,[10,6]), 94:(199,142,[4,4,4]),
    98:(207,141,[4,4,5,3]),
}
outrows = []
for module,(p, col, expected) in specs.items():
    group=0
    counters=[]
    for x,y,t in sorted(rows[p],key=lambda r:-r[1]):
        if x!=col or not (m:=re.match(r"^(\d+)[.．]\s*\S",t)):
            continue
        seq=int(m[1]); assert seq>=1
        if seq==1:
            group+=1
            counters.append(0)
        assert group and seq==counters[-1]+1, (module, p, y, seq, counters)
        counters[-1]+=1
        outrows.append((module,p,group,seq,y))
    assert counters==expected, (module,counters,expected)
assert len(outrows)==73 and len(set(outrows))==73
table("operation_locators.tsv",("module","pdf_page","task_block_ordinal","clause","page_y_pt"),outrows)
