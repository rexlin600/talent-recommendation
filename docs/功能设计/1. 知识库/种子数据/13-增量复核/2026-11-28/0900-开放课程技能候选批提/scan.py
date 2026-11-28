import csv,hashlib,json,re,sys
from collections import Counter,defaultdict
from pathlib import Path
import openpyxl
p=Path(sys.argv[1]);out=Path(sys.argv[2]);out.mkdir(exist_ok=True,parents=True)
groups = {
 'office_analytics': ['Microsoft Excel','pivot table','pivot chart','VLOOKUP','XLOOKUP','Power Query','Power BI','Tableau','Python','SQL','SPSS','SAS','Microsoft Word','Microsoft PowerPoint'],
 'manufacturing_and_design': ['AutoCAD','SolidWorks','Revit','BIM','CAD','CAM','CNC','PLC','ladder diagram programming','welding inspection','TIG welding','GTAW'],
 'retail_and_service': ['point of sale','customer complaint','customer service','cash handling','stock replenishment','inventory management','beverage preparation','latte art','food safety','food hygiene','HACCP'],
 'care_and_logistics': ['forklift operation','warehouse management system','order picking','manual handling','first aid','basic life support','infant care','early childhood education'],
 'accounting_and_administration': ['accounts payable','accounts receivable','payroll processing','double-entry bookkeeping','bank reconciliation','Xero','QuickBooks','SAP ERP'],
}
patterns={literal:re.compile(r'(?<![A-Za-z0-9])'+re.escape(literal)+r'(?![A-Za-z0-9])',re.I) for v in groups.values() for literal in v}
control=re.compile(r'_x000D_|_x000A_',re.I)
def text(v):return str(v).strip() if v is not None else ''
def delimited_rows(path,head,rows):
 with path.open('w',encoding='utf-8',newline='') as f:
  w=csv.writer(f,delimiter='\t',lineterminator='\n');w.writerow(head);w.writerows(rows)
srcs=defaultdict(set)
rows_per=Counter(); hits_per=Counter(); total_codes=set();matched_codes=set()
check=defaultdict(list); all_hits=[]
sha=hashlib.sha256(p.read_bytes()).hexdigest()
wb=openpyxl.load_workbook(p,read_only=True,data_only=True)
s=wb['Sheet2']; raw=iter(s.values); h=next(raw)
assert h[0]=='coursereferencenumber' and h[17]=='what_you_learn'
for i,row in enumerate(raw,2):
 ref,snippet=text(row[0]),text(row[17])
 if not ref or not snippet or snippet in ('-','N/A','n/a','NA'):continue
 total_codes.add(ref);ts=control.sub('\n',snippet)
 for g,ls in groups.items():
  for literal in ls:
   matches=list(patterns[literal].finditer(ts))
   if not matches:continue
   srcs[(g,literal)].add(ref);rows_per[(g,literal)]+=1;hits_per[(g,literal)]+=len(matches)
   matched_codes.add(ref)
   m=matches[0]
   digest=hashlib.sha256(ts.encode()).hexdigest()[:16]
   all_hits.append((g,literal,ref,i,m.start(),digest))
   chunk=' '.join(ts[max(0,m.start()-90):m.end()+90].split())
   if len(check[g])<14 and not any(q[1]==literal for q in check[g]):
    check[g].append((g,literal,ref,i,chunk))
assert len(total_codes)==26068
delimited_rows(out/'counts.tsv',('bucket','literal_query','course_refs','evidence_rows','literal_occurrences'),
    ((g,l,len(srcs[g,l]),rows_per[g,l],hits_per[g,l]) for g,ls in groups.items() for l in ls))
delimited_rows(out/'local_candidates.tsv',('bucket','literal_query','course_ref','source_sheet_row','first_match_offset','evidence_field_hash_prefix'),all_hits)
delimited_rows(out/'local_review.tsv',('bucket','literal_query','course_ref','source_sheet_row','minimal_context'),[p for v in check.values() for p in v])
(out/'stats.json').write_text(json.dumps(dict(source_sha256=sha,course_refs_with_learning_content=len(total_codes),
    selected_query_count=len(patterns),matched_literal_query_count=sum(bool(v) for v in srcs.values()),
    course_refs_with_at_least_one_hit=len(matched_codes),exact_course_ref_query_pairs=sum(map(len,srcs.values())),
    field_row_query_pairs=len(all_hits),total_literal_occurrences=sum(hits_per.values()),buckets={k:len(v) for k,v in groups.items()}),indent=2)+'\n')
if (Path(__file__).parent/'review.tsv').exists():
 with (Path(__file__).parent/'review.tsv').open(encoding='utf-8') as f:
  reviews=list(csv.DictReader(f,delimiter='\t'))
 lookup={(str(row),literal) for _,literal,_,row,_,_ in all_hits}
 assert len(reviews)==len({(x['source_sheet_row'],x['literal_query']) for x in reviews})==25
 assert all((x['source_sheet_row'],x['literal_query']) in lookup for x in reviews)
 for k in groups:
  delimited_rows(out/(k+'.tsv'),('literal_query','course_ref','source_sheet_row','first_match_offset','evidence_field_hash_prefix'),
   (r[1:] for r in all_hits if r[0]==k))
