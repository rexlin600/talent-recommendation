#!/usr/bin/env python3
import csv,re,sys
from collections import Counter,defaultdict
from pathlib import Path
raw,seed=map(Path,sys.argv[1:])
seed_codes=set(re.findall(r"'cn-occ-([1-9]-[0-9]{2}-[0-9]{2}-[0-9]{2})'",seed.read_text()))
assert len(seed_codes)>100
pat=re.compile(r'[1-9]-\d\d-\d\d-\d\d')
match=Counter()
uni=defaultdict(set)
w=csv.writer(sys.stdout,delimiter='\t',lineterminator='\n')
w.writerow(('appendix','source_row','pdf_page','published_occupation_code','seed_match'))
for t in raw.read_text().splitlines():
 a,n,p,c=t.split('\t')
 if pat.fullmatch(c):
  status='present_exact' if c in seed_codes else 'candidate_code_missing'
  uni[a].add(c)
 else:
  assert c in {'—','─','-'},repr(t)
  status='not_printed_by_publisher'
  c=''
 match[a,status]+=1
 w.writerow((a,n,p,c,status))
assert sum(match.values())==112
print(dict(match), 'unique codes per appendix:',{a:len(x) for a,x in uni.items()},'overlap:',len(uni['3']&uni['4']),file=sys.stderr)
