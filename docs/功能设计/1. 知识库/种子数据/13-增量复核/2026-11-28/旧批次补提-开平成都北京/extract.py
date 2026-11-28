import csv,sys,json,hashlib
from pathlib import Path
from collections import Counter,defaultdict
home=Path(__file__).parent
root=Path(sys.argv[1]);out=Path(sys.argv[2]);out.mkdir(exist_ok=True)
sources={'KP':root/'talent-kp','CD':root/'talent-0600','BJ':root/'talent-bj'}
prior=home.parent/'0800-职教全目录与开平招聘'
sys.path.insert(0,str(prior if (prior/'kaiping.py').exists() else sources['KP']))
from kaiping import Tables,grid
def tbody(p):
 t=Tables();t.feed(p.read_text());t.close()
 assert len(t.tables)==1
 d=dict(grid(t.tables[0]))
 off=int(d[1][0]=='序号')
 return d,off
KP={k:tbody(sources['KP']/(k+'.html')) for k in ('kp97','kp99','kp100')}
CD={}
with (sources['CD']/'chengdu-raw-local.tsv').open() as f:
 for r in csv.DictReader(f,delimiter='\t'):
  CD[(r['chain_no'],r['row_no'])]=(r['pdf_page'],r['ability_cell_raw_local'],r['published_chain_label'])
BJ={}
with (sources['BJ']/'facts_raw_local.tsv').open() as f:
 for a,b,p,t in csv.reader(f,delimiter='\t'):
  BJ[a,b]=(p,t)
def squeeze(x):return ''.join(x.split())
counts=defaultdict(Counter);lits=set()
with (home/'selections.tsv').open() as f,(out/'raw_expressions.tsv').open('w',encoding='utf-8',newline='') as dest:
 w=csv.writer(dest,delimiter='\t',lineterminator='\n')
 w.writerow(('source','issue_or_appendix','row','pdf_page','source_scope_if_available','evidence_kind','raw_expression','logic_group','evidence_field'))
 seen=set()
 for r in csv.DictReader(f,delimiter='\t'):
  src,b,k,mode,terms=(r[x] for x in ('id','bucket','row','mode','terms'))
  scope='';p=''
  if src=='KP':
   d,o=KP[b];scope=d[int(k)][o+1];txt=d[int(k)][o+3];field='requirement_mix'
  elif src=='CD': p,txt,scope=CD[b,k];field='ability'
  else:p,txt=BJ[b,k];field='occupation_description' if b=='3' else 'capability'
  g=f'{src}:{b}:{k}' if mode=='required_category_any_of_examples' else ''
  for value in terms.split('||'):
   assert squeeze(value) in squeeze(txt),(r,value)
   assert (src,b,k,mode,value) not in seen
   seen.add((src,b,k,mode,value))
   counts[src][mode]+=1;lits.add(value)
   w.writerow((src,b,k,p,scope,mode,value,g,field))
print(json.dumps(dict(total_rows=len(seen),distinct_literals_all_categories=len(lits),reviewed_rows={k:dict(v) for k,v in counts.items()},input_sha256={j.name:hashlib.sha256(j.read_bytes()).hexdigest() for j in [*(sources['KP']/(x+'.html') for x in KP),*(sources['BJ']/(str(i)+'.pdf') for i in range(1,4)),root/'talent-0500'/'chengdu.pdf']}),indent=2,sort_keys=True))
