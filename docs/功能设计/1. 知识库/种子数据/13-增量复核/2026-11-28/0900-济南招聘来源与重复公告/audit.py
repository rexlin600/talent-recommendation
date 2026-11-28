import re,html,sys,pathlib
def get_lines(p):
 s=pathlib.Path(p).read_text()
 m=re.search(r'<div class="bt-content[^"]*"[^>]*>([\s\S]*?)<div class="bt-box-part"',s)
 assert m,p
 v=html.unescape(re.sub(r'<[^>]+>','',re.sub(r'</p>|</tr>|<br\s*/?>','\n',m[1],flags=re.I)))
 return [re.sub(r'\s+',' ',l).strip() for l in v.splitlines() if l.strip()]
import csv,hashlib,collections
here=pathlib.Path(__file__).parent
root=pathlib.Path(sys.argv[1])
cfg=[
 ('JN-S0901','jn.html','2026-09-01','71555','362743ff0660480badcf521e0dbc7bfc',None),
 ('JN-A0415','34f94076516b41e29efdc87ca31fa7a5.html','2026-04-15','122860','34f94076516b41e29efdc87ca31fa7a5',281),
 ('JN-A0420','e8929165ac904ca6b58f54cacbc0c9e9.html','2026-04-20','71555','e8929165ac904ca6b58f54cacbc0c9e9',271),
 ('JN-A0427','f07c8bd3f59940f797b2a617753de064.html','2026-04-27','71555','f07c8bd3f59940f797b2a617753de064',346),
 ('JN-M0511','167febe5a34143c09ae533c6cf1e40d4.html','2026-05-11','71555','167febe5a34143c09ae533c6cf1e40d4',399),
]
def digest(s):return hashlib.sha256(s).hexdigest()
title=re.compile(r'^招聘岗位[一二三四五六七八九十0-9]*\s*[:：]\s*(.+)')
texts={}; markers={}; weld=set()
w=csv.writer(sys.stdout,delimiter='\t',lineterminator='\n')
w.writerow(('source_id','publication_date_display','url','html_sha256','heading_markers','text_segments','repeat_welder_heading_line','repeat_welder_qualification_block_sha256'))
for ident,file,date,col,slug,offset in cfg:
 p=root/file; content=p.read_bytes(); lines=get_lines(p)
 assert re.search(r'bt-date[^>]*>'+date,p.read_text())
 texts[ident]=lines
 markers[ident]=[i for i,txt in enumerate(lines,1) if title.match(txt)]
 sub=''
 if offset:
  assert title.match(lines[offset-1])[1]=='焊工'
  body=lines[offset-1:offset+7]
  assert '焊工上岗证' in body[-2]
  sub=digest('\n'.join(body).encode());weld.add(sub)
 w.writerow((ident,date,f'https://jnxxq.jinan.gov.cn/col/col{col}/art/2026/art_{slug}.html',digest(content),len(markers[ident]),len(lines),offset or '',sub))
assert len(weld)==1
counts=collections.Counter()
with (here/'jd_facts.tsv').open(encoding='utf-8') as f:
 for r in csv.DictReader(f,delimiter='\t'):
  a=int(r['posting_heading_line']); b=int(r['evidence_line']); data=texts[r['source_id']]
  assert title.match(data[a-1])[1]==r['job'],r
  end=next((n for n in markers[r['source_id']] if n>a),len(data)+1)
  assert a<b<end and r['check_token'] in data[b-1],r
  counts[r['evidence_type']]+=1
assert sum(counts.values())==30
print(dict(counts),file=sys.stderr)
