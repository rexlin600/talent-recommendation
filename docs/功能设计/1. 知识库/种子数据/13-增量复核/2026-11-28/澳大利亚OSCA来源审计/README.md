# 澳大利亚 OSCA 职位与任务来源实读
来源：Australian Bureau of Statistics (ABS), OSCA 2024, Version 1.0，工作簿从[官方数据下载页](https://www.abs.gov.au/statistics/classifications/osca-occupation-standard-classification-australia/2024-version-1-0/data-downloads)获取；结构与标题索引工作簿为 2024-12-06，描述工作簿标 2025-07-28 更新版。© Commonwealth of Australia，适用 [ABS 版权说明](https://www.abs.gov.au/website-privacy-copyright-and-disclaimer)中的 [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)；不复用 OSCA 品牌、图案或第三方内容。
- 下载三份原始 XLSX 并锁定 SHA-256。版内有 1,156 个职位代码，三个工作簿的职位代码集合一致，8 个大组、53 个次大组、111 个小组、421 个单元组，父子前缀检查通过。这些是分类条目，不代表现有项目尚无同语义职位，也不是新增正式职位。
- 标题工作簿两张表是同一数据的不同排序，比较精确三元组后只计一次：3,338 行 = 1,156 主标题、579 替代标题、1,227 专门方向、376 其他未分类职位示例。专门方向和未分类示例不是别名，未做映射。
- 1,070 个职位带主任务字段，按分号机械分段得到 6,887 个非空片段。任务不是技能、招聘原文、覆盖率或人工验收。383 行职业带注册或许可字段、30 行带技能属性字段，也不是新增证书或技能。澳大利亚单列，不当成中国或新西兰市场证据。
- 输出是结构审计与可复现脚本，不复制原件，不更改 SQL。下载页取结构、描述、标题索引三个 XLSX 分别保存为 structure.xlsx、descriptions.xlsx、titles.xlsx，运行 `python3 audit_osca.py . > summary.json`。两次重跑字节一致。
