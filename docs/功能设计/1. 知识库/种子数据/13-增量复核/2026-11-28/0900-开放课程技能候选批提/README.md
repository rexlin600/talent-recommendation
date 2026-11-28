# 新加坡开放课程 | 首批可追溯的技能候选

[官方 MySkillsFuture Course Directory](https://data.gov.sg/datasets/d_b5802b76f409764c16dde4bf2feb19cd/view)。本批与另一份许可未确认的岗位技能框架无关，只使用开放目录 Sheet2 的学习内容列，不把报名条件或课程介绍当课程技能。核对文件哈希、课程编号、工作表行和匹配位置，保留检索用语，不做语义去重或别名归并。行内偏移基于仅替换 Excel 换行标记后的字段，索引从 0 开始。没有发布课程内容或个人信息。

按办公分析、制造设计、零售服务、照护物流、会计行政 5 组检索 53 个字面表达，44 个命中，涉及 1,756 个独立课程号、2,074 个「课程号×表达」组合。区分 2,131 个工作表行×表达组合和 3,819 次总出现次数。范围内命中不是正式技能总量，未命中也不代表该地区没有该技能。命中可出现在课程名列表、目标岗位名称或背景介绍。对 25 个有意选取的例子人工看原列：19 个学习目标或主题，6 个相关语境或错误实体。这不是抽样准确率；词面匹配尚未通过稳定的随机质检，也不用于筛选候选人。review.tsv 用简短事实区分这些语境，其他命中为待核验候选。

`python3 scan.py sg.xlsx output` 使用本批匹配的工作簿和 openpyxl；counts.tsv、stats.json 和五组分表可比对。local_review.tsv 中临时上下文仅供工作区复核，禁止随提交发布。

Contains information from MySkillsFuture Course Directory (2026) accessed on 2026-11-28 (Asia/Singapore) from Skills and Workforce Development Agency via data.gov.sg, made available under the [Singapore Open Data Licence v1.0](https://data.gov.sg/open-data-licence). No agency endorsement is implied.
