"""Audit three official ABS OSCA workbooks without copying ABS branding or raw descriptions."""
import hashlib,json,re,sys
from collections import Counter
from pathlib import Path
from openpyxl import load_workbook
root=Path(sys.argv[1])
sigs={'structure':'ba4343a88fc98d4c8ad7f8eb76965ed20452500a84807ccf3553e690097c474f',
      'descriptions':'4412b0a20a54ab7bab01063b83bec4ee0a29768204f84a36851d82b661238fe8',
      'titles':'8c359ee1ca95cfc913dd788606d8abfc41ea39a7c38fdaead47c8e186559241c'}
books={}
for name,h in sigs.items():
    p=root/(name+'.xlsx')
    assert hashlib.sha256(p.read_bytes()).hexdigest()==h
    books[name]=load_workbook(p,read_only=True,data_only=True)
def rows(name,sheet,cols):
    return books[name][sheet].iter_rows(min_row=6,max_col=cols,values_only=True)
valid=lambda x:bool(re.fullmatch(r'[1-8][0-9]{5}',str(x)))
desc=[r for r in rows('descriptions','Table 1',11) if valid(r[0]) and r[1]]
titles=[[r for r in rows('titles',tab,3) if valid(r[0]) and r[1]] for tab in ['Table 1','Table 2']]
assert len(titles[0])==len(set(titles[0]))==len(titles[1]) and set(titles[0])==set(titles[1])
codes={str(r[0]) for r in desc}
rules={1:0,2:1,3:2,4:3,6:4}
groups={k:set() for k in rules}
for r in rows('structure','Table 5',7):
    for n,i in rules.items():
        if re.fullmatch(r'[1-8][0-9]{'+str(n-1)+r'}',str(r[i])) and r[i+1]:
            groups[n].add(str(r[i]))
assert len(codes)==len(desc)==1156 and groups[6]==codes=={str(r[0]) for r in titles[0]}
assert {str(r[0]) for r in titles[0] if r[2]=='Principal Title'}==codes
for lower,upper in zip((2,3,4,6),(1,2,3,4)):
    assert all(k[:upper] in groups[upper] for k in groups[lower])
main=[r[8] for r in desc if r[8] and r[8].strip()]
chunks=sum(len([s for s in t.split(';') if s.strip()]) for t in main)
audit=dict(market='AU',edition='2024 v1.0',workbook_sha256=sigs,
           hierarchy_counts_by_code_length={n:len(v) for n,v in groups.items()},
           occupations=len(codes),roles_with_main_tasks_field=len(main),
           raw_nonempty_semicolon_separated_segments=chunks,
           roles_with_registration_or_licensing_field=sum(bool(r[4]) for r in desc),
           roles_with_skill_attributes_field=sum(bool(r[6]) for r in desc),
           title_rows_by_source_category=dict(sorted(Counter(r[2] for r in titles[0]).items())),
           unique_title_rows=len(titles[0]))
print(json.dumps(audit,ensure_ascii=False,indent=2))
