# 新加坡培训目录与新西兰职业目录变更：来源初审

采集阶段，未做技能语义归一化或生产入库。此目录只保留来源统计、行定位、少量事实和可复核脚本。

## 新加坡：MySkillsFuture Course Directory (2026)

[官方数据页](https://data.gov.sg/datasets/d_b5802b76f409764c16dde4bf2feb19cd/view)，页面当前标注 2026-09-29 更新。按数据页所示公开 API 获取 XLSX，不提交会过期的签名下载地址。文件 SHA-256 见 metrics.json。原始工作表 Sheet2，字段 Q＝课程介绍、R＝学习内容、S＝最低入学条件。按工作簿行和课程引用编号定位，课程号有重复，不能据此合并课程正文或项目批次。27 个块可分批读；完整性指标分别按非空行及唯一课程号提供。

本次只扫 12 组关键词得到 1,359 个粗筛行，词命中含非技能语境；回看 13 个证据点含 1 个负例，12 个保留。所计学习内容是课程来源，不是 JD、岗位技能数量或覆盖率；三列不得相互代替。公开文件许可不覆盖未经授权的第三方权利、商标或个人数据；不在库里复制课件或课程全文。未保留机构 UEN 明细或课程费用。

Contains information from MySkillsFuture Course Directory (2026) accessed on 2026-11-28 (Asia/Singapore) from Skills and Workforce Development Agency via data.gov.sg, made available under the [Singapore Open Data Licence v1.0](https://data.gov.sg/open-data-licence). No government endorsement is implied.

## 新西兰：Stats NZ NOL V3.0.0 变更

[来源页](https://www.stats.govt.nz/methods/about-the-national-occupation-list/) · [原始变更 XLSX](https://www.stats.govt.nz/assets/Methods/About-the-National-Occupation-List/national-occupation-list-V3.0.0-nol.xlsx) · [完整分类浏览器](https://aria.stats.govt.nz/aria/#ClassificationView:uri=http://stats.govt.nz/cms/ClassificationVersion/kt8nctzMAQrEcd10)。变更表 Contents 抬头标为 January 2026。Table 1 有 23 个新增代码、1 个删除、3 个名称变更、3 个分类技能等级变更。没有用这张差异表代替全量职业或技能表，也没有逐码认定现有库全部缺失。删除代码 831211 的两个替代是目录官方给出的拆分；不是别名。Skill Level 不是候选人技能条目或 JD 硬性条件。

This work is based on/includes Stats NZ’s data which are licensed by Stats NZ for reuse under the [Creative Commons Attribution 4.0 International licence](https://www.stats.govt.nz/about-us/copyright/).

## 验证

使用 Python 3 与 openpyxl，原文件在本地暂存，不提交。运行 `python3 audit.py sg.xlsx nz-delta.xlsx out`；统计、区间、变更表可对照提交版。脚本对照 SG 抽核关键词、编号、行，校验 NZ 变更行数及代码唯一性。
