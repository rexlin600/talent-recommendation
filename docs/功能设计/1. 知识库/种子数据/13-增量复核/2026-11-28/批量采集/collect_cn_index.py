#!/usr/bin/env python3
"""Extract official record locators only, never skill labels or text from linked standards."""
import hashlib
import json
import sys
from html.parser import HTMLParser
from pathlib import Path

URL = "https://jshrss.jiangsu.gov.cn/art/2022/5/19/art_85534_10454317.html"

class Tables(HTMLParser):
    def __init__(self):
        super().__init__()
        self.rows, self.row, self.cell = [], None, None

    def handle_starttag(self, tag, attrs):
        if tag == "tr":
            self.row = []
        if tag in ("td", "th") and self.row is not None:
            self.cell = []

    def handle_endtag(self, tag):
        if tag in ("td", "th") and self.cell is not None:
            self.row.append("".join(self.cell).strip())
            self.cell = None
        if tag == "tr" and self.row is not None:
            self.rows.append(self.row)
            self.row = None

    def handle_data(self, data):
        if self.cell is not None:
            self.cell.append(data)

def main(input_file, output_file):
    raw = Path(input_file).read_bytes()
    p = Tables()
    p.feed(raw.decode("utf-8", errors="strict"))
    expected = ["序号", "职业（工种）名称", "职业编码", "评价标准", "颁布时间"]
    start = p.rows.index(expected)
    selected = [row for row in p.rows[start+1:] if len(row)==5 and row[0].isdigit()]
    if [int(row[0]) for row in selected] != list(range(1, 551)):
        raise ValueError("catalog row range changed; review against source before extraction")
    data = [{"kind":"standard_index_locator","source":URL,"row":int(r[0]),
             "occupation":r[1],"published_code":r[2],"document_type":r[3],"published_year_text":r[4]}
            for r in selected]
    with Path(output_file).open("x", encoding="utf-8", newline="\n") as dst:
        for item in data:
            dst.write(json.dumps(item, ensure_ascii=False, sort_keys=True) + "\n")
    print(json.dumps({"url":URL,"rows":len(data),"sha256":hashlib.sha256(raw).hexdigest(),
          "kind":"standard_index_locator","output_sha256":hashlib.sha256(Path(output_file).read_bytes()).hexdigest()},
          ensure_ascii=False,indent=2,sort_keys=True))

if __name__ == "__main__":
    main(*sys.argv[1:])
