#!/usr/bin/env python3
"""Compare two 2026 MOE workbooks and the pinned kb_school seed by official code."""
import argparse
import csv
import hashlib
import json
import re
from collections import Counter
from pathlib import Path

import xlrd

p = argparse.ArgumentParser(description=__doc__)
for arg in ('ordinary','adult','seed','output'):
    p.add_argument(arg,type=Path)
a = p.parse_args()

specs = [(a.ordinary,'普通高校',2952,'29c40f083b639888e429cf40b68f9a75782d1ce81131c99aabca65b65b36eaea'),
         (a.adult,'成人高校',244,'34765edba0ceda935ca7d4455bc2eb105b94eee8d8d4d7c9150fba327cf11bbf')]
official = {}
types = Counter()
for path,category,expected,digest in specs:
    data = path.read_bytes()
    assert hashlib.sha256(data).hexdigest()==digest
    workbook = xlrd.open_workbook(file_contents=data)
    assert workbook.nsheets==1
    s=workbook.sheet_by_index(0)
    assert s.row_values(2)[:4]==['序号','学校名称','学校标识码','主管部门']
    check_ordinal = 0
    for i in range(3,s.nrows):
        idx,name,code,authority,*other=s.row_values(i)
        if code=='':
            assert not name,(category,i)
            continue
        if isinstance(idx,float):
            assert idx.is_integer()
            idx=int(idx)
        assert int(idx)==check_ordinal+1,(category,i,idx)
        check_ordinal+=1
        if isinstance(code,float):
            assert code.is_integer()
            code=str(int(code))
        assert re.fullmatch('[0-9]{10}',code) and code not in official
        level = other[1] if category=='普通高校' else ''
        assert name and authority
        official[code]=(name,category,level,authority,i+1)
        types[category,level]+=1
    assert check_ordinal==expected
assert types=={('普通高校','本科'):1412,('普通高校','专科'):1540,('成人高校',''):244}
seed = {}
seed_rows = 0
unmatched = []
pattern = re.compile(r"^\((\d+), '((?:''|[^'])*)', '(\w+)', (?:NULL|'[^']*'), (?:NULL|'[^']*'), (?:NULL|'([^']*)'), (?:NULL|'([^']*)'), (?:NULL|'([^']*)'), (?:NULL|'([^']*)'),")
for line in a.seed.read_text().splitlines():
    if not line.startswith('('):
        continue
    seed_rows+=1
    m=pattern.match(line)
    assert m, line[:150]
    sid,name,country,code,category,level,authority=m.groups()
    name=name.replace("''","'")
    if country!='CN' or not code or not re.fullmatch('[0-9]{10}',code):
        unmatched.append((name,country,code,category))
        continue
    assert code not in seed
    seed[code]=(name,category,level,authority)
only_moe=sorted(official.keys()-seed.keys())
only_seed=sorted(seed.keys()-official.keys())
both=official.keys()&seed.keys()
def fields(code):
    off,old=official[code],seed[code]
    return [field for i,field in enumerate(('name','category','level','authority'))
            if not (i==2 and off[1]=='成人高校') and off[i]!=old[i]]
changes={code:fields(code) for code in sorted(both) if fields(code)}
counts=Counter(field for fs in changes.values() for field in fs)
a.output.mkdir(parents=True,exist_ok=True)
with (a.output/'school_differences.tsv').open('w',encoding='utf-8',newline='') as f:
    w=csv.writer(f,delimiter='\t',lineterminator='\n')
    w.writerow(('status','official_code','flags','workbook_row','seed_name','moe_name','seed_category','moe_category','seed_level','moe_level','seed_authority','moe_authority'))
    for code in sorted(set(only_moe)|set(only_seed)|changes.keys()):
        new=official.get(code,('','','','',''))
        old=seed.get(code,('','','',''))
        status='moe_only' if code in only_moe else 'seed_only' if code in only_seed else 'field_diff'
        w.writerow((status,code,','.join(changes.get(code,[])),new[4],*(item for pair in zip(old,new[:4]) for item in pair)))
summary=dict(official=len(official),official_ordinary=2952,official_adult=244,seed_rows=seed_rows,seed_cn_code_rows=len(seed),excluded_seed_rows=len(unmatched),excluded_seed_records=sorted(unmatched),shared_codes=len(both),official_only=len(only_moe),seed_only=len(only_seed),shared_with_field_difference=len(changes),field_differences=dict(sorted(counts.items())))
(a.output/'school_compare_summary.json').write_text(json.dumps(summary,ensure_ascii=False,indent=2)+'\n')
print(summary)
