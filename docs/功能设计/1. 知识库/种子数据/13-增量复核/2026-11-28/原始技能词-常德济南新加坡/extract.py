import csv,sys,json,re,hashlib,importlib.util
from collections import Counter,defaultdict
from pathlib import Path
import openpyxl
if len(sys.argv)!=5:raise SystemExit('usage: extract.py <Changde-source-dir> <Jinan-source-dir> <Singapore-xlsx> <output-dir>')
cd,j,sg,out=map(Path,sys.argv[1:])
out.mkdir(exist_ok=True)
here=Path(__file__).parent
def module(name,p):
 spec=importlib.util.spec_from_file_location(name,p)
 m=importlib.util.module_from_spec(spec);spec.loader.exec_module(m);return m
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
c=module('cd',here.parent/'0900-技能框架审计与常德招聘'/'cd_audit.py' if (here.parent/'0900-技能框架审计与常德招聘').exists() else cd/'cd_audit.py')
sep=j/'jn.html';may=j/'167febe5a34143c09ae533c6cf1e40d4.html'
def jn_lines(p):
 m=re.search(r'<div class="bt-content[^"]*"[^>]*>([\s\S]*?)<div class="bt-box-part"',p.read_text());assert m
 import html
 v=html.unescape(re.sub(r'<[^>]+>','',re.sub(r'</p>|</tr>|<br\s*/?>','\n',m[1],flags=re.I)))
 return [re.sub(r'\s+',' ',s).strip() for s in v.splitlines() if s.strip()]
paths={'CD-JAN':cd/'jan.html','CD-DEC':cd/'dec.html','CD-APR':cd/'apr.pdf','JN-SEP':sep,'JN-MAY':may,'SG-COURSE':sg}
text_sources={'CD-JAN':{x[0]:x for x in c.open_grid(paths['CD-JAN'])},'CD-DEC':{x[0]:x for x in c.open_grid(paths['CD-DEC'])},'CD-APR':{x[0]:x for x in c.pdf_grid(cd/'cells.tsv')},'JN-SEP':jn_lines(sep),'JN-MAY':jn_lines(may)}
with (here/'selections.tsv').open(encoding='utf-8',newline='') as f: annotations=list(csv.DictReader(f,delimiter='\t'))
wanted={int(a['locator']) for a in annotations if a['source']=='SG-COURSE'}; sgcells={}
s=openpyxl.load_workbook(sg,read_only=True,data_only=True)['Sheet2']; assert next(s.values)[17]=='what_you_learn'
for i,row in enumerate(s.values,1):
 if i in wanted:sgcells[i]=(row[0],row[17])
 if i>=max(wanted):break
def locate(a):
 src=a['source'];l=a['locator'];field=a['field_loc'];ctx=a['context']
 if src.startswith('CD-'):
  x=text_sources[src][l];assert x[3]==c.tidy(ctx),a
  return x[-1],c.tidy
 if src.startswith('JN-'):
  lines=text_sources[src];i=int(l);f=int(field)
  assert lines[i-1].split('：',1)[-1].strip()==ctx and i<f,a
  assert not any(k.startswith('招聘岗位') for k in lines[i:f]),a
  return lines[f-1],lambda t:t
 ident,txt=sgcells[int(l)];assert ident==ctx and field=='R',a
 return re.sub(r'_x000D_|_x000A_','\n',str(txt)),lambda t:t
with (out/'raw_skill_evidence.tsv').open('w',encoding='utf-8',newline='') as f:
 w=csv.writer(f,delimiter='\t',lineterminator='\n')
 w.writerow(('source','role_locator','evidence_locator','role_or_course_scope','modality','raw_expression','alternative_group','offset_in_source_field'))
 by=Counter(); distinct=defaultdict(set); keys=set()
 for a in annotations:
  src=a['source'];txt,tidy=locate(a)
  for word in a['expressions_to_verify'].split('||'):
   term=tidy(word)
   pos=txt.find(term)
   assert pos>=0,(a,word)
   klass=a['modality'];alternative=a['source']+':'+a['locator']+'@'+a['field_loc'] if klass.endswith('_any_of') else ''
   key=(src,a['locator'],a['field_loc'],klass,term)
   assert key not in keys,key
   keys.add(key); by[klass]+=1; distinct[klass].add(term)
   w.writerow((src,a['locator'],a['field_loc'],a['context'],klass,term,alternative,pos))
stats=dict(source_sha256={k:sha(p) for k,p in paths.items()},evidence_rows=len(keys),exact_distinct_expressions=len({k[4] for k in keys}),by_type=dict(by),exact_different_per_type={k:len(v) for k,v in distinct.items()},sources=dict(Counter(k[0] for k in keys)))
(out/'metrics.json').write_text(json.dumps(stats,ensure_ascii=False,indent=2,sort_keys=True)+'\n')
