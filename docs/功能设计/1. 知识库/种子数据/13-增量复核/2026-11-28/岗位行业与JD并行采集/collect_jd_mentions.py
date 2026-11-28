#!/usr/bin/env python3
"""Extract raw matching skill expressions (not normalized labels) from a WDA snapshot."""
import argparse
import csv
import hashlib
import json
import re
from collections import Counter
from pathlib import Path
from urllib.parse import parse_qs, urlsplit

SOURCE = "https://data.gov.tw/dataset/44062"
DOWNLOAD = "https://apiservice.mol.gov.tw/OdService/download/A17000000J-030144-MKw"
LICENSE = "https://data.gov.tw/licenses"
# Keep exact matched spelling only; do not collapse variants or count duties as requirements.
CUES = re.compile(r"具(?:備|有|基礎|相關)|擅長|熟(?:悉|練|諳)|精通|會(?:使用|操作|開|計算)|能(?:夠)?(?:使用|操作|獨立|掌握)|掌握|了解|擁有|proficien\w*|(?:preferred|required)\b|必備|技能要求|使用(?:過)?(?:專案管理工具|繪圖工具)", re.I)
SPLIT = re.compile(r"[。；;！!?！？\s\n\r]{2,}|[。；;！!?！？\n\r]|(?<![A-Za-z0-9])(?:[1-9]\d?)[.、]\s*")
TERMS = re.compile(r"(?<![A-Za-z0-9])(?:Microsoft\s+Excel|VLOOKUP|Stored\s+Procedures?|Excel|Power\s*BI|Auto\s*CAD|SolidWorks|Python|JavaScript|SQL|SAP|ERP|MES|WMS|CRM|CNC|PLC|CAD|Git|HTML|CSS|Figma|Tableau|Canva|Outlook|Photoshop|Illustrator|Word|PowerPoint)(?![A-Za-z0-9])|堆高機操作|堆高機|樞紐分析表|樞紐分析|機械識圖|電氣圖紙|機械圖紙|氬弧焊|氬焊|電弧焊|氣體保護焊|數控車床|數控編程|數控加工|銑床操作|千分尺|游標卡尺|游標萬用表|萬用電表|庫存管理|進貨驗收|客訴處理|客戶關係管理|成本估算|月末關帳|成本控制|電氣配線|配電盤裝配|機電保養|設備維護|設備故障排除|無塵室作業|刀具管理|機械加工|立式加工中心|需求訪談|軟體測試|資料分析|英文口說|英文書寫|中式烹調|食品安全衛生|基礎照護|活動設計|照顧服務(?!員|計畫)", re.I)
NONSKILL = re.compile(r"不需(?:要)?|無需|無須|不拘|不必|免費培訓|新手可|新手亦可|職前培訓|提供.{0,6}訓練|受訓|公司.{0,12}(?:使用|提供)|聯絡|應徵方式|洽詢|報名|薪資|待遇|日班|晚班|輪班|相關科系|本科|專科|大專|學歷|畢業|人數|求才|福利|投遞|電話|LINE\s*(?:ID|:|：)|\bE-?mail\b", re.I)
CREDENTIAL = re.compile(r"持有|證照|證書|執照|資格|合格證|上崗證|操作證|檢定合格")

def main():
 p=argparse.ArgumentParser(description=__doc__)
 p.add_argument('csv',type=Path);p.add_argument('out',type=Path);p.add_argument('manifest',type=Path)
 a=p.parse_args()
 raw=a.csv.read_bytes()
 with a.csv.open(encoding="utf-8-sig",newline="") as fp:
  parser=csv.DictReader(fp,strict=True)
  rows=[{k.split("（",1)[0]:v for k,v in row.items()} for row in parser]
 assert rows and all(all(k in row for k in ("OCCU_DESC","URL_QUERY","JOB_DETAIL","CJOB2_COUNT","TRANDATE")) for row in rows)
 ids=set(); hits_by_class=Counter(); hits_by_job=set(); unique=set(); n=0
 with a.out.open("x",encoding="utf-8",newline="\n") as f:
  for index,row in enumerate(rows,1):
   source_url=row["URL_QUERY"]
   u=urlsplit(source_url)
   if u.scheme!="https" or u.hostname!="job.taiwanjobs.gov.tw" or u.path!="/Internet/jobwanted/JobDetail.aspx":continue
   hire=parse_qs(u.query).get("HIRE_ID",[""])[0]
   if not hire.isascii() or not hire.isdecimal() or hire in ids:continue
   ids.add(hire)
   for seg_idx,clause in enumerate(SPLIT.split(row["JOB_DETAIL"]),1):
    if NONSKILL.search(clause) or CREDENTIAL.search(clause):continue
    for m in TERMS.finditer(clause):
     # Avoid crossing punctuation-delimited statements; cue must be close and to the left. Exact substrings only, no long JD quotes.
     left=clause[max(0,m.start()-32):m.start()]
     if not CUES.search(left):continue
     mention=m.group()
     item={"source_dataset":SOURCE,"source_record":index,"source_job_url":source_url,
           "source_updated":row["TRANDATE"],"source_role_code":row["CJOB2_COUNT"],
           "clause_index":seg_idx,"mention_offset_in_clause":m.start(),
           "expression_raw":mention,"evidence_kind":"jd_skill_mention_candidate",
           "market":"TW","source_locale":"zh-TW","review_status":"machine_candidate"}
     f.write(json.dumps(item,ensure_ascii=False,sort_keys=True)+"\n")
     hits_by_class[row["CJOB_NAME1"]]+=1; hits_by_job.add(hire); unique.add(mention);n+=1
 manifest={"source":SOURCE,"download":DOWNLOAD,"license_name":"政府資料開放授權條款第1版","license_url":LICENSE,
           "source_sha256":hashlib.sha256(raw).hexdigest(),"source_rows":len(rows),"distinct_job_ids":len(ids),
           "occupation_subcategories":len({row["CJOB2_COUNT"] for row in rows}),
           "occupational_top_groups":len({row["CJOB_NAME1"] for row in rows}),
           "with_job_detail":sum(bool(row["JOB_DETAIL"].strip()) for row in rows),
           "source_updated_min":min(row["TRANDATE"] for row in rows),"source_updated_max":max(row["TRANDATE"] for row in rows),
           "matched_jobs":len(hits_by_job),"raw_mention_candidates":n,"distinct_surface_spellings":len(unique),"matched_parts_by_group":dict(sorted(hits_by_class.items())),
           "normalized_labels":0,"output_sha256":hashlib.sha256(a.out.read_bytes()).hexdigest(),
           "field_policy":"Export only short expressions with posting and field locator; no JD prose, company, personal or contact fields, salary, protected traits, or applicant records. No implied equivalence or mainland coverage."}
 with a.manifest.open("x",encoding="utf-8") as f:
  f.write(json.dumps(manifest,ensure_ascii=False,indent=2,sort_keys=True)+"\n")
 print(json.dumps(manifest,ensure_ascii=False,sort_keys=True))

if __name__ == "__main__":main()
