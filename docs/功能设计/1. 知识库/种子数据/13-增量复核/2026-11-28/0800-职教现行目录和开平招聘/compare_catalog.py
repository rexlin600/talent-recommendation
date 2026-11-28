#!/usr/bin/env python3
import csv,json,re,sys,zipfile
from collections import Counter,defaultdict
from pathlib import Path
from xml.etree import ElementTree as E
doc,dec_doc,seed,baseline,out=map(Path,sys.argv[1:6])
out.mkdir(exist_ok=True)
def catalog(path,date,totals):
    with zipfile.ZipFile(path) as z:
        assert z.testzip() is None
        d=E.fromstring(z.read('word/document.xml'))
    w={'w':d.tag.split('}')[0][1:]}
    def text(x): return ''.join(t.text or '' for t in x.findall('.//w:t',w)).strip()
    body=d.find('w:body',w)
    ps=[text(x).replace(' ','') for x in body.findall('w:p',w) if text(x)]
    assert date in ''.join(ps[:5]),ps[:5]
    assert '职业教育专业目录' in ps[0]
    tables=body.findall('w:tbl',w)
    assert len(tables)==3
    official={}
    counts=Counter()
    for tier,tab,total in zip(('VS','VC','VU'),tables,totals):
        parent=None
        n=0
        for tr in tab.findall('w:tr',w):
            cols=[text(x) for x in tr.findall('w:tc',w)]
            if len(cols)==1:
                if m:=re.fullmatch(r'(\d{4})\s*(.+类)',cols[0]):
                    parent=m.groups()
                continue
            if not cols[0].isdigit():continue
            n+=1
            assert len(cols)>=3 and int(cols[0])==n,(tier,n,cols)
            _,code,name=cols[:3]
            assert re.fullmatch(r'\d{6}[A-Z]?',code) and parent and parent[0]==code[:4],(tier,code,parent)
            key=(tier,code)
            assert key not in official,key
            official[key]=(n,name,parent[1],f'MAJOR-{tier}-{parent[0]}')
        if total is not None: assert n==total,(tier,n,total)
        counts[tier]=n
    return official,counts
official,counts=catalog(doc,'2026年7月',(368,811,339))
dec,dec_counts=catalog(dec_doc,'2025年12月',(None,None,None))
seed_values={(tier,code):(name,par.strip("'")) for tier,code,name,par in re.findall(r"(?m)^\(\d+, 'MAJOR-(VS|VC|VU)-([^']+)', '([^']*)', (?:NULL|'[^']*'), (NULL|'[^']*'), ",seed.read_text())}
seed_leaves={k:v for k,v in seed_values.items() if re.fullmatch(r'\d{6}[A-Z]?',k[1])}
staged={}
with baseline.open() as f:
 for r in csv.DictReader(f,delimiter='\t'):
  tier={'中职':'VS','高职专科':'VC','职业本科':'VU'}[r['level']]
  key=(tier,r['official_code'])
  assert key not in seed_leaves and key not in staged
  staged[key]=r['official_name'],r['parent_code']
combined=seed_leaves|staged
assert len(staged)==57
new=set(official)-set(combined)
missing=set(combined)-set(official)
changes={k for k,v in official.items() if k in combined and (v[1],v[3])!=combined[k]}
all_missing_seed=set(official)-set(seed_leaves)
def count_keys(k):
 return dict(sorted(Counter(t for t,c in k).items()))
july_new=set(official)-set(dec)
dec_dropped=set(dec)-set(official)
july_changed={k for k in set(official)&set(dec) if official[k][1:]!=dec[k][1:]}
audit=dict(official_by_level=dict(counts),december_by_level=dict(dec_counts),july_new_code_keys=count_keys(july_new),december_only_code_keys=count_keys(dec_dropped),edition_change_on_same_code=count_keys(july_changed),seed_by_level=count_keys(seed_leaves),staged_2025_by_level=count_keys(staged),
           staged_2025_exact_matches=sum(k in official and (official[k][1],official[k][3])==v for k,v in staged.items()),
           july_no_existing_or_staged=count_keys(new),all_missing_from_seed=count_keys(all_missing_seed),
           baseline_only=count_keys(missing),matched_code_name_or_parent_change=count_keys(changes))
print(json.dumps(audit,ensure_ascii=False,indent=2))
(out/'catalog_audit.json').write_text(json.dumps(audit,ensure_ascii=False,indent=2)+'\n')
with (out/'catalog_deltas.tsv').open('w',newline='',encoding='utf-8') as f:
 wr=csv.writer(f,delimiter='\t',lineterminator='\n')
 wr.writerow(['level','official_code','source_ordinal','official_name','parent_name','parent_seed_code','parent_check','status','baseline_name'])
 for k in sorted(new|missing|changes):
  o=official.get(k,('', '', '', ''));old=combined.get(k,('',''));parent=seed_values.get((k[0],k[1][:4]))
  wr.writerow([*k,*o,'exact' if parent and parent[0]==o[2] else 'unverified','catalog_code_missing_in_seed_and_2025' if k in new else 'baseline_only' if k in missing else 'name_or_parent_change',old[0]])

with (out/'edition_deltas.tsv').open('w',newline='',encoding='utf-8') as f:
    wr=csv.writer(f,delimiter='\t',lineterminator='\n')
    wr.writerow(['level','official_code','published_status','jul_ordinal','jul_name','jul_parent_category','jul_parent_code','dec_ordinal','dec_name','dec_parent_category','dec_parent_code','exact_name_code_in_project_or_2025'])
    for k in sorted(july_new|dec_dropped|july_changed):
        j=official.get(k,('', '', '', ''));d=dec.get(k,('', '', '', ''))
        wr.writerow([*k,'added_code' if k in july_new else 'missing_code' if k in dec_dropped else 'same_code_changed_field',*j,*d,int(k in combined and (j[1],j[3])==combined[k])])
assert count_keys(july_new)=={'VC':9,'VU':18} and not dec_dropped and not july_changed
assert len(all_missing_seed)==169 and len(new)==112
assert set(changes)=={('VU','300405')}
assert ('VU','260607') in dec and dec[('VU','260607')][1]==staged[('VU','300405')][0]
with (out/'seed_gap_citations.tsv').open('w',newline='',encoding='utf-8') as f:
    wr=csv.writer(f,delimiter='\t',lineterminator='\n')
    wr.writerow(['level','official_code','july_source_row','official_name','official_parent_category','comparison_parent_code','gap_provenance','prior_2025_draft_label'])
    gap_counts=Counter()
    for k in sorted(all_missing_seed):
        j=official[k]
        tag='july_addition_conflicts_with_prior_draft' if k in changes else 'july_addition' if k in july_new else 'exact_2025_draft_already_staged' if k in staged else 'earlier_catalog_gap'
        gap_counts[tag]+=1
        wr.writerow([*k,*j,tag,staged.get(k,('',''))[0]])
assert dict(gap_counts)=={'earlier_catalog_gap':86,'exact_2025_draft_already_staged':56,'july_addition':26,'july_addition_conflicts_with_prior_draft':1}
