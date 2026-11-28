import csv,sys,hashlib,json,re
from pathlib import Path
from collections import Counter,defaultdict
from urllib.parse import parse_qs,urlparse
import xml.etree.ElementTree as ET
def parse(p):
 data=p.read_bytes().decode('utf-8-sig')
 parts=re.split(r'(<!\[CDATA\[[\s\S]*?\]\]>)',data)
 r=re.compile(r'(<\/?[A-Z_0-9]+)（[^＜＞<>（）\n]+）(>)')
 for i in range(0,len(parts),2):parts[i]=r.sub(r'\1\2',parts[i])
 e=ET.fromstring(''.join(parts))
 if len(e)==1 and e[0].tag not in ('Data','item','row') and len(e[0])>0:e=e[0]
 ans={}
 for idx,a in enumerate(e,1):
  d={y.tag.upper():(y.text or '') for y in a}
  if not d:continue
  u=d.get('URL_QUERY','')
  h=parse_qs(urlparse(u).query)
  uid=(h.get('HIRE_ID') or h.get('hire_id') or [d.get('HIRE_ID','')])[0]
  assert uid and uid.isdigit(),(p.name,idx,sorted(d.keys()))
  assert 'JOB_DETAIL' in d,(p.name,idx,sorted(d.keys()))
  assert uid not in ans,(p.name,idx)
  ans[uid]=(idx,d)
 return ans
root=Path(sys.argv[1])
cs={n:parse(root/('city-'+n+'.xml')) for n in ('33','13','15')}
p=root/'baseline.csv'
assert hashlib.sha256(p.read_bytes()).hexdigest()=='c31a4556318e5593fe524d40ad6384998c1efbf8de265b153e0d6e6c25539983'
with p.open(encoding='utf-8-sig',newline='') as f:
 csvr=csv.DictReader(f)
 urlfield=next(k for k in csvr.fieldnames if k.startswith('URL_QUERY'))
 keys=[parse_qs(urlparse(row[urlfield]).query).get('HIRE_ID',[''])[0] for row in csvr]
 assert len(keys)==len(set(keys))==1000 and all(z.isdigit() for z in keys)
 baseline=set(keys)
group={n:len(set(q)-set(baseline)) for n,q in cs.items()}
paths=[root/('city-'+n+'.xml') for n in cs]+([p] if p.exists() else [])
a=dict(rows={k:len(v) for k,v in cs.items()},actual_city_prefix={k:dict(Counter(r.get('CITYNAME','')[:3] for _,r in v.values())) for k,v in cs.items()},
    baseline_records=len(baseline),intersection_with_baseline={k:len(set(v)&set(baseline)) for k,v in cs.items()},exact_distinct_ids_across_three=len(set.union(*(set(x) for x in cs.values()))),
    additional_per_city_vs_baseline=group,additional_combined_vs_baseline=len(set.union(*(set(x) for x in cs.values()))-set(baseline)),
    sha256={p.name:hashlib.sha256(p.read_bytes()).hexdigest() for p in paths})


out=Path(sys.argv[2]);out.mkdir(exist_ok=True)
src=Path(__file__).with_name('reviewed.tsv')
with src.open(encoding='utf-8',newline='') as s,(out/'raw_expressions.tsv').open('w',encoding='utf-8',newline='') as f:
 w=csv.writer(f,delimiter='\t',lineterminator='\n')
 w.writerow(('query_city_code','api_row','hire_id','publisher_update_date','work_city_prefix','job_code','evidence_field','modality','literal_expression','alternative_group'))
 ct=Counter();terms=defaultdict(set);seen=set();sample=set()
 for row in csv.DictReader(s,delimiter='\t'):
  n,i,uid,mod,tokens=(row[k] for k in ('query','record','hire','mode','terms'))
  idx,d=cs[n][uid]
  assert uid not in baseline and idx==int(i),row
  sample.add(uid)
  for x in tokens.split('||'):
   assert x in d['JOB_DETAIL'],(n,i,x)
   assert (uid,mod,x) not in seen
   seen.add((uid,mod,x));ct[mod]+=1;terms[mod].add(x)
   g=n+':'+i if mod.endswith('any_of') else ''
   w.writerow((n,i,uid,d['TRANDATE'],d['CITYNAME'][:3],d['CJOB2_COUNT'],'JOB_DETAIL',mod,x,g))
a['actual_scope_in_sample']={'sampled_distinct_posting_ids':len(sample),'evidence_rows':len(seen),'rows_by_mode':dict(ct)}
strict={'required_skill','required_skill_any_of','preferred_skill','preferred_skill_any_of','required_skill_examples'}
a['actual_skill_expression_evidence_count']=sum(v for k,v in ct.items() if k in strict)
a['actual_raw_literal_count']=len(set.union(*(v for k,v in terms.items() if k in strict)))
print(json.dumps(a,ensure_ascii=False,indent=2,sort_keys=True))
