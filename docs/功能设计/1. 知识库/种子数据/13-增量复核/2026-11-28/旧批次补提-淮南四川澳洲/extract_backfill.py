import csv,hashlib,json,sys
from pathlib import Path
from collections import Counter,defaultdict
from inspect_backfill import source,located_au,located_sc
here=Path(__file__).parent
au,sc,hn,out=map(Path,sys.argv[1:])
out.mkdir(exist_ok=True)
repo_hn=here.parent/'0700-淮南招聘与香港零售来源审计'/'hn_table.py'
sys.path.insert(0,str(repo_hn.parent if repo_hn.exists() else hn))
from hn_table import Tables,grid
za,ra=source(au,'SIR','SIR-locators.tsv')
zs,rs=source(sc,'sichuan','operation_locators.tsv')
hs={}
for q in ['q1','q2','q3']:
 p=Tables();p.feed((hn/(q+'.html')).read_text());p.close()
 assert len(p.tables)==1
 cells=list(grid(p.tables[0]))
 assert cells[0][1][3:7]==['岗位名称','招聘人数','岗位要求','学历专业要求']
 hs[q]=dict(cells[1:])
a={(l['unit_code'],l['criterion']):l for l in ra}
s={(l['module'],l['task_block_ordinal']+'.'+l['clause']):l for l in rs}
with (here/'selections.tsv').open() as f:rows=list(csv.DictReader(f,delimiter='\t'))
with (out/'raw_expressions.tsv').open('w',encoding='utf-8',newline='') as f:
 w=csv.writer(f,delimiter='\t',lineterminator='\n')
 w.writerow(('lane','unit_or_issue','criterion_or_row','evidence_field','pdf_page','page_y_pt','modality','literal_raw_expression','logic_group'))
 stats=defaultdict(Counter);distinct=defaultdict(set);keys=set()
 for r in rows:
  lane,u,k,col,mode,exprs=(r[j] for j in ('lane','bucket','locator','column','modality','raw'))
  page=y=''
  if lane=='AU':
   loc=a[u,k]; raw=located_au(za,loc);page=loc['pdf_page'];y=loc['line_y_pt']
  elif lane=='SC':
   loc=s[u,k];raw=located_sc(zs,loc);page=loc['pdf_page'];y=loc['page_y_pt']
  else:raw=hs[u][int(k)][{'requirement':5,'education':6}[col]]
  g=f'{lane}:{u}:{k}:{col}' if mode.endswith('_any_of') else ''
  for token in exprs.split('||'):
   assert token in raw,(r,token)
   kp=(lane,u,k,col,token)
   assert kp not in keys,kp
   keys.add(kp);stats[lane][mode]+=1;distinct[lane].add(token)
   w.writerow((lane,u,k,col,page,y,mode,token,g))
print(json.dumps(dict(counts={k:dict(v) for k,v in stats.items()},exact_literals={k:len(v) for k,v in distinct.items()},unique_all=len(set.union(*distinct.values())),input_sha256={p.name:hashlib.sha256(p.read_bytes()).hexdigest() for p in [au/'SIR_R7.0.pdf',sc/'sichuan.pdf',hn/'q1.html',hn/'q2.html',hn/'q3.html']}),sort_keys=True,indent=2))
