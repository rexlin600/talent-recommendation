import sys, hashlib, json, zipfile
import openpyxl as x
from collections import Counter, defaultdict
from pathlib import Path
p=Path(sys.argv[1])
assert zipfile.ZipFile(p).testzip() is None
w=x.load_workbook(p,read_only=True,data_only=True)
assert w.sheetnames==['Job Role_Description','Job Role_CWF_KT','Job Role_TSC_CCS','TSC_CCS_Key','TSC_CCS_Key_Retired','TSC_CCS_K&A']
v=lambda x: str(x).strip() if x is not None else ''
d={}; groups={}
for i,s in enumerate(w):
 it=iter(s.values);h=next(it); content=[tuple(map(v,r)) for r in it]; rows=[r for r in content if any(r)]
 set_t=lambda cols:{tuple(r[j] for j in cols) for r in rows if all(r[j] for j in cols)}
 c={'physical_data_rows':len(content),'nonempty_rows':len(rows),'exact_full_rows_distinct':len(set(rows)),'field_nonempty':{k:sum(bool(r[j]) for r in rows) for j,k in enumerate(h)}}
 if i<3:
  c['distinct_sector_track_role']=len(set_t((0,1,2)))
  c['distinct_sectors']=len(set_t((0,)))
 if i==1:
  c['distinct_sector_track_role_work_function_task']=len(set_t((0,1,2,3,4)))
  c['distinct_exact_task_texts']=len(set_t((4,)))
 if i==2:
  c['distinct_role_code_proficiency_level']=len(set_t((0,1,2,6,5)))
  c['types']=dict(Counter(r[4] for r in rows))
  groups['role_codes']={t[0] for t in set_t((6,))}
 if i in (3,4):
  g='current_codes' if i==3 else 'retired_codes'
  groups[g]={t[0] for t in set_t((0,))}
  c['distinct_code_values']=len(groups[g])
  c['distinct_exact_titles']=len(set_t((3,)))
  c['distinct_sectors']=len(set_t((1,)))
  c['types']=dict(Counter(r[5] for r in rows))
 if i==5:
  c['distinct_exact_item_texts']=len(set_t((8,)))
  c['distinct_exact_code_level_class_item']=len(set_t((1,6,9,8)))
  c['classes']=dict(Counter(r[9] for r in rows))
  c['distinct_exact_items_by_class']={k:len({r[8] for r in rows if r[8] and r[9]==k}) for k in c['classes']}
  groups['knowledge_ability_codes']={t[0] for t in set_t((1,))}
 d[s.title]=c
r=dict(sha256=hashlib.sha256(p.read_bytes()).hexdigest(),internal_created=str(w.properties.created),internal_modified=str(w.properties.modified),publisher_release_not_verified=True,sheets=d,joins={a+'_not_in_'+b:len(groups[a]-groups[b]) for a,b in [('role_codes','current_codes'),('knowledge_ability_codes','current_codes')]},current_and_retired_exact_code_overlap=len(groups['current_codes']&groups['retired_codes']))
print(json.dumps(r,indent=2,sort_keys=True))
