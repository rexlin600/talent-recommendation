import csv,sys,re
from collections import defaultdict
from pathlib import Path
def source(root,prefix,locfile):
 pages=defaultdict(list)
 for l in (root/(prefix+'.lines')).read_text().splitlines():
  d=l.split('\t',4)
  if len(d)==5:
   p,x,z,y=map(int,d[:4]);pages[p].append((x,z,y,d[4].strip()))
 with (root/locfile).open() as f:return pages,list(csv.DictReader(f,delimiter='\t'))
def located_au(pages,loc):
 z=pages[int(loc['pdf_page'])];y=int(loc['line_y_pt'])
 a,b=loc['criterion'].split('.')
 pat=re.compile(r'(?<!\d)'+a+r'\s*\.\s*'+b+r'(?:\s*\.\s*|\s+)')
 opts=[(x,t[pat.search(t).end():]) for x,z1,yp,t in z if y==yp and 65<=x<=274 and pat.search(t)]
 if len(opts)!=1: return ''
 return opts[0][1].strip()
def located_sc(pages,loc):
 z=pages[int(loc['pdf_page'])];y=int(loc['page_y_pt'])
 col={62:143,64:134,93:147,94:142,98:141}[int(loc['module'])]
 pat=re.compile(r'^'+loc['clause']+r'[.．]\s*')
 rr=[pat.sub('',t) for x,_,yp,t in z if x==col and yp==y and pat.match(t)]
 assert len(rr)==1
 return rr[0]
if __name__=='__main__':
 au=Path(sys.argv[1]); sc=Path(sys.argv[2]);z,r=source(au,'SIR','SIR-locators.tsv')
 z2,r2=source(sc,'sichuan','operation_locators.tsv')
 for l in r2:print('SC',l['module'],l['task_block_ordinal']+'.'+l['clause'],located_sc(z2,l))
 for l in r:
  if l['unit_code'] in sys.argv[3:]:print('AU',l['unit_code'],l['criterion'],located_au(z,l))
