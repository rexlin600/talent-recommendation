# 采集与权利核验：新加坡技能框架、常德招聘

此目录只保存聚合统计、少量事实笔记和复核脚本。没有生产入库、技能语义归一化或覆盖率估算。

## 新加坡 SkillsFuture 技能框架

[发布方下载说明](https://jobsandskills.skillsfuture.gov.sg/frameworks/skills-frameworks#download-the-latest-skills-framework-dataset) · [政府工作簿](https://file.go.gov.sg/jobsandskills-skillsfuture-skills-framework-dataset.xlsx) · [培训合作方关于独立技能映射的官方说明](https://www.tpgateway.gov.sg/resources/announcements-and-circulars/ssg-circular-qmd-2024-3---unique-skills-and-cluster-sector-tagging-for-ssg-funded-supported-courses)

工作簿核验为完整 XLSX，6 张表。文件内部改动时间为 2026-07-06，不把它当发布版本号。按行业、职业线、岗位三级组合核实 2,030 个岗位情景，分布 39 个岗位表行业。40,379 条岗位和任务关系、44,535 条岗位与技能代码及等级关系；12,007 个当前代码，但仅 2,364 个精确技能标题，不把跨行业或跨级重复代码说成独立技能。另有 270 个退役代码。150,264 条知识或能力记录包括 72,687 条 ability 和 77,577 条 knowledge，合并后 90,194 个完全相同字符串去重后的条目；统计仅修剪首尾空白，不做语义归一化。当前代码表 41 个行业值与岗位表 39 个行业值口径不同；29 个岗位关联代码未在当前代码表精确匹配，暂不猜映射。能力/知识表的代码均以完全相同的值匹配当前表。

**仅来源审计。** 发布方下载说明目前返回 403，未核实对这个特定 XLSX 的商用再利用条款，没有把原表或文本放进项目，也不计为已可复用语料。在另一个政府网站发布的课程目录使用不同数据来源及许可，不能套用。尚未从发布方核验独立技能清单和跨表映射两份附件，不能引用其他项目的数量作为本项目结论。

复核：`python3 fw_audit.py fw.xlsx > rerun.json`（openpyxl）。输出不包含原字段内容或用户资料。

## 中国常德经开区真实招聘

[2025 年 12 月原文](https://cdjkq.changde.gov.cn/zhdt/tzgg/content_78185453) · [2026 年 1 月原文](https://cdjkq.changde.gov.cn/zhdt/tzgg/content_78188208) · [2026 年 4 月原文](https://cdjkq.changde.gov.cn/zhdt/tzgg/content_78199008)。4 月 HTML 用 data-powerurl 链出 18 页原始 PDF；HTML SHA-256 `6ce2be64d4148a10251cfed01733f3ddb7e2be0d3fcdbaa592c67698a6bf98ee`。工作簿和招聘原文都没有进 Git。

三期 128、158、125 个原始岗位行，共 411；剔除空白字符差异后 **353 个准确雇主名称 × 岗位名称组合**，50 个组合在多期出现。12 月/1 月两个 HTML 同雇主、岗位、人数和要求四字段完全相同的招聘行有 12 个跨期重复；不把 PDF 文本布局差异误当产品新增，也不把 353 个组合当唯一空缺。4 月 PDF 共 47 个连续企业序号，使用工作岗位列和序号列的表格线逐格划定，剔除逐页标题，逐行按矩形范围关联雇主。有些要求格跨多岗位，106 是对应矩形看到文本的行数，未转填或推断其他岗位的要求；HTML 的共享表格单元格也仅可定位、不可无条件传播。

从 15 个岗位位置核验 27 个事实，分开归档硬性技能/外语、知识、优先技能/经历/证件、职责和必需证件。机械手独立操作、金蝶会计是特定雇主要求；用友实操是另一雇主的优先条件；阿里巴巴或亚马逊不可做并且关系。原文含联系人和一些非技能字段，未作为证据输出。

复核环境：macOS Swift/PDFKit + Python 3/Pillow。原始附件名 `apr.pdf`，HTML 分别为 `dec.html`、`jan.html`。在本地源目录执行 `mkdir -p grid; swift raster.swift apr.pdf grid $(seq 1 18); python3 bounds.py grid > bounds.tsv; swift cells.swift apr.pdf bounds.tsv > cells.tsv; python3 cd_audit.py . > rerun.json`。含原文的临时单元格文件只能就地验证，勿推入仓库。
