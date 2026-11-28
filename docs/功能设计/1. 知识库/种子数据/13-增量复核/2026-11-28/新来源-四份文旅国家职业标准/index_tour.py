import csv,sys,re,json,hashlib
from collections import Counter,defaultdict
from pathlib import Path
root,out=map(Path,sys.argv[1:]);out.mkdir(exist_ok=True)
cfg={
 'scenic':('4-07-04-07',2026,36,[(13,18,4),(19,23,3),(24,29,2),(30,34,1)],149,159,141,260,4),
 'study':('4-13-04-04',2026,30,[(13,15,4),(16,19,3),(20,24,2),(25,27,1)],152,163,145,265,4),
 'stay':('4-14-06-02',2024,28,[(12,14,5),(15,17,4),(18,20,3),(21,23,2),(24,26,1)],151,161,144,265,3),
 'advice':('4-07-04-04',2024,25,[(12,14,4),(15,17,3),(18,21,2),(22,23,1)],151,161,144,265,3),
}
num=re.compile(r'^\s*(\d+)\s*[.．]\s*(\d+)\s*[.．]\s*(\d+)(?![\d.])')
def trim(t):return ''.join(t.split())
def roles(doc,g,n):
 if doc!='scenic':return 'unbranched'
 if g==1:return 'shared_grade_1'
 a,b,c=[int(x) for x in n.split('.')]
 assert 1<=a<=7
 if a==7:
  assert g==2
  return 'shared_grade_2'
 return '|'.join(k for k,vals in [('营销推广',(1,5,6)),('安全管理',(2,3,5)),('生态环境保护',(2,4,5)),('智慧景区管理',(3,5,6))] if a in vals)
def read(file):
 with file.open(encoding='utf-8') as f:return list(csv.DictReader(f,delimiter='\t'))
def write(file,head,rows):
 with (out/file).open('w',encoding='utf-8',newline='') as f:
  w=csv.writer(f,delimiter='\t',lineterminator='\n');w.writerow(head);w.writerows(rows)
entries={}
by=defaultdict(Counter);details={}
for d,(code,yr,pc,gs,x1,x2,left,right,offset) in cfg.items():
 p=root/(d+'.pdf'); fs=root/(d+'.lines')
 pages=defaultdict(list)
 for raw in fs.read_text().splitlines():
  r=raw.split('\t',4)
  if len(r)==5:
   pg,x,z,y=map(int,r[:4]);pages[pg].append((x,z,y,r[4].strip()))
 assert max(pages)==pc
 details[d]={'pdf_pages':pc,'sha256':hashlib.sha256(p.read_bytes()).hexdigest(),'edition':yr}
 for a,b,g in gs:
  for page in range(a,b+1):
   geom=pages[page];h=[y for x,z,y,t in geom if t=='技能要求' and 175<=x<=195];assert len(h)==1,(d,g,page)
   marks=[]
   for x,z,y,t in geom:
    m=num.match(t)
    if x1<=x<=x2 and z<=right and y<h[0] and m:
     k='.'.join(m.groups())
     marks.append((y,k,t[m.end():].strip()))
   marks.sort(reverse=True)
   assert marks
   for i,(y,k,t) in enumerate(marks):
    n=marks[i+1][0] if i+1<len(marks) else 32
    # Do not cross the knowledge column or the next skill item.
    lines=sorted([(yy,xx,tx) for xx,zz,yy,tx in geom if left<=xx<=x2 and zz<=right and n<yy<y and not num.match(tx)],reverse=True)
    end=y;vs=[t]
    for yy,xx,tx in lines:
     if not 3<=end-yy<=22 or not re.search(r'[\u4e00-\u9fff]',tx) or vs[-1].endswith('。'):break
     vs.append(tx);end=yy
    loc=(d,page,y)
    assert loc not in entries
    entries[loc]=(d,code,yr,g,page,page-offset,y,k,roles(d,g,k),''.join(vs))
    by[d][g]+=1
h=('source_id','occupation_code','edition','grade','pdf_page','printed_page','y_pdf_pt','published_clause','occupation_subtype_scope')
write('locators.tsv',h,[val[:-1] for val in entries.values()])
write('local_review.tsv',(*h,'private_source_cell'),list(entries.values()))
for d,b in by.items():
 details[d]['locators_by_grade']={str(k):v for k,v in b.items()}
 dup=Counter((v[3],v[7]) for v in entries.values() if v[0]==d)
 details[d]['repeated_printed_numbers']={str(k):v for k,v in dup.items() if v>1}
ch=Path(__file__).with_name('selections.tsv');metrics={'indexed_locs':len(entries),'by_source':details}
if ch.exists():
 records=[];observed=set();tally=Counter()
 for row in read(ch):
  d=row['source_id']; p=int(row['pdf_page']);cl=row['published_clause'];term=row['literal']
  vals=[v for v in entries.values() if v[0]==d and v[4]==p and v[7]==cl and trim(term) in trim(v[-1])]
  assert len(vals)==1,(d,p,cl,term,len(vals))
  v=vals[0];proof=(*v[:-1],term)
  assert proof not in observed
  observed.add(proof);records.append(proof);tally[d]+=1
 write('raw_expressions.tsv',(*h,'raw_skill_expression'),records)
 metrics['actual_extracted']=dict(total=len(records),exact_distinct=len({r[-1] for r in records}),by_source=dict(tally))
(out/'metrics.json').write_text(json.dumps(metrics,ensure_ascii=False,sort_keys=True,indent=2)+'\n')
