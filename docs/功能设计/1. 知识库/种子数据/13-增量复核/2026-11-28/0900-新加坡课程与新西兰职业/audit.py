import openpyxl as x, collections as c, csv, re, hashlib, json, sys
from pathlib import Path
sg,nz,out=map(Path,sys.argv[1:])
out.mkdir(exist_ok=True)
def tsv(name,header,rows):
 with (out/name).open('w',encoding='utf-8',newline='') as f:
  w=csv.writer(f,delimiter='\t',lineterminator='\n');w.writerow(header);w.writerows(rows)
def present(s):return s is not None and str(s).strip() not in ('','-','N/A','n/a','NA')
w=x.load_workbook(sg,read_only=True,data_only=True)
s=w['Sheet2']; rows=iter(s.values); h=next(rows)
assert h[0]=='coursereferencenumber' and h[16:19]==('about_this_course','what_you_learn','minimum_entry_requirement')
fields=h[16:19]
metrics=c.Counter(); byid=c.defaultdict(list); blocks=c.defaultdict(c.Counter); provs=set(); mode=c.Counter()
pat=re.compile(r'\b(?:excel|pivot tables?|inventory|forklift|food safety|customer complaints?|welding|CAD|PLC|barista|early childhood|first aid)\b',re.I)
for i,row in enumerate(rows,2):
 if not any(present(v) for v in row):continue
 ident,title,uen=row[:3]
 b=blocks[(i-2)//1000];b['rows']+=1;metrics['nonempty_rows']+=1
 if present(uen):provs.add(uen)
 for j,n in enumerate(fields,16):
  if present(row[j]):b[n]+=1;metrics[n]+=1
 pos=tuple(present(row[j]) for j in range(16,19));mode[pos]+=1
 if not present(ident):metrics['missing_ref']+=1;continue
 byid[ident].append((i,pos))
 b['ref']+=1
 if pos[1] and pat.search(str(row[17])):
  metrics['query_hit_rows']+=1
metrics['unique_ref']=len(byid)
metrics['duplicate_code_keys']=sum(len(a)>1 for a in byid.values())
metrics['distinct_codes_with_what_you_learn']=sum(any(pos[1] for _,pos in a) for a in byid.values())
metrics['issuer_uen_distinct']=len(provs)
metrics['duplicate_code_extra_rows']=sum(len(a)-1 for a in byid.values())
assert metrics['nonempty_rows']==len(byid)+metrics['duplicate_code_extra_rows']+metrics['missing_ref']
tsv('sg_source_blocks.tsv',('sheet','first_sheet_row','last_sheet_row','rows','rows_with_ref',*fields),((s.title,1000*b+2,min(1000*b+1001,s.max_row),k['rows'],k['ref'],*(k[f] for f in fields)) for b,k in sorted(blocks.items())))
w=x.load_workbook(nz,read_only=True,data_only=True);z=w['Table 1']; res=[]; stats=c.Counter()
for i,row in enumerate(z.values,1):
 if not re.fullmatch(r'\d{6}',str(row[0])):continue
 code,title,level,description=row
 typ=next(y for p,y in (('Deleted','deleted'),('New Occupation','added'),('Renamed','renamed'),('Skill level change','classification_skill_level_updated')) if description.startswith(p))
 if typ=='deleted': previous=''; note='831214|831215'
 elif typ=='renamed':
  previous=description.split('Renamed from ',1)[1].split(' due to ')[0].split(' with the addition')[0];note=''
 elif typ=='classification_skill_level_updated':previous='SL 3';note=''
 else:previous='';note=''
 stats[typ]+=1
 res.append((i,code,title,typ,re.sub(r'SL\s*(\d)',r'SL \1',level or ''),previous,note))
assert len({a[1] for a in res})==len(res)==30
assert stats==dict(added=23,deleted=1,renamed=3,classification_skill_level_updated=3)
tsv('nz_nol_v3_delta.tsv',('table_1_excel_row','published_occupation_code','published_title','change_type','published_skill_level','prior_title_or_skill_level','publisher_replacement_code_set'),res)
def hash(p):return hashlib.sha256(p.read_bytes()).hexdigest()
(out/'metrics.json').write_text(json.dumps(dict(sg_sha256=hash(sg),nz_sha256=hash(nz),sg=dict(metrics),nz=dict(stats),sg_field_combinations={''.join('Y' if v else 'N' for v in k):u for k,u in sorted(mode.items())}),indent=2)+'\n')
with Path(__file__).with_name('sg_fact_keys.tsv').open(encoding='utf-8',newline='') as f:
 sample=list(csv.DictReader(f,delimiter='\t'))
wanted={int(g['excel_row']):g for g in sample}
assert len(wanted)==len(sample)
for i,row in enumerate(s.values,1):
 if i in wanted:
  fact=wanted.pop(i)
  assert row[0]==fact['course_ref']
  assert fact['expected_in_what_you_learn'].casefold() in str(row[17]).casefold()
 if not wanted:break
assert not wanted
