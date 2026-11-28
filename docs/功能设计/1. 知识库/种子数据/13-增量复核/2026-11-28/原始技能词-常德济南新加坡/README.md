# 原始技能词提取 | 常德、济南、新加坡课程

现在采集与技能表达提取同步，最后再语义归一化。这里是从已经核实的来源中实际切出的表达，不是文件行、搜索命中或生产标签。常德和济南早先写的是完整事实短笔记；同一依据可切出多个可检索的技能表达，因此不得把旧事实条数与本次表达行数相加。

- **JD：** 44 条明确技能表达记录；2 条是一个同组任选条件的两个不同选项，属于必需组，不可把两项都设硬条件；7 条优先技能表达。记录也保留 15 条职责、3 条知识、3 条优先经验、4 条证件和 1 条外语要求，独立于技能统计。
- **课程：** 17 条学习目标表达、4 条课程主题表达，不当作雇主要求或证明学员掌握。
- **合计：** 100 条证据记录，包含上述非技能类别；仅 JD 的必备、任选、优先技能及课程学习目标/主题合计 74 条技能表达证据。逐条回到不同来源的岗位/课程与字段，校验表达出现在原文。没有把同一表达在不同岗位的记录当成不同技能概念。原文只保留足以核对的离散术语，不含整段正文、联系方式或筛选人口属性，也未从商业许可不明的 SkillsFuture 岗位技能框架提取。

复核：`python3 extract.py <常德原件目录> <济南原件目录> <sg.xlsx> <输出目录>`。常德 PDF 使用上一批 [常德与技能框架审计](https://github.com/rexlin600/talent-recommendation/commit/0ffc1faac1bcddf1b3dee7db066ea58f75f59347) 的本地 cells.tsv；济南正文行编号沿用 [济南公告复核](https://github.com/rexlin600/talent-recommendation/commit/90c25b5bcab50049f0731434d0ff94bfe4f20830)。使用已归档的原件哈希，JavaScript/VBA 不执行；原件无须提交。偏移从 0 开始，常德按去排版空白后的单元格查找，济南按正文清行，新加坡按替换 XLSX 换行标记后的字段。语境类型按原文审核，不是由偏移或关键词自动判定。下批分来源与词表分层抽样后扩大提取。

Contains information from [MySkillsFuture Course Directory (2026)](https://data.gov.sg/datasets/d_b5802b76f409764c16dde4bf2feb19cd/view) accessed on 2026-11-28 (Asia/Singapore) from Skills and Workforce Development Agency via data.gov.sg under the [Singapore Open Data Licence v1.0](https://data.gov.sg/open-data-licence). No agency endorsement is implied.
