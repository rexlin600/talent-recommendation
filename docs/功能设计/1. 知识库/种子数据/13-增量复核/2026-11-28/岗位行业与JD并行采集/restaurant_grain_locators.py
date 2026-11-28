import csv, hashlib, re
from pathlib import Path
spec={
'restaurant': ('餐厅服务员','2020','4-03-02-05','cn-occ-4-03-02-05','GB4754-6210','https://rsj.sh.gov.cn/cmsres/b8/b84ff2051e0c4e4f96fe081be8e76d1e/fba306671ab74a4f81eca3d9665c71bf.pdf','181d8e4a6254b656beff42808047e74130695c7182370aa61cb89b6d99ca3dda', {8:(5,30),9:(5,0),10:(4,23),11:(3,29),12:(2,29),13:(2,4),14:(1,20)}),
'grain':('（粮油）仓储管理员','2019','4-02-06-01','cn-occ-4-02-06-01','GB4754-5951','https://hrss.jining.gov.cn/attach/0/cc143a4c8d654f1bba33ba71c4c15a2a.pdf','c48766e4bcb5a2f919714aabfedd0e5013628e008692a3dd65956e92aa162547',{8:(5,22),9:(5,18),10:(4,26),11:(4,13),12:(3,27),13:(3,14),14:(2,24),15:(2,11),16:(1,22)})}
with open('role_skill_locators.tsv','w',encoding='utf8',newline='') as f:
 w=csv.writer(f,delimiter='\t',lineterminator='\n')
 w.writerow(['region','source_role','edition','source_occ_code','repo_position_search_anchor','repo_industry_search_anchor','source_url','pdf_sha256','pdf_page_1_indexed','national_skill_level','chapter_section','clause','record_kind','review_state'])
 for doc,(name,edition,code,role,industry,url,sha,pages) in spec.items():
  assert hashlib.sha256(Path(doc+'.pdf').read_bytes()).hexdigest()==sha
  seen=set()
  for page,(level,expected) in pages.items():
   txt=Path(f'{doc}.column.{level}.{page}.txt').read_text(encoding='utf8')
   found=re.findall(r'(?<![\d.])(\d{1,2}\.\d{1,2}\.\d{1,2})(?![\d.])',txt)
   assert len(found)==expected,(doc,page,found)
   for clause in found:
    assert (level,clause) not in seen; seen.add((level,clause))
    w.writerow(['CN',name,edition,code,role,industry,url,sha,page,level,f'3.{6-level}',clause,'official_skill_requirement_locator','raw_locator_not_normalized'])
  print(doc,len(seen))
