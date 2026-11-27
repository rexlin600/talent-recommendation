"""Extract section/page/number locations only from three official PDFKit TSVs."""
import csv, re, sys
from collections import Counter
from pathlib import Path
in_dir, out_dir=map(Path,sys.argv[1:])
out_dir.mkdir(parents=True,exist_ok=True)
skill_number=re.compile(r'^(\d+)\s*[.．]\s*(\d+)\s*[.．]\s*(\d+)(?![\d.])')
domestic_sections=[
    (7,408,5,'家务服务员'),(12,312,5,'母婴护理员'),(18,513,5,'家庭照护员'),
    (23,486,4,'家务服务员'),(28,513,4,'母婴护理员'),(34,513,4,'家庭照护员'),
    (39,486,3,'家务服务员'),(43,205,3,'母婴护理员'),(51,513,3,'家庭照护员'),
    (56,513,2,'不分工种'),
]
def load(name):
    for line in (in_dir/(name+'.lines')).read_text(encoding='utf-8').splitlines():
        fields=line.split('\t',4)
        if len(fields)==5:
            p,x,_,y=map(int,fields[:4])
            yield p,x,y,fields[4]
def output(name,header,data):
    with (out_dir/name).open('w',newline='',encoding='utf-8') as f:
        w=csv.writer(f,delimiter='\t',lineterminator='\n')
        w.writerow(header)
        w.writerows(data)
skills=[]
for name,code in [('domestic','4-10-01-06'),('infant','4-10-01-02')]:
    for p,x,y,t in load(name):
        m=skill_number.match(t)
        if not m:
            continue
        if name=='domestic' and 7<=p<=63 and 150<=x<=160:
            matches=[(g,sub) for page,top,g,sub in domestic_sections if (page,-top)<(p,-y)]
            assert matches
            grade,sub=matches[-1]
        elif name=='infant' and 9<=p<=16 and x==({9:156,10:156,11:156,12:164,13:164,14:160,15:160,16:160}[p]):
            grade=(5 if p<=11 else 4 if p<=13 else 3)
            sub='育婴员'
        else:
            continue
        skills.append((code,2019,grade,sub,p,y,'.'.join(m.groups())))
assert len({(c,p,y) for c,_,g,s,p,y,n in skills})==len(skills)
counts=Counter((c,g,s) for c,_,g,s,p,y,n in skills)
dup=Counter((c,g,s,n) for c,_,g,s,p,y,n in skills)
output('skill_locators.tsv',('occupation_code','edition','grade','published_subtype','pdf_page','page_y_pt','printed_number','anomaly'),[(*r,'printed_id_reused' if dup[r[0],r[2],r[3],r[6]]>1 else '') for r in sorted(skills,key=lambda r:(r[0],r[4],-r[5]))])
output('skill_counts.tsv',('occupation_code','grade','published_subtype','locations'),[(*key,c) for key,c in sorted(counts.items())])
cat=Counter()
creds=[]
for p,x,y,t in load('catalog'):
    m=re.match(r'^(\d+)(?:\s|$)',t)
    if m and 72<=x<=90 and y>35:
        cat[(('professional' if p<13 else 'skilled_worker'),int(m[1]),p)]+=1
assert all(v==1 for v in cat.values())
for section,n,p in sorted(cat):
    creds.append((section,n,p,'continuation' if (section,n,p) in {('professional',15,5),('skilled_worker',9,16)} else 'start'))
assert [n for s,n,p,k in creds if s=='professional' and k=='start']==list(range(1,60))
assert [n for s,n,p,k in creds if s=='skilled_worker' and k=='start']==list(range(1,14))
output('credential_locators.tsv',('catalog_section','number','pdf_page','page_role'),creds)
print(len(skills), counts, 'duplicates', {k:n for k,n in dup.items() if n>1}, 'certificate_locations',len(creds))
