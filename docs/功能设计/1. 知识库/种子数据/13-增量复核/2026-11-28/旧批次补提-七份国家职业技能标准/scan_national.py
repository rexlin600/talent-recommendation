import csv,re,sys,json,hashlib
from pathlib import Path
from collections import Counter,defaultdict
root=Path(sys.argv[1]);out=Path(sys.argv[2]);out.mkdir(exist_ok=True)
def table(file):
 with file.open(encoding='utf-8') as f:return list(csv.DictReader(f,delimiter='\t'))
def digest(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def write(path, head, rows):
 with path.open('w',encoding='utf-8',newline='') as f:
  w=csv.writer(f,delimiter='\t',lineterminator='\n');w.writerow(head);w.writerows(rows)
num=re.compile(r'^\s*(\d+)\s*[.．]\s*(\d+)\s*[.．]\s*(\d+)(?![\d.])')
def line_geom(p):
 ans=defaultdict(list)
 for ln in p.read_text(encoding='utf-8').splitlines():
  fields=ln.split('\t',4)
  if len(fields)==5:
   pg,x,z,y=map(int,fields[:4]);ans[pg].append((x,z,y,fields[4].strip()))
 return ans
cfg={
 'domestic':('talent-0400/official','skill_locators.tsv','4-10-01-06','domestic.lines','page_y_pt',150,160,137,265),
 'infant':('talent-0400/official','skill_locators.tsv','4-10-01-02','infant.lines','page_y_pt',156,164,143,283),
 'cnc':('talent-0200','official_locators.tsv','6-18-01-07','cnc.lines','page_y_pt',148,172,136,312),
 'property':('talent-0200','official_locators.tsv','4-06-01-01','property.lines','page_y_pt',151,161,136,275),
 'lodging':('talent-lanes.v9C6FE','lodging_locators.tsv','4-03-01-03','lines.tsv',None,151,162,142,260),
}
def geom_source(name):
 r,lf,code,fn,ykey,xmin,xmax,cmin,cmax=cfg[name]
 locs=[l for l in table(root/r/lf) if l.get('occupation_code',l.get('profile_code'))==code]
 pages=line_geom(root/r/fn)
 marks=defaultdict(list)
 for l in locs:
  p=int(l['pdf_page']);n=l.get('printed_number',l.get('printed_clause',l.get('clause')))
  ys=[(x,y,num.match(t),t) for x,z,y,t in pages[p] if xmin<=x<=xmax and (z<=260 if name=='lodging' else True) and (ykey is None or y==int(l[ykey])) and num.match(t) and '.'.join(num.match(t).groups())==n]
  assert len(ys)==1,(name,p,n)
  x,y,m,t=ys[0]
  marks[p].append((y,l['grade'],n,t[m.end():].strip(),l.get('anomaly',l.get('issue',''))))
 for p, mm in sorted(marks.items()):
  mm.sort(reverse=True)
  for i,(y,grade,n,t,anomaly) in enumerate(mm):
   next_y=mm[i+1][0] if i+1<len(mm) else 40
   choices=sorted([(yy,xx,txt) for xx,zz,yy,txt in pages[p] if cmin<=xx<=xmax and zz<=cmax and next_y<yy<y and not num.match(txt)],reverse=True)
   # Only same-column adjacent baseline wraps; stop at a blank/gap or table footer, no cross-page join.
   end=y;parts=[t]
   for yy,xx,txt in choices:
    if not 3<=end-yy<=20 or re.search(r'职业功能|相关知识|工作内容|技能要求|工作要求|权重表|评定|[.。]$',parts[-1]):break
    if not re.search(r'[\u4e00-\u9fffA-Za-z]',txt):break
    parts.append(txt);end=yy
   yield (name,code,grade,p,str(y),n,anomaly,''.join(parts))
def column_source(name):
 p=root/'talent-role-pilot'
 code={'restaurant':'4-03-02-05','grain':'4-02-06-01'}[name]
 LL=[l for l in table(p/'role_skill_locators.tsv') if l['source_occ_code']==code]
 for group in sorted({(int(l['pdf_page_1_indexed']),l['national_skill_level']) for l in LL}):
  pg,g=group
  raw=(p/f'{name}.column.{g}.{pg}.txt').read_text()
  sections=re.split(r'(?<![\d.])(\d{1,2}\.\d{1,2}\.\d{1,2})(?![\d.])\s*',raw)
  got={k:v for k,v in zip(sections[1::2],sections[2::2])}
  assert len(got)==sum(int(l['pdf_page_1_indexed'])==pg for l in LL),(name,pg)
  for n,t in got.items():yield name,code,g,pg,'',n,'',''.join(t.strip().splitlines())
entries=[v for name in cfg for v in geom_source(name)]+[v for n in ('restaurant','grain') for v in column_source(n)]
assert Counter(x[0] for x in entries)=={'domestic':655,'infant':173,'cnc':244,'property':241,'lodging':172,'restaurant':135,'grain':177}
write(out/'local_clauses.tsv',('doc','code','grade','page','y','clause','locator_note','local_source_text'),entries)
verbs = re.compile(r'(?:问候|接待|清洁|清洗|清扫|消毒|除尘|擦拭|整理|摆放|铺设|准备|补充|收纳|采买|采购|初加工|加工|切配|制作|配制|配置|调配|烹制|核算|计算|记录|登记|填写|填制|打印|使用|操作|装卸|交接|交割|处理|检查|测量|测定|检验|检测|核验|维护|保养|调试|设置|变更|控制|校正|校准|查验|辨别|识别|判别|更换|组织|清理|回访|指导|培训|编制|选择|制定|巡查|巡视|识读|摆设|折叠|开启|斟倒|清点|分类|喂养|照料|照护|喂哺|哄睡|安抚|标识|盘点|排列|布置|介绍|引导|提供|受理|审核|验收|评价|评估|铺摆|预订|分发|实施|执行)')
compile_prefix=re.compile(r'^能(?:够)?(?:正确|熟练|及时|准确|安全|规范|独立|合理|有效){0,3}')
reject=re.compile(r'^(?:有|无|本|的|等|项目|以上|以下|可|相关|有关|相应|适当|常见|一般|日常工作|各类工作)|(?:及|或|并|用|和|的|等|与|中|时|后|每|应|在|将|所|为|对|向|内|地|至|会|法|法及)$')
hazard=re.compile(r'微生物|培养基|病毒|病原|病菌|毒|化学|制备|除虫|杀虫|剂量|药品|药物|空投|射击|弹药|枪支|爆炸|攻击|防火墙|漏洞|注射|复苏|急救|医学|手术|治疗|接种|窒息|实验')
rows=[]
counts=Counter()
short_forms=defaultdict(set)
for doc,code,g,p,y,cl,anomaly,t in entries:
 # Only an exact verb-object span that immediately follows the source's skill modality.
 # Remove PDF layout spaces for validation. ASCII facts are separate in the JD stages.
 clean=''.join(t.split())
 pref=compile_prefix.match(clean)
 if not pref:continue
 whole=clean[pref.end():]
 delim=re.split(r'[；;。！？、，,：:（）()「」“”]',whole,maxsplit=1)
 cand=delim[0]
 v=verbs.match(cand)
 if not v or len(cand)>16:continue
 obj=cand[v.end():]
 if not 2<=len(obj)<=11 or reject.search(obj) or hazard.search(cand):continue
 if re.search(r'[^\u4e00-\u9fffA-Za-z0-9·-]',cand):continue
 if obj.startswith(('使','对','根据','按','完成','进行')):continue
 # Avoid using a last line fragment of an unfinished source clause as if complete when structurally suspect.
 if cand.endswith(('不同','各种','做好','准确','符合','负责','规范','文件和','数据和')):continue
 rows.append((doc,code,g,p,y,cl,anomaly,'national_skill_requirement',cand,pref.end()))
 counts[doc]+=1;short_forms[doc].add(cand)
write(out/'machine_expressions.tsv',('doc','occupation_code','grade','pdf_page','y','published_clause','locator_note','evidence_kind','raw_literal','start_after_layout_spaces'),rows)
print(json.dumps(dict(clause_counts=dict(Counter(v[0] for v in entries)),machine_raw_expressions=dict(counts),machine_exact_distinct_by_source={k:len(v) for k,v in short_forms.items()},machine_exact_distinct_total=len(set.union(*short_forms.values())),machine_rows_total=len(rows)),ensure_ascii=False,indent=2))
manifest = {
 'domestic':'talent-0400/official/domestic.pdf','infant':'talent-0400/official/infant.pdf',
 'cnc':'talent-0200/cnc.pdf','property':'talent-0200/property.pdf',
 'lodging':'talent-lanes.v9C6FE/lodging.pdf','restaurant':'talent-role-pilot/restaurant.pdf','grain':'talent-role-pilot/grain.pdf',
}
header=('doc','occupation_code','grade','pdf_page','y','published_clause','locator_note','evidence_kind','raw_literal','start_after_layout_spaces')
selection=Path(__file__).with_name('review_keys.tsv')
if selection.exists():
 seen=[dict(zip(header,r)) for r in rows]
 lookup={(r['doc'],str(r['pdf_page']),str(r['y']),r['published_clause'],r['raw_literal']):r for r in seen}
 accepted=[]
 for r in table(selection):
  k=tuple(r[x] for x in ('doc','pdf_page','y','published_clause','raw_literal'))
  assert k in lookup,k
  accepted.append(lookup[k])
 assert len({(r['doc'],r['pdf_page'],r['y'],r['published_clause']) for r in accepted})==len(accepted)
 write(out/'verified_raw.tsv',header,[[r[k] for k in header] for r in accepted])
 (out/'verified_summary.json').write_text(json.dumps(dict(reviewed_evidence_rows=len(accepted),
   exact_distinct_literals=len({r['raw_literal'] for r in accepted}),by_source=dict(Counter(r['doc'] for r in accepted)),
   manually_reviewed_source_pages=len({(r['doc'],r['pdf_page']) for r in accepted}),
   input_pdf_sha256={k:digest(root/v) for k,v in manifest.items()}),ensure_ascii=False,indent=2)+'\n')
