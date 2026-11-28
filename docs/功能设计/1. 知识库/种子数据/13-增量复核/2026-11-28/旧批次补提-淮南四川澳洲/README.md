# 旧采集批次补提 | 淮南 JD、四川基础岗位、澳大利亚零售

这是前几个小时已经取得的原件，现在补提技能表达，采集量不重计。按实际原文和已验证的页/行定位切出独立词或技能动作，保留原语种。原始词不做翻译、同义归并或推荐库激活。不要将源文件行数、命中数与本表的提取条数混淆。

- **淮南 Q1–Q3：** 60 条表达证据。岗位要求中的明确技能 35，任选技能表达 8（分属三个任选组），另有 9 条用于说明所需技能类别的例子，不将例示品牌强设必需；优先技能 1。剩下 2 条斜线连接品牌未能可靠判为或/且，2 条职责、3 条跟岗学习，全部单列。比如「挤出／绞线／成缆」同一写法在学徒与技工职位是不同义务。
- **四川专项能力规范：** 42 条技能词或操作短语，包括商超收银、客房、快递、物流客服和超市理货。它们是省级能力据，不是招聘门槛或全国证照要求。并非全部 73 条操作定位均已提取。
- **澳大利亚零售培训 SIR 7.0：** 首批从 6 个单元提取 36 条，含收银终端、退换货、投诉转介；是培训考核能力。未声称 148 个包内单元已经全提，未扩用独立文件或第三方材料。

合计 **131 条技能表达证据**（淮南必备/任选/优先/举例 53 ＋ 四川 42 ＋ 澳洲 36），另有 7 条分开标记的证据；仍然不是去重后的规范技能。脚本逐条验证选词出现在正确来源位置，重复执行结果一致；语境分类根据原文人工核对，未让词面命中自动进入硬条件。

## 原件与来源
[淮南 Q1](https://rsj.huainan.gov.cn/gzqk/tzgg/551858100.html)；[Q2、Q3 来源清单与 HTML 解析](https://github.com/rexlin600/talent-recommendation/commit/4d2206ecfdd32220059301f2b178b757578a9319)；[四川来源及页定位](https://github.com/rexlin600/talent-recommendation/commit/5dc1b3c11c872849d24a1c2e320021949482816d)；[SIR PDF 与许可说明](https://training.gov.au/TrainingComponentFiles/SIR/SIR_R7.0.pdf)。

SIR Retail Services Training Package Release 7.0 © Commonwealth of Australia, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/), excluding logos, trademarks and third-party material. Selected short phrases are presented with their criterion locators, not official endorsement.

复算：本地用上一批已保存的各原件、坐标文本与定位表，运行 `python3 extract_backfill.py <SIR目录> <四川目录> <淮南目录> <输出目录>`。输出不含原完整条款、招聘正文或联系信息。所有原件哈希见 metrics.json。范围与后续处理程度见 backlog.tsv，正式归一化在后续统一进行。
