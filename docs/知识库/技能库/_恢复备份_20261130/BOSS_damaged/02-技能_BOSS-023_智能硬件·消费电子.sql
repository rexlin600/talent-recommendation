-- kb_skill 技能词表批量数据，由词表构建 Agent 追加
SET NAMES utf8mb4;
-- 编码口径: 数值段，行前缀按 skill_kind（SKILL=SK TOOL=TOL METHOD=MED EXPERIENCE=EXP）；旧码数值=新码数值
-- =============================================================
-- 行业 BOSS-023 智能硬件·消费电子 技能树 | 2026-11-29 | N5 按职位驱动抽取
-- 结构：行业根(1) × 职位域(2) × 技能(3/4)；概念全局去重，主索引/前行业命中即复用链接
-- job_families_json=04职位码数组 | 号段 SK090001~SK120000 | 来源 991000001+
-- =============================================================
-- BATCH: 行业 BOSS-023 智能硬件·消费电子 × 职位 行业根与职位域初始化（职位码: 全部）| 2026-11-29 | 编码区间 SK091141~SK091145 | 来源清单 | 覆盖: 行业根+4个职位域节点 | 缺口: 无
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK091141', '智能硬件·消费电子行业技能域', '["智能硬件行业","消费电子行业"]', 'SKILL', NULL, '["JC-155K5SF5BP","JC-101RLDIN4J","JC-135Q4ZNHP6"]', 'LLM_GEN', NULL, 1, 2, NULL),
  ('SK091142', '机器人与整机技能域', '[]', 'SKILL', NULL, '["JC-155K5SF5BP","JC-101RLDIN4J","JC-135Q4ZNHP6"]', 'LLM_GEN', 'SK091141', 2, 2, NULL),
  ('SK091143', '模组与感知技能域', '[]', 'SKILL', NULL, '["JC-2RYN3QDYZK","JC-2AMMKKYEO9","JC-QX1CDRWSO"]', 'LLM_GEN', 'SK091141', 2, 2, NULL),
  ('SK091144', '音频与交互技能域', '[]', 'SKILL', NULL, '["JC-5SVZI1UFH","JC-1E1GXD60E7"]', 'LLM_GEN', 'SK091141', 2, 2, NULL),
  ('SK091145', '产品与生态技能域', '[]', 'SKILL', NULL, '["JC-OCQ50ULBP","JC-22YUENK0YB","JC-2D7FZRQUA0"]', 'LLM_GEN', 'SK091141', 2, 2, NULL);
COMMIT;
-- [REVIEW] SK091141 智能硬件·消费电子行业技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091142 机器人与整机技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091143 模组与感知技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091144 音频与交互技能域 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091145 产品与生态技能域 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-023 智能硬件·消费电子 × 职位 机器人机械工程师（职位码: JC-155K5SF5BP）| 2026-11-29 | 编码区间 SK091146~EXP091163 | 来源清单 [991000031] Ansys 仿真文档 | Ansys | https://www.ansys.com/ [991000049] SolidWorks 帮助文档 | Dassault Systèmes | https://help.solidworks.com/ | 覆盖: 20条(新18+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK091146', '机器人机械设计', '["机器人结构设计"]', 'SKILL', NULL, '["JC-155K5SF5BP"]', 'LLM_GEN', 'SK091142', 3, 2, NULL),
  ('MED091147', '机械结构仿真', '[]', 'METHOD', NULL, '["JC-155K5SF5BP"]', 'MINED', 'SK091146', 4, 2, '[991000031]'),
  ('MED091148', '机器人材料选型', '[]', 'METHOD', NULL, '["JC-155K5SF5BP"]', 'LLM_GEN', 'SK091146', 4, 2, NULL),
  ('SK091149', '精密传动设计', '["减速器/丝杠"]', 'SKILL', NULL, '["JC-155K5SF5BP","JC-1Y82SE8683"]', 'LLM_GEN', 'SK091146', 4, 2, NULL),
  ('SK091150', '轴承与轴系设计', '[]', 'SKILL', NULL, '["JC-155K5SF5BP"]', 'LLM_GEN', 'SK091146', 4, 2, NULL),
  ('SK091151', '关节结构设计', '[]', 'SKILL', NULL, '["JC-155K5SF5BP"]', 'LLM_GEN', 'SK091146', 4, 2, NULL),
  ('MED091152', '轻量化设计', '[]', 'METHOD', NULL, '["JC-155K5SF5BP"]', 'LLM_GEN', 'SK091146', 4, 2, NULL),
  ('MED091153', '钣金注塑件设计', '[]', 'METHOD', NULL, '["JC-155K5SF5BP"]', 'LLM_GEN', 'SK091146', 4, 2, NULL),
  ('MED091154', '公差分析', '[]', 'METHOD', NULL, '["JC-155K5SF5BP"]', 'LLM_GEN', 'SK091146', 4, 2, NULL),
  ('TOL091155', 'CAD 三维建模', '["SolidWorks建模"]', 'TOOL', NULL, '["JC-155K5SF5BP"]', 'MINED', 'SK091146', 4, 2, '[991000049]'),
  ('MED091156', '样机装配调试', '[]', 'METHOD', NULL, '["JC-155K5SF5BP"]', 'LLM_GEN', 'SK091146', 4, 2, NULL),
  ('MED091157', '运动学仿真', '[]', 'METHOD', NULL, '["JC-155K5SF5BP"]', 'LLM_GEN', 'SK091146', 4, 2, NULL),
  ('MED091158', '疲劳与寿命分析', '[]', 'METHOD', NULL, '["JC-155K5SF5BP"]', 'LLM_GEN', 'SK091146', 4, 2, NULL),
  ('MED091159', '结构防护设计', '[]', 'METHOD', NULL, '["JC-155K5SF5BP"]', 'LLM_GEN', 'SK091146', 4, 2, NULL),
  ('MED091160', '整机走线规划', '[]', 'METHOD', NULL, '["JC-155K5SF5BP"]', 'LLM_GEN', 'SK091146', 4, 2, NULL),
  ('MED091161', '结构件成本控制', '[]', 'METHOD', NULL, '["JC-155K5SF5BP"]', 'LLM_GEN', 'SK091146', 4, 2, NULL),
  ('MED091162', '逆向工程与扫描', '["三维扫描建模"]', 'METHOD', NULL, '["JC-155K5SF5BP"]', 'LLM_GEN', 'SK091142', 3, 2, NULL),
  ('EXP091163', '机械设计经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 2 款以上整机结构从设计到量产"}', '["JC-155K5SF5BP"]', 'LLM_GEN', 'SK091142', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK091146 机器人机械设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091148 机器人材料选型 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091149 精密传动设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091150 轴承与轴系设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091151 关节结构设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091152 轻量化设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091153 钣金注塑件设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091154 公差分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091156 样机装配调试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091157 运动学仿真 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091158 疲劳与寿命分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091159 结构防护设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091160 整机走线规划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091161 结构件成本控制 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091162 逆向工程与扫描 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP091163 机械设计经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-023 智能硬件·消费电子 × 职位 机器人控制算法工程师（职位码: JC-101RLDIN4J）| 2026-11-29 | 编码区间 SK091164~EXP091179 | 来源清单 [991000050] ROS 2 官方文档 | Open Robotics | https://docs.ros.org/ | 覆盖: 21条(新16+复用5) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK091164', '机器人运动控制开发', '["运动控制开发"]', 'SKILL', NULL, '["JC-101RLDIN4J"]', 'MINED', 'SK091142', 3, 2, '[991000050]'),
  ('SK091165', '机器人控制算法', '[]', 'SKILL', NULL, '["JC-101RLDIN4J"]', 'LLM_GEN', 'SK091142', 3, 2, NULL),
  ('SK091166', '运动学建模', '["正逆运动学"]', 'SKILL', NULL, '["JC-101RLDIN4J"]', 'LLM_GEN', 'SK091164', 4, 2, NULL),
  ('SK091167', '动力学建模', '[]', 'SKILL', NULL, '["JC-101RLDIN4J"]', 'LLM_GEN', 'SK091164', 4, 2, NULL),
  ('MED091168', 'PID 调参与优化', '[]', 'METHOD', NULL, '["JC-101RLDIN4J"]', 'LLM_GEN', 'SK091164', 4, 2, NULL),
  ('SK091169', '轨迹规划算法', '[]', 'SKILL', NULL, '["JC-101RLDIN4J"]', 'LLM_GEN', 'SK091164', 4, 2, NULL),
  ('SK091170', '步态规划', '["足式运动控制"]', 'SKILL', NULL, '["JC-101RLDIN4J"]', 'LLM_GEN', 'SK091164', 4, 2, NULL),
  ('SK091171', 'SLAM 与导航', '[]', 'SKILL', NULL, '["JC-101RLDIN4J"]', 'LLM_GEN', 'SK091164', 4, 2, NULL),
  ('SK091172', '路径规划算法', '[]', 'SKILL', NULL, '["JC-101RLDIN4J"]', 'LLM_GEN', 'SK091164', 4, 2, NULL),
  ('SK091173', '系统辨识基础', '[]', 'SKILL', NULL, '["JC-101RLDIN4J"]', 'LLM_GEN', 'SK091164', 4, 2, NULL),
  ('MED091174', '实时控制实现', '[]', 'METHOD', NULL, '["JC-101RLDIN4J"]', 'LLM_GEN', 'SK091164', 4, 2, NULL),
  ('MED091175', '控制算法仿真', '[]', 'METHOD', NULL, '["JC-101RLDIN4J"]', 'LLM_GEN', 'SK091164', 4, 2, NULL),
  ('MED091176', '嵌入式部署优化', '[]', 'METHOD', NULL, '["JC-101RLDIN4J"]', 'LLM_GEN', 'SK091164', 4, 2, NULL),
  ('TOL091177', '调试上位机开发', '[]', 'TOOL', NULL, '["JC-101RLDIN4J"]', 'LLM_GEN', 'SK091164', 4, 2, NULL),
  ('MED091178', '数据记录与分析', '[]', 'METHOD', NULL, '["JC-101RLDIN4J"]', 'LLM_GEN', 'SK091164', 4, 2, NULL),
  ('EXP091179', '机器人算法经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"交付过 2 套以上上机运行的控制算法"}', '["JC-101RLDIN4J"]', 'LLM_GEN', 'SK091142', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK091165 机器人控制算法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091166 运动学建模 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091167 动力学建模 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091168 PID 调参与优化 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091169 轨迹规划算法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091170 步态规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091171 SLAM 与导航 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091172 路径规划算法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091173 系统辨识基础 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091174 实时控制实现 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091175 控制算法仿真 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091176 嵌入式部署优化 | LLM_GEN 待人工补充来源
-- [REVIEW] TOL091177 调试上位机开发 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091178 数据记录与分析 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP091179 机器人算法经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-023 智能硬件·消费电子 × 职位 机器人调试工程师(售后)（职位码: JC-135Q4ZNHP6）| 2026-11-29 | 编码区间 SK091180~EXP091196 | 来源清单 [991000052] ISO 机器人与人机协作标准 | ISO | https://www.iso.org/ | 覆盖: 20条(新17+复用3) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK091180', '机器人现场调试', '["机器人售后调试"]', 'SKILL', NULL, '["JC-135Q4ZNHP6"]', 'LLM_GEN', 'SK091142', 3, 2, NULL),
  ('MED091181', '现场安装调试', '[]', 'METHOD', NULL, '["JC-135Q4ZNHP6"]', 'LLM_GEN', 'SK091180', 4, 2, NULL),
  ('MED091182', '机器人标定', '[]', 'METHOD', NULL, '["JC-135Q4ZNHP6"]', 'LLM_GEN', 'SK091180', 4, 2, NULL),
  ('MED091183', '轨迹示教', '[]', 'METHOD', NULL, '["JC-135Q4ZNHP6"]', 'LLM_GEN', 'SK091180', 4, 2, NULL),
  ('MED091184', '机器人故障诊断', '[]', 'METHOD', NULL, '["JC-135Q4ZNHP6"]', 'LLM_GEN', 'SK091180', 4, 2, NULL),
  ('MED091185', '备件更换指导', '[]', 'METHOD', NULL, '["JC-135Q4ZNHP6"]', 'LLM_GEN', 'SK091180', 4, 2, NULL),
  ('MED091186', '客户操作培训', '[]', 'METHOD', NULL, '["JC-135Q4ZNHP6"]', 'LLM_GEN', 'SK091180', 4, 2, NULL),
  ('MED091187', '现场验收测试', '[]', 'METHOD', NULL, '["JC-135Q4ZNHP6"]', 'LLM_GEN', 'SK091180', 4, 2, NULL),
  ('MED091188', '远程诊断支持', '[]', 'METHOD', NULL, '["JC-135Q4ZNHP6"]', 'LLM_GEN', 'SK091180', 4, 2, NULL),
  ('MED091189', '定期保养实施', '[]', 'METHOD', NULL, '["JC-135Q4ZNHP6"]', 'LLM_GEN', 'SK091180', 4, 2, NULL),
  ('MED091190', '现场软件升级', '[]', 'METHOD', NULL, '["JC-135Q4ZNHP6"]', 'LLM_GEN', 'SK091180', 4, 2, NULL),
  ('MED091191', '机器人安全规范', '[]', 'METHOD', NULL, '["JC-135Q4ZNHP6"]', 'MINED', 'SK091180', 4, 2, '[991000052]'),
  ('MED091192', '调试记录归档', '[]', 'METHOD', NULL, '["JC-135Q4ZNHP6"]', 'LLM_GEN', 'SK091180', 4, 2, NULL),
  ('MED091193', '多站点支持', '[]', 'METHOD', NULL, '["JC-135Q4ZNHP6"]', 'LLM_GEN', 'SK091180', 4, 2, NULL),
  ('MED091194', '工装夹具使用', '[]', 'METHOD', NULL, '["JC-135Q4ZNHP6"]', 'LLM_GEN', 'SK091142', 3, 2, NULL),
  ('MED091195', '二次开发支持', '[]', 'METHOD', NULL, '["JC-135Q4ZNHP6"]', 'LLM_GEN', 'SK091180', 4, 2, NULL),
  ('EXP091196', '售后调试经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成 20 台以上设备的现场交付调试"}', '["JC-135Q4ZNHP6"]', 'LLM_GEN', 'SK091142', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK091180 机器人现场调试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091181 现场安装调试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091182 机器人标定 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091183 轨迹示教 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091184 机器人故障诊断 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091185 备件更换指导 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091186 客户操作培训 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091187 现场验收测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091188 远程诊断支持 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091189 定期保养实施 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091190 现场软件升级 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091192 调试记录归档 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091193 多站点支持 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091194 工装夹具使用 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091195 二次开发支持 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP091196 售后调试经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-023 智能硬件·消费电子 × 职位 机器人整机测试工程师（职位码: JC-13CVL53ZR1）| 2026-11-29 | 编码区间 SK091197~EXP091211 | 来源清单 [991000052] ISO 机器人与人机协作标准 | ISO | https://www.iso.org/ | 覆盖: 20条(新15+复用5) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK091197', '机器人整机测试', '["整机测试"]', 'SKILL', NULL, '["JC-13CVL53ZR1"]', 'LLM_GEN', 'SK091142', 3, 2, NULL),
  ('MED091198', '整机测试方案', '[]', 'METHOD', NULL, '["JC-13CVL53ZR1"]', 'LLM_GEN', 'SK091197', 4, 2, NULL),
  ('MED091199', '整机功能测试', '[]', 'METHOD', NULL, '["JC-13CVL53ZR1"]', 'LLM_GEN', 'SK091197', 4, 2, NULL),
  ('MED091200', '整机性能测试', '[]', 'METHOD', NULL, '["JC-13CVL53ZR1"]', 'LLM_GEN', 'SK091197', 4, 2, NULL),
  ('MED091201', '精度标定测试', '[]', 'METHOD', NULL, '["JC-13CVL53ZR1"]', 'LLM_GEN', 'SK091197', 4, 2, NULL),
  ('MED091202', '整机耐久测试', '[]', 'METHOD', NULL, '["JC-13CVL53ZR1"]', 'LLM_GEN', 'SK091197', 4, 2, NULL),
  ('MED091203', '整机环境测试', '[]', 'METHOD', NULL, '["JC-13CVL53ZR1"]', 'LLM_GEN', 'SK091197', 4, 2, NULL),
  ('MED091204', '安全功能测试', '[]', 'METHOD', NULL, '["JC-13CVL53ZR1"]', 'MINED', 'SK091197', 4, 2, '[991000052]'),
  ('MED091205', '通信接口测试', '[]', 'METHOD', NULL, '["JC-13CVL53ZR1"]', 'LLM_GEN', 'SK091197', 4, 2, NULL),
  ('MED091206', '传感器标定验证', '[]', 'METHOD', NULL, '["JC-13CVL53ZR1"]', 'LLM_GEN', 'SK091197', 4, 2, NULL),
  ('MED091207', '台架自动化', '[]', 'METHOD', NULL, '["JC-13CVL53ZR1"]', 'LLM_GEN', 'SK091197', 4, 2, NULL),
  ('MED091208', '软硬件版本管理', '[]', 'METHOD', NULL, '["JC-13CVL53ZR1"]', 'LLM_GEN', 'SK091197', 4, 2, NULL),
  ('MED091209', '噪声与振动测试', '[]', 'METHOD', NULL, '["JC-13CVL53ZR1"]', 'LLM_GEN', 'SK091197', 4, 2, NULL),
  ('MED091210', '远程升级测试', '["OTA验证"]', 'METHOD', NULL, '["JC-13CVL53ZR1"]', 'LLM_GEN', 'SK091142', 3, 2, NULL),
  ('EXP091211', '整机测试经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"搭建过整机测试线并主导 2 款以上机型测试"}', '["JC-13CVL53ZR1"]', 'LLM_GEN', 'SK091142', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK091197 机器人整机测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091198 整机测试方案 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091199 整机功能测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091200 整机性能测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091201 精度标定测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091202 整机耐久测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091203 整机环境测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091205 通信接口测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091206 传感器标定验证 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091207 台架自动化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091208 软硬件版本管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091209 噪声与振动测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091210 远程升级测试 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP091211 整机测试经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-023 智能硬件·消费电子 × 职位 机器人电气工程师（职位码: JC-16A597VAQV）| 2026-11-29 | 编码区间 SK091212~EXP091225 | 来源清单 [991000052] ISO 机器人与人机协作标准 | ISO | https://www.iso.org/ | 覆盖: 20条(新14+复用6) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK091212', '机器人电气设计', '["机器人电控"]', 'SKILL', NULL, '["JC-16A597VAQV"]', 'LLM_GEN', 'SK091142', 3, 2, NULL),
  ('SK091213', '电池与电源系统', '[]', 'SKILL', NULL, '["JC-16A597VAQV"]', 'LLM_GEN', 'SK091212', 4, 2, NULL),
  ('SK091214', '高压配电设计', '[]', 'SKILL', NULL, '["JC-16A597VAQV"]', 'LLM_GEN', 'SK091212', 4, 2, NULL),
  ('MED091215', '线束设计', '[]', 'METHOD', NULL, '["JC-16A597VAQV"]', 'LLM_GEN', 'SK091212', 4, 2, NULL),
  ('MED091216', '传感器电路设计', '[]', 'METHOD', NULL, '["JC-16A597VAQV"]', 'LLM_GEN', 'SK091212', 4, 2, NULL),
  ('SK091217', '急停与安全回路', '[]', 'SKILL', NULL, '["JC-16A597VAQV"]', 'MINED', 'SK091212', 4, 2, '[991000052]'),
  ('MED091218', '电气散热设计', '[]', 'METHOD', NULL, '["JC-16A597VAQV"]', 'LLM_GEN', 'SK091212', 4, 2, NULL),
  ('MED091219', '机柜内布线', '[]', 'METHOD', NULL, '["JC-16A597VAQV"]', 'LLM_GEN', 'SK091212', 4, 2, NULL),
  ('SK091220', 'BMS 基础', '["电池管理系统"]', 'SKILL', NULL, '["JC-16A597VAQV"]', 'LLM_GEN', 'SK091212', 4, 2, NULL),
  ('MED091221', '电气安全标准应用', '[]', 'METHOD', NULL, '["JC-16A597VAQV"]', 'LLM_GEN', 'SK091212', 4, 2, NULL),
  ('MED091222', '冗余电源设计', '[]', 'METHOD', NULL, '["JC-16A597VAQV"]', 'LLM_GEN', 'SK091212', 4, 2, NULL),
  ('MED091223', '传感器融合供电', '["传感供电设计"]', 'METHOD', NULL, '["JC-16A597VAQV"]', 'LLM_GEN', 'SK091142', 3, 2, NULL),
  ('MED091224', '接插件选型', '[]', 'METHOD', NULL, '["JC-16A597VAQV"]', 'LLM_GEN', 'SK091142', 3, 2, NULL),
  ('EXP091225', '机器人电气经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成 3 台以上整机电气系统设计与调试"}', '["JC-16A597VAQV"]', 'LLM_GEN', 'SK091142', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK091212 机器人电气设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091213 电池与电源系统 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091214 高压配电设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091215 线束设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091216 传感器电路设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091218 电气散热设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091219 机柜内布线 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091220 BMS 基础 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091221 电气安全标准应用 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091222 冗余电源设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091223 传感器融合供电 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091224 接插件选型 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP091225 机器人电气经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-023 智能硬件·消费电子 × 职位 无人机设计工程师（职位码: JC-15YJUDHVK1）| 2026-11-29 | 编码区间 SK091226~EXP091244 | 来源清单 | 覆盖: 20条(新19+复用1) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK091226', '无人机系统设计', '["无人机开发"]', 'SKILL', NULL, '["JC-15YJUDHVK1"]', 'LLM_GEN', 'SK091142', 3, 2, NULL),
  ('SK091227', '飞控系统设计', '[]', 'SKILL', NULL, '["JC-15YJUDHVK1"]', 'LLM_GEN', 'SK091226', 4, 2, NULL),
  ('SK091228', '多旋翼动力学', '[]', 'SKILL', NULL, '["JC-15YJUDHVK1"]', 'LLM_GEN', 'SK091226', 4, 2, NULL),
  ('SK091229', '航线规划', '[]', 'SKILL', NULL, '["JC-15YJUDHVK1"]', 'LLM_GEN', 'SK091226', 4, 2, NULL),
  ('SK091230', '遥控与数传链路', '[]', 'SKILL', NULL, '["JC-15YJUDHVK1"]', 'LLM_GEN', 'SK091226', 4, 2, NULL),
  ('SK091231', '图传系统', '[]', 'SKILL', NULL, '["JC-15YJUDHVK1"]', 'LLM_GEN', 'SK091226', 4, 2, NULL),
  ('SK091232', '避障与感知', '[]', 'SKILL', NULL, '["JC-15YJUDHVK1"]', 'LLM_GEN', 'SK091226', 4, 2, NULL),
  ('MED091233', '抗风性设计', '[]', 'METHOD', NULL, '["JC-15YJUDHVK1"]', 'LLM_GEN', 'SK091226', 4, 2, NULL),
  ('SK091234', '结构与气动基础', '[]', 'SKILL', NULL, '["JC-15YJUDHVK1"]', 'LLM_GEN', 'SK091226', 4, 2, NULL),
  ('SK091235', '云台与载荷', '[]', 'SKILL', NULL, '["JC-15YJUDHVK1"]', 'LLM_GEN', 'SK091226', 4, 2, NULL),
  ('SK091236', '惯性器件基础', '["IMU器件"]', 'SKILL', NULL, '["JC-15YJUDHVK1"]', 'LLM_GEN', 'SK091226', 4, 2, NULL),
  ('MED091237', '动力选型', '["电机桨叶选型"]', 'METHOD', NULL, '["JC-15YJUDHVK1"]', 'LLM_GEN', 'SK091226', 4, 2, NULL),
  ('MED091238', '续航与能耗优化', '[]', 'METHOD', NULL, '["JC-15YJUDHVK1"]', 'LLM_GEN', 'SK091226', 4, 2, NULL),
  ('MED091239', '无人机 EMC 设计', '[]', 'METHOD', NULL, '["JC-15YJUDHVK1"]', 'LLM_GEN', 'SK091226', 4, 2, NULL),
  ('MED091240', '试飞验证', '[]', 'METHOD', NULL, '["JC-15YJUDHVK1"]', 'LLM_GEN', 'SK091226', 4, 2, NULL),
  ('MED091241', '无人机法规合规', '[]', 'METHOD', NULL, '["JC-15YJUDHVK1"]', 'LLM_GEN', 'SK091226', 4, 2, NULL),
  ('SK091242', 'GNSS 定位融合算法', '[]', 'SKILL', NULL, '["JC-15YJUDHVK1","JC-1E1GXD60E7"]', 'LLM_GEN', 'SK091142', 3, 2, NULL),
  ('MED091243', '链路加密与图传安全', '[]', 'METHOD', NULL, '["JC-15YJUDHVK1"]', 'LLM_GEN', 'SK091142', 3, 2, NULL),
  ('EXP091244', '无人机设计经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 2 款以上无人机整机设计并完成试飞"}', '["JC-15YJUDHVK1"]', 'LLM_GEN', 'SK091142', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK091226 无人机系统设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091227 飞控系统设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091228 多旋翼动力学 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091229 航线规划 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091230 遥控与数传链路 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091231 图传系统 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091232 避障与感知 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091233 抗风性设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091234 结构与气动基础 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091235 云台与载荷 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091236 惯性器件基础 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091237 动力选型 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091238 续航与能耗优化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091239 无人机 EMC 设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091240 试飞验证 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091241 无人机法规合规 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091242 GNSS 定位融合算法 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091243 链路加密与图传安全 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP091244 无人机设计经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-023 智能硬件·消费电子 × 职位 模组光学设计资深工程师（职位码: JC-2RYN3QDYZK）| 2026-11-29 | 编码区间 SK091245~EXP091261 | 来源清单 [991000043] 光学设计软件资料 | Ansys Zemax | https://www.zemax.com/ | 覆盖: 20条(新17+复用3) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK091245', '模组光学设计', '["摄像头光学设计"]', 'SKILL', NULL, '["JC-2RYN3QDYZK"]', 'MINED', 'SK091143', 3, 2, '[991000043]'),
  ('SK091246', '光学镜头设计', '[]', 'SKILL', NULL, '["JC-2RYN3QDYZK"]', 'MINED', 'SK091245', 4, 2, '[991000043]'),
  ('MED091247', '杂散光分析', '[]', 'METHOD', NULL, '["JC-2RYN3QDYZK"]', 'LLM_GEN', 'SK091245', 4, 2, NULL),
  ('MED091248', '光学公差分析', '[]', 'METHOD', NULL, '["JC-2RYN3QDYZK"]', 'LLM_GEN', 'SK091245', 4, 2, NULL),
  ('MED091249', '光学堆叠设计', '[]', 'METHOD', NULL, '["JC-2RYN3QDYZK"]', 'LLM_GEN', 'SK091245', 4, 2, NULL),
  ('SK091250', 'VCM/OIS 机构', '["对焦防抖机构"]', 'SKILL', NULL, '["JC-2RYN3QDYZK"]', 'LLM_GEN', 'SK091245', 4, 2, NULL),
  ('SK091251', 'AF 马达驱动设计', '[]', 'SKILL', NULL, '["JC-2RYN3QDYZK"]', 'LLM_GEN', 'SK091245', 4, 2, NULL),
  ('MED091252', '窗口与滤光片选型', '[]', 'METHOD', NULL, '["JC-2RYN3QDYZK"]', 'LLM_GEN', 'SK091245', 4, 2, NULL),
  ('MED091253', '模组光学测试', '[]', 'METHOD', NULL, '["JC-2RYN3QDYZK"]', 'LLM_GEN', 'SK091245', 4, 2, NULL),
  ('SK091254', '变焦模组设计', '[]', 'SKILL', NULL, '["JC-2RYN3QDYZK"]', 'LLM_GEN', 'SK091245', 4, 2, NULL),
  ('MED091255', '镜头厂协同', '[]', 'METHOD', NULL, '["JC-2RYN3QDYZK"]', 'LLM_GEN', 'SK091245', 4, 2, NULL),
  ('MED091256', '光学量产良率', '[]', 'METHOD', NULL, '["JC-2RYN3QDYZK"]', 'LLM_GEN', 'SK091245', 4, 2, NULL),
  ('MED091257', '光学新材料跟踪', '[]', 'METHOD', NULL, '["JC-2RYN3QDYZK"]', 'LLM_GEN', 'SK091245', 4, 2, NULL),
  ('MED091258', '红外与滤光方案', '[]', 'METHOD', NULL, '["JC-2RYN3QDYZK"]', 'LLM_GEN', 'SK091245', 4, 2, NULL),
  ('MED091259', '光学防抖标定', '[]', 'METHOD', NULL, '["JC-2RYN3QDYZK"]', 'LLM_GEN', 'SK091245', 4, 2, NULL),
  ('MED091260', '光学传递函数评估', '["MTF评估"]', 'METHOD', NULL, '["JC-2RYN3QDYZK"]', 'LLM_GEN', 'SK091143', 3, 2, NULL),
  ('EXP091261', '光学设计经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 3 款以上模组光学方案量产"}', '["JC-2RYN3QDYZK"]', 'LLM_GEN', 'SK091143', 3, 2, NULL);
COMMIT;
-- [REVIEW] MED091247 杂散光分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091248 光学公差分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091249 光学堆叠设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091250 VCM/OIS 机构 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091251 AF 马达驱动设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091252 窗口与滤光片选型 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091253 模组光学测试 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091254 变焦模组设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091255 镜头厂协同 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091256 光学量产良率 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091257 光学新材料跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091258 红外与滤光方案 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091259 光学防抖标定 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091260 光学传递函数评估 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP091261 光学设计经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-023 智能硬件·消费电子 × 职位 模组测试工程师（职位码: JC-2AMMKKYEO9）| 2026-11-29 | 编码区间 SK091262~EXP091276 | 来源清单 | 覆盖: 20条(新15+复用5) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK091262', '模组测试方案', '["通信模组测试"]', 'SKILL', NULL, '["JC-2AMMKKYEO9"]', 'LLM_GEN', 'SK091143', 3, 2, NULL),
  ('MED091263', '模组功能测试', '[]', 'METHOD', NULL, '["JC-2AMMKKYEO9"]', 'LLM_GEN', 'SK091262', 4, 2, NULL),
  ('MED091264', '模组射频测试', '[]', 'METHOD', NULL, '["JC-2AMMKKYEO9"]', 'LLM_GEN', 'SK091262', 4, 2, NULL),
  ('MED091265', '模组功耗测试', '[]', 'METHOD', NULL, '["JC-2AMMKKYEO9"]', 'LLM_GEN', 'SK091262', 4, 2, NULL),
  ('MED091266', '模组老化测试', '[]', 'METHOD', NULL, '["JC-2AMMKKYEO9"]', 'LLM_GEN', 'SK091262', 4, 2, NULL),
  ('MED091267', '模组环境试验', '[]', 'METHOD', NULL, '["JC-2AMMKKYEO9"]', 'LLM_GEN', 'SK091262', 4, 2, NULL),
  ('MED091268', '模组机械应力', '["跌落与应力"]', 'METHOD', NULL, '["JC-2AMMKKYEO9"]', 'LLM_GEN', 'SK091262', 4, 2, NULL),
  ('MED091269', '模组兼容性验证', '[]', 'METHOD', NULL, '["JC-2AMMKKYEO9"]', 'LLM_GEN', 'SK091262', 4, 2, NULL),
  ('MED091270', '模组认证送测', '[]', 'METHOD', NULL, '["JC-2AMMKKYEO9"]', 'LLM_GEN', 'SK091262', 4, 2, NULL),
  ('MED091271', '模组治具自动化', '[]', 'METHOD', NULL, '["JC-2AMMKKYEO9"]', 'LLM_GEN', 'SK091262', 4, 2, NULL),
  ('MED091272', '模组良率分析', '[]', 'METHOD', NULL, '["JC-2AMMKKYEO9"]', 'LLM_GEN', 'SK091262', 4, 2, NULL),
  ('MED091273', '模组失效定位', '[]', 'METHOD', NULL, '["JC-2AMMKKYEO9"]', 'LLM_GEN', 'SK091262', 4, 2, NULL),
  ('MED091274', '渗透与安全测试', '["模组安全测试"]', 'METHOD', NULL, '["JC-2AMMKKYEO9"]', 'LLM_GEN', 'SK091143', 3, 2, NULL),
  ('MED091275', '与主机厂联测', '[]', 'METHOD', NULL, '["JC-2AMMKKYEO9"]', 'LLM_GEN', 'SK091143', 3, 2, NULL),
  ('EXP091276', '模组测试经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 3 类以上模组的测试体系"}', '["JC-2AMMKKYEO9"]', 'LLM_GEN', 'SK091143', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK091262 模组测试方案 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091263 模组功能测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091264 模组射频测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091265 模组功耗测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091266 模组老化测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091267 模组环境试验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091268 模组机械应力 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091269 模组兼容性验证 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091270 模组认证送测 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091271 模组治具自动化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091272 模组良率分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091273 模组失效定位 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091274 渗透与安全测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091275 与主机厂联测 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP091276 模组测试经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-023 智能硬件·消费电子 × 职位 关节模组测试工程师（职位码: JC-QX1CDRWSO）| 2026-11-29 | 编码区间 SK091277~EXP091293 | 来源清单 | 覆盖: 20条(新17+复用3) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK091277', '关节模组测试', '["关节测试"]', 'SKILL', NULL, '["JC-QX1CDRWSO"]', 'LLM_GEN', 'SK091143', 3, 2, NULL),
  ('MED091278', '关节性能测试', '["扭矩/转速测试"]', 'METHOD', NULL, '["JC-QX1CDRWSO"]', 'LLM_GEN', 'SK091277', 4, 2, NULL),
  ('MED091279', '关节精度测试', '[]', 'METHOD', NULL, '["JC-QX1CDRWSO"]', 'LLM_GEN', 'SK091277', 4, 2, NULL),
  ('MED091280', '关节温升测试', '[]', 'METHOD', NULL, '["JC-QX1CDRWSO"]', 'LLM_GEN', 'SK091277', 4, 2, NULL),
  ('MED091281', '关节寿命测试', '[]', 'METHOD', NULL, '["JC-QX1CDRWSO"]', 'LLM_GEN', 'SK091277', 4, 2, NULL),
  ('MED091282', '关节噪声测试', '[]', 'METHOD', NULL, '["JC-QX1CDRWSO"]', 'LLM_GEN', 'SK091277', 4, 2, NULL),
  ('MED091283', '关节通信测试', '[]', 'METHOD', NULL, '["JC-QX1CDRWSO"]', 'LLM_GEN', 'SK091277', 4, 2, NULL),
  ('MED091284', '编码器精度验证', '[]', 'METHOD', NULL, '["JC-QX1CDRWSO"]', 'LLM_GEN', 'SK091277', 4, 2, NULL),
  ('MED091285', '力矩传感器校准', '[]', 'METHOD', NULL, '["JC-QX1CDRWSO"]', 'LLM_GEN', 'SK091277', 4, 2, NULL),
  ('MED091286', '关节环境试验', '[]', 'METHOD', NULL, '["JC-QX1CDRWSO"]', 'LLM_GEN', 'SK091277', 4, 2, NULL),
  ('MED091287', '关节老化筛选', '[]', 'METHOD', NULL, '["JC-QX1CDRWSO"]', 'LLM_GEN', 'SK091277', 4, 2, NULL),
  ('MED091288', '关节台架搭建', '[]', 'METHOD', NULL, '["JC-QX1CDRWSO"]', 'LLM_GEN', 'SK091277', 4, 2, NULL),
  ('MED091289', '冲击与过载测试', '[]', 'METHOD', NULL, '["JC-QX1CDRWSO"]', 'LLM_GEN', 'SK091277', 4, 2, NULL),
  ('MED091290', '防护等级验证', '[]', 'METHOD', NULL, '["JC-QX1CDRWSO"]', 'LLM_GEN', 'SK091277', 4, 2, NULL),
  ('MED091291', '测试规范编写', '[]', 'METHOD', NULL, '["JC-QX1CDRWSO"]', 'LLM_GEN', 'SK091277', 4, 2, NULL),
  ('MED091292', '堵转与过载保护测试', '[]', 'METHOD', NULL, '["JC-QX1CDRWSO"]', 'LLM_GEN', 'SK091143', 3, 2, NULL),
  ('EXP091293', '关节模组测试经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"搭建关节模组测试线并支撑量产 1 年以上"}', '["JC-QX1CDRWSO"]', 'LLM_GEN', 'SK091143', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK091277 关节模组测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091278 关节性能测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091279 关节精度测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091280 关节温升测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091281 关节寿命测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091282 关节噪声测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091283 关节通信测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091284 编码器精度验证 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091285 力矩传感器校准 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091286 关节环境试验 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091287 关节老化筛选 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091288 关节台架搭建 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091289 冲击与过载测试 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091290 防护等级验证 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091291 测试规范编写 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091292 堵转与过载保护测试 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP091293 关节模组测试经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-023 智能硬件·消费电子 × 职位 关节模组工程师（职位码: JC-1Y82SE8683）| 2026-11-29 | 编码区间 SK091294~EXP091309 | 来源清单 | 覆盖: 20条(新16+复用4) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK091294', '关节模组设计', '["一体化关节"]', 'SKILL', NULL, '["JC-1Y82SE8683"]', 'LLM_GEN', 'SK091143', 3, 2, NULL),
  ('SK091295', '减速器选型与应用', '[]', 'SKILL', NULL, '["JC-1Y82SE8683"]', 'LLM_GEN', 'SK091294', 4, 2, NULL),
  ('MED091296', '关节电机选型', '[]', 'METHOD', NULL, '["JC-1Y82SE8683"]', 'LLM_GEN', 'SK091294', 4, 2, NULL),
  ('SK091297', '关节驱动集成', '[]', 'SKILL', NULL, '["JC-1Y82SE8683"]', 'LLM_GEN', 'SK091294', 4, 2, NULL),
  ('SK091298', '编码器选型与集成', '[]', 'SKILL', NULL, '["JC-1Y82SE8683"]', 'LLM_GEN', 'SK091294', 4, 2, NULL),
  ('SK091299', '力矩传感器集成', '[]', 'SKILL', NULL, '["JC-1Y82SE8683"]', 'LLM_GEN', 'SK091294', 4, 2, NULL),
  ('SK091300', '柔顺机构设计', '["输出刚度设计"]', 'SKILL', NULL, '["JC-1Y82SE8683"]', 'LLM_GEN', 'SK091294', 4, 2, NULL),
  ('MED091301', '结构紧凑化设计', '[]', 'METHOD', NULL, '["JC-1Y82SE8683"]', 'LLM_GEN', 'SK091294', 4, 2, NULL),
  ('MED091302', '关节散热设计', '[]', 'METHOD', NULL, '["JC-1Y82SE8683"]', 'LLM_GEN', 'SK091294', 4, 2, NULL),
  ('MED091303', '润滑与防护', '[]', 'METHOD', NULL, '["JC-1Y82SE8683"]', 'LLM_GEN', 'SK091294', 4, 2, NULL),
  ('MED091304', '关节装配工艺', '[]', 'METHOD', NULL, '["JC-1Y82SE8683"]', 'LLM_GEN', 'SK091294', 4, 2, NULL),
  ('MED091305', '关节成本优化', '[]', 'METHOD', NULL, '["JC-1Y82SE8683"]', 'LLM_GEN', 'SK091294', 4, 2, NULL),
  ('MED091306', '关节可靠性设计', '[]', 'METHOD', NULL, '["JC-1Y82SE8683"]', 'LLM_GEN', 'SK091294', 4, 2, NULL),
  ('MED091307', '减速方案对比', '["谐波/行星对比"]', 'METHOD', NULL, '["JC-1Y82SE8683"]', 'LLM_GEN', 'SK091294', 4, 2, NULL),
  ('MED091308', '关节标定方法', '[]', 'METHOD', NULL, '["JC-1Y82SE8683"]', 'LLM_GEN', 'SK091294', 4, 2, NULL),
  ('EXP091309', '关节模组经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 2 款以上关节模组的开发与量产"}', '["JC-1Y82SE8683"]', 'LLM_GEN', 'SK091143', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK091294 关节模组设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091295 减速器选型与应用 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091296 关节电机选型 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091297 关节驱动集成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091298 编码器选型与集成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091299 力矩传感器集成 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091300 柔顺机构设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091301 结构紧凑化设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091302 关节散热设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091303 润滑与防护 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091304 关节装配工艺 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091305 关节成本优化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091306 关节可靠性设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091307 减速方案对比 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091308 关节标定方法 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP091309 关节模组经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-023 智能硬件·消费电子 × 职位 音频工程师（职位码: JC-5SVZI1UFH）| 2026-11-29 | 编码区间 SK091310~EXP091321 | 来源清单 | 覆盖: 20条(新12+复用8) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK091310', '音频系统设计', '["智能音频设计"]', 'SKILL', NULL, '["JC-5SVZI1UFH"]', 'LLM_GEN', 'SK091144', 3, 2, NULL),
  ('SK091311', '音频信号链设计', '[]', 'SKILL', NULL, '["JC-5SVZI1UFH"]', 'LLM_GEN', 'SK091310', 4, 2, NULL),
  ('SK091312', '语音增强算法基础', '["回声消除与降噪"]', 'SKILL', NULL, '["JC-5SVZI1UFH"]', 'LLM_GEN', 'SK091310', 4, 2, NULL),
  ('SK091313', '扬声器保护设计', '[]', 'SKILL', NULL, '["JC-5SVZI1UFH"]', 'LLM_GEN', 'SK091310', 4, 2, NULL),
  ('MED091314', '音效与 EQ 调音', '[]', 'METHOD', NULL, '["JC-5SVZI1UFH"]', 'LLM_GEN', 'SK091310', 4, 2, NULL),
  ('SK091315', '音频接口', '["I2S/TDM接口"]', 'SKILL', NULL, '["JC-5SVZI1UFH"]', 'LLM_GEN', 'SK091310', 4, 2, NULL),
  ('SK091316', '全双工语音设计', '[]', 'SKILL', NULL, '["JC-5SVZI1UFH"]', 'LLM_GEN', 'SK091310', 4, 2, NULL),
  ('SK091317', '音频驱动与固件', '[]', 'SKILL', NULL, '["JC-5SVZI1UFH"]', 'LLM_GEN', 'SK091310', 4, 2, NULL),
  ('MED091318', '多通道音频同步', '[]', 'METHOD', NULL, '["JC-5SVZI1UFH"]', 'LLM_GEN', 'SK091310', 4, 2, NULL),
  ('MED091319', '音频功耗优化', '[]', 'METHOD', NULL, '["JC-5SVZI1UFH"]', 'LLM_GEN', 'SK091310', 4, 2, NULL),
  ('MED091320', '声学器件选型', '[]', 'METHOD', NULL, '["JC-5SVZI1UFH"]', 'LLM_GEN', 'SK091144', 3, 2, NULL),
  ('EXP091321', '音频经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 3 款以上智能音频整机开发"}', '["JC-5SVZI1UFH"]', 'LLM_GEN', 'SK091144', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK091310 音频系统设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091311 音频信号链设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091312 语音增强算法基础 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091313 扬声器保护设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091314 音效与 EQ 调音 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091315 音频接口 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091316 全双工语音设计 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091317 音频驱动与固件 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091318 多通道音频同步 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091319 音频功耗优化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091320 声学器件选型 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP091321 音频经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-023 智能硬件·消费电子 × 职位 GNSS 定位融合算法工程师（职位码: JC-1E1GXD60E7）| 2026-11-29 | 编码区间 SK091322~MED091340 | 来源清单 [991000051] GNSS 定位技术资料 | NovAtel | https://novatel.com/ | 覆盖: 21条(新19+复用2) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK091322', '多源定位融合开发', '["融合定位开发"]', 'SKILL', NULL, '["JC-1E1GXD60E7"]', 'MINED', 'SK091144', 3, 2, '[991000051]'),
  ('SK091323', '定位融合算法', '[]', 'SKILL', NULL, '["JC-1E1GXD60E7"]', 'LLM_GEN', 'SK091144', 3, 2, NULL),
  ('SK091324', 'GNSS 原理', '[]', 'SKILL', NULL, '["JC-1E1GXD60E7"]', 'MINED', 'SK091322', 4, 2, '[991000051]'),
  ('SK091325', 'RTK 与差分定位', '[]', 'SKILL', NULL, '["JC-1E1GXD60E7"]', 'LLM_GEN', 'SK091322', 4, 2, NULL),
  ('SK091326', '卡尔曼滤波融合', '["多传感器融合滤波"]', 'SKILL', NULL, '["JC-1E1GXD60E7"]', 'LLM_GEN', 'SK091322', 4, 2, NULL),
  ('SK091327', '惯性导航基础', '[]', 'SKILL', NULL, '["JC-1E1GXD60E7"]', 'LLM_GEN', 'SK091322', 4, 2, NULL),
  ('SK091328', '视觉定位基础', '[]', 'SKILL', NULL, '["JC-1E1GXD60E7"]', 'LLM_GEN', 'SK091322', 4, 2, NULL),
  ('SK091329', 'UWB 与室内定位', '[]', 'SKILL', NULL, '["JC-1E1GXD60E7"]', 'LLM_GEN', 'SK091322', 4, 2, NULL),
  ('MED091330', '多路径抑制', '[]', 'METHOD', NULL, '["JC-1E1GXD60E7"]', 'LLM_GEN', 'SK091322', 4, 2, NULL),
  ('MED091331', '弱轨与遮蔽场景', '[]', 'METHOD', NULL, '["JC-1E1GXD60E7"]', 'LLM_GEN', 'SK091322', 4, 2, NULL),
  ('MED091332', 'PDR 与航位推算', '[]', 'METHOD', NULL, '["JC-1E1GXD60E7"]', 'LLM_GEN', 'SK091322', 4, 2, NULL),
  ('MED091333', '定位精度评估', '[]', 'METHOD', NULL, '["JC-1E1GXD60E7"]', 'LLM_GEN', 'SK091322', 4, 2, NULL),
  ('MED091334', '授时与同步', '[]', 'METHOD', NULL, '["JC-1E1GXD60E7"]', 'LLM_GEN', 'SK091322', 4, 2, NULL),
  ('MED091335', '数据回灌分析', '[]', 'METHOD', NULL, '["JC-1E1GXD60E7"]', 'LLM_GEN', 'SK091322', 4, 2, NULL),
  ('MED091336', 'GNSS 芯片选型', '[]', 'METHOD', NULL, '["JC-1E1GXD60E7"]', 'LLM_GEN', 'SK091322', 4, 2, NULL),
  ('MED091337', '高精度地图对齐', '[]', 'METHOD', NULL, '["JC-1E1GXD60E7"]', 'LLM_GEN', 'SK091322', 4, 2, NULL),
  ('MED091338', '定位天线要求', '[]', 'METHOD', NULL, '["JC-1E1GXD60E7"]', 'LLM_GEN', 'SK091322', 4, 2, NULL),
  ('MED091339', '定位单元可靠性', '[]', 'METHOD', NULL, '["JC-1E1GXD60E7"]', 'LLM_GEN', 'SK091322', 4, 2, NULL),
  ('MED091340', '实时性优化', '[]', 'METHOD', NULL, '["JC-1E1GXD60E7"]', 'LLM_GEN', 'SK091322', 4, 2, NULL);
COMMIT;
-- [REVIEW] SK091323 定位融合算法 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091325 RTK 与差分定位 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091326 卡尔曼滤波融合 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091327 惯性导航基础 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091328 视觉定位基础 | LLM_GEN 待人工补充来源
-- [REVIEW] SK091329 UWB 与室内定位 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091330 多路径抑制 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091331 弱轨与遮蔽场景 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091332 PDR 与航位推算 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091333 定位精度评估 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091334 授时与同步 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091335 数据回灌分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091336 GNSS 芯片选型 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091337 高精度地图对齐 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091338 定位天线要求 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091339 定位单元可靠性 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091340 实时性优化 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-023 智能硬件·消费电子 × 职位 IoT项目经理（职位码: JC-OCQ50ULBP）| 2026-11-29 | 编码区间 SK091341~EXP091355 | 来源清单 | 覆盖: 20条(新15+复用5) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK091341', 'IoT 项目管理', '["物联网项目管理"]', 'SKILL', NULL, '["JC-OCQ50ULBP"]', 'LLM_GEN', 'SK091145', 3, 2, NULL),
  ('MED091342', '需求分析与范围', '[]', 'METHOD', NULL, '["JC-OCQ50ULBP"]', 'LLM_GEN', 'SK091341', 4, 2, NULL),
  ('MED091343', '软硬件协同计划', '[]', 'METHOD', NULL, '["JC-OCQ50ULBP"]', 'LLM_GEN', 'SK091341', 4, 2, NULL),
  ('MED091344', '端云联调管理', '[]', 'METHOD', NULL, '["JC-OCQ50ULBP"]', 'LLM_GEN', 'SK091341', 4, 2, NULL),
  ('MED091345', '供应商与外包管理', '[]', 'METHOD', NULL, '["JC-OCQ50ULBP"]', 'LLM_GEN', 'SK091341', 4, 2, NULL),
  ('MED091346', '里程碑与交付管理', '[]', 'METHOD', NULL, '["JC-OCQ50ULBP"]', 'LLM_GEN', 'SK091341', 4, 2, NULL),
  ('MED091347', '风险与资源协调', '[]', 'METHOD', NULL, '["JC-OCQ50ULBP"]', 'LLM_GEN', 'SK091341', 4, 2, NULL),
  ('MED091348', '成本与预算控制', '[]', 'METHOD', NULL, '["JC-OCQ50ULBP"]', 'LLM_GEN', 'SK091341', 4, 2, NULL),
  ('MED091349', '跨团队沟通', '[]', 'METHOD', NULL, '["JC-OCQ50ULBP"]', 'LLM_GEN', 'SK091341', 4, 2, NULL),
  ('MED091350', '文档与知识沉淀', '[]', 'METHOD', NULL, '["JC-OCQ50ULBP"]', 'LLM_GEN', 'SK091341', 4, 2, NULL),
  ('MED091351', '量产导入协调', '[]', 'METHOD', NULL, '["JC-OCQ50ULBP"]', 'LLM_GEN', 'SK091341', 4, 2, NULL),
  ('MED091352', '运维与OTA策略', '[]', 'METHOD', NULL, '["JC-OCQ50ULBP"]', 'LLM_GEN', 'SK091341', 4, 2, NULL),
  ('MED091353', '生态伙伴协作', '[]', 'METHOD', NULL, '["JC-OCQ50ULBP"]', 'LLM_GEN', 'SK091341', 4, 2, NULL),
  ('MED091354', '项目组合优先级', '[]', 'METHOD', NULL, '["JC-OCQ50ULBP"]', 'LLM_GEN', 'SK091341', 4, 2, NULL),
  ('EXP091355', 'IoT 项目经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完整交付 3 个以上 IoT 项目"}', '["JC-OCQ50ULBP"]', 'LLM_GEN', 'SK091145', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK091341 IoT 项目管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091342 需求分析与范围 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091343 软硬件协同计划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091344 端云联调管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091345 供应商与外包管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091346 里程碑与交付管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091347 风险与资源协调 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091348 成本与预算控制 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091349 跨团队沟通 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091350 文档与知识沉淀 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091351 量产导入协调 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091352 运维与OTA策略 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091353 生态伙伴协作 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091354 项目组合优先级 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP091355 IoT 项目经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-023 智能硬件·消费电子 × 职位 消费电子产品经理（职位码: JC-22YUENK0YB）| 2026-11-29 | 编码区间 SK091356~EXP091371 | 来源清单 | 覆盖: 20条(新16+复用4) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK091356', '消费电子产品规划', '["消费产品定义"]', 'SKILL', NULL, '["JC-22YUENK0YB"]', 'LLM_GEN', 'SK091145', 3, 2, NULL),
  ('MED091357', '用户洞察', '[]', 'METHOD', NULL, '["JC-22YUENK0YB"]', 'LLM_GEN', 'SK091356', 4, 2, NULL),
  ('MED091358', '产品概念定义', '[]', 'METHOD', NULL, '["JC-22YUENK0YB"]', 'LLM_GEN', 'SK091356', 4, 2, NULL),
  ('MED091359', '体验指标设定', '[]', 'METHOD', NULL, '["JC-22YUENK0YB"]', 'LLM_GEN', 'SK091356', 4, 2, NULL),
  ('MED091360', '消费定价策略', '[]', 'METHOD', NULL, '["JC-22YUENK0YB"]', 'LLM_GEN', 'SK091356', 4, 2, NULL),
  ('MED091361', '渠道与上市计划', '[]', 'METHOD', NULL, '["JC-22YUENK0YB"]', 'LLM_GEN', 'SK091356', 4, 2, NULL),
  ('MED091362', '电商支持', '[]', 'METHOD', NULL, '["JC-22YUENK0YB"]', 'LLM_GEN', 'SK091356', 4, 2, NULL),
  ('MED091363', '用户口碑管理', '[]', 'METHOD', NULL, '["JC-22YUENK0YB"]', 'LLM_GEN', 'SK091356', 4, 2, NULL),
  ('MED091364', '竞品动态跟踪', '[]', 'METHOD', NULL, '["JC-22YUENK0YB"]', 'LLM_GEN', 'SK091356', 4, 2, NULL),
  ('MED091365', '销量与复购分析', '[]', 'METHOD', NULL, '["JC-22YUENK0YB"]', 'LLM_GEN', 'SK091356', 4, 2, NULL),
  ('MED091366', '退市与清库', '[]', 'METHOD', NULL, '["JC-22YUENK0YB"]', 'LLM_GEN', 'SK091356', 4, 2, NULL),
  ('MED091367', '跨品类联动', '[]', 'METHOD', NULL, '["JC-22YUENK0YB"]', 'LLM_GEN', 'SK091356', 4, 2, NULL),
  ('MED091368', '包装与配件策略', '[]', 'METHOD', NULL, '["JC-22YUENK0YB"]', 'LLM_GEN', 'SK091356', 4, 2, NULL),
  ('MED091369', '首发节奏管理', '[]', 'METHOD', NULL, '["JC-22YUENK0YB"]', 'LLM_GEN', 'SK091145', 3, 2, NULL),
  ('MED091370', '会员与增值服务', '[]', 'METHOD', NULL, '["JC-22YUENK0YB"]', 'LLM_GEN', 'SK091145', 3, 2, NULL),
  ('EXP091371', '消费产品经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 2 款以上百万台级消费产品"}', '["JC-22YUENK0YB"]', 'LLM_GEN', 'SK091145', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK091356 消费电子产品规划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091357 用户洞察 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091358 产品概念定义 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091359 体验指标设定 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091360 消费定价策略 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091361 渠道与上市计划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091362 电商支持 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091363 用户口碑管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091364 竞品动态跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091365 销量与复购分析 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091366 退市与清库 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091367 跨品类联动 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091368 包装与配件策略 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091369 首发节奏管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091370 会员与增值服务 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP091371 消费产品经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-023 智能硬件·消费电子 × 职位 机器人硬件产品经理（职位码: JC-2D7FZRQUA0）| 2026-11-29 | 编码区间 SK091372~EXP091387 | 来源清单 [991000052] ISO 机器人与人机协作标准 | ISO | https://www.iso.org/ | 覆盖: 20条(新16+复用4) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK091372', '机器人产品规划', '["机器人产品定义"]', 'SKILL', NULL, '["JC-2D7FZRQUA0"]', 'LLM_GEN', 'SK091145', 3, 2, NULL),
  ('MED091373', '应用场景定义', '[]', 'METHOD', NULL, '["JC-2D7FZRQUA0"]', 'LLM_GEN', 'SK091372', 4, 2, NULL),
  ('MED091374', '技术可行性评估', '[]', 'METHOD', NULL, '["JC-2D7FZRQUA0"]', 'LLM_GEN', 'SK091372', 4, 2, NULL),
  ('MED091375', '整机 BOM 目标', '[]', 'METHOD', NULL, '["JC-2D7FZRQUA0"]', 'LLM_GEN', 'SK091372', 4, 2, NULL),
  ('MED091376', '核心器件选型', '[]', 'METHOD', NULL, '["JC-2D7FZRQUA0"]', 'LLM_GEN', 'SK091372', 4, 2, NULL),
  ('MED091377', '机器人安全标准', '[]', 'METHOD', NULL, '["JC-2D7FZRQUA0"]', 'MINED', 'SK091372', 4, 2, '[991000052]'),
  ('MED091378', '试点与交付计划', '[]', 'METHOD', NULL, '["JC-2D7FZRQUA0"]', 'LLM_GEN', 'SK091372', 4, 2, NULL),
  ('MED091379', '服务网络规划', '[]', 'METHOD', NULL, '["JC-2D7FZRQUA0"]', 'LLM_GEN', 'SK091372', 4, 2, NULL),
  ('MED091380', '软件迭代计划', '[]', 'METHOD', NULL, '["JC-2D7FZRQUA0"]', 'LLM_GEN', 'SK091372', 4, 2, NULL),
  ('MED091381', '产品培训体系', '[]', 'METHOD', NULL, '["JC-2D7FZRQUA0"]', 'LLM_GEN', 'SK091372', 4, 2, NULL),
  ('MED091382', '交付方案定制', '[]', 'METHOD', NULL, '["JC-2D7FZRQUA0"]', 'LLM_GEN', 'SK091372', 4, 2, NULL),
  ('MED091383', '产能与爬坡计划', '[]', 'METHOD', NULL, '["JC-2D7FZRQUA0"]', 'LLM_GEN', 'SK091372', 4, 2, NULL),
  ('MED091384', '定价与商业模式设计', '[]', 'METHOD', NULL, '["JC-2D7FZRQUA0"]', 'LLM_GEN', 'SK091372', 4, 2, NULL),
  ('MED091385', '行业标准跟踪', '[]', 'METHOD', NULL, '["JC-2D7FZRQUA0"]', 'LLM_GEN', 'SK091372', 4, 2, NULL),
  ('MED091386', '案例与样板点建设', '[]', 'METHOD', NULL, '["JC-2D7FZRQUA0"]', 'LLM_GEN', 'SK091145', 3, 2, NULL),
  ('EXP091387', '机器人产品经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 1 款以上机器人产品从定义到交付"}', '["JC-2D7FZRQUA0"]', 'LLM_GEN', 'SK091145', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK091372 机器人产品规划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091373 应用场景定义 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091374 技术可行性评估 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091375 整机 BOM 目标 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091376 核心器件选型 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091378 试点与交付计划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091379 服务网络规划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091380 软件迭代计划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091381 产品培训体系 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091382 交付方案定制 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091383 产能与爬坡计划 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091384 定价与商业模式设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091385 行业标准跟踪 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091386 案例与样板点建设 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP091387 机器人产品经验 | LLM_GEN 待人工补充来源
-- BATCH: 行业 BOSS-023 智能硬件·消费电子 × 职位 机器人系统开发/交付工程师（职位码: JC-13JY55ICL2）| 2026-11-29 | 编码区间 SK091388~EXP091404 | 来源清单 | 覆盖: 20条(新17+复用3) | 缺口: 见树内标注
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('SK091388', '机器人系统集成', '["机器人交付"]', 'SKILL', NULL, '["JC-13JY55ICL2"]', 'LLM_GEN', 'SK091145', 3, 2, NULL),
  ('MED091389', '交付方案设计', '[]', 'METHOD', NULL, '["JC-13JY55ICL2"]', 'LLM_GEN', 'SK091388', 4, 2, NULL),
  ('MED091390', '系统部署与配置', '[]', 'METHOD', NULL, '["JC-13JY55ICL2"]', 'LLM_GEN', 'SK091388', 4, 2, NULL),
  ('MED091391', '产线集成对接', '[]', 'METHOD', NULL, '["JC-13JY55ICL2"]', 'LLM_GEN', 'SK091388', 4, 2, NULL),
  ('MED091392', '设备通信对接', '["PLC通讯对接"]', 'METHOD', NULL, '["JC-13JY55ICL2"]', 'LLM_GEN', 'SK091388', 4, 2, NULL),
  ('MED091393', '视觉系统集成', '[]', 'METHOD', NULL, '["JC-13JY55ICL2"]', 'LLM_GEN', 'SK091388', 4, 2, NULL),
  ('MED091394', '联调试运行', '[]', 'METHOD', NULL, '["JC-13JY55ICL2"]', 'LLM_GEN', 'SK091388', 4, 2, NULL),
  ('MED091395', '客户培训移交', '[]', 'METHOD', NULL, '["JC-13JY55ICL2"]', 'LLM_GEN', 'SK091388', 4, 2, NULL),
  ('MED091396', '运行数据采集', '[]', 'METHOD', NULL, '["JC-13JY55ICL2"]', 'LLM_GEN', 'SK091388', 4, 2, NULL),
  ('MED091397', '持续优化建议', '[]', 'METHOD', NULL, '["JC-13JY55ICL2"]', 'LLM_GEN', 'SK091388', 4, 2, NULL),
  ('MED091398', '验收资料编制', '[]', 'METHOD', NULL, '["JC-13JY55ICL2"]', 'LLM_GEN', 'SK091388', 4, 2, NULL),
  ('MED091399', '交付后支持', '[]', 'METHOD', NULL, '["JC-13JY55ICL2"]', 'LLM_GEN', 'SK091388', 4, 2, NULL),
  ('MED091400', '多项目并行管理', '[]', 'METHOD', NULL, '["JC-13JY55ICL2"]', 'LLM_GEN', 'SK091388', 4, 2, NULL),
  ('MED091401', '仿真与离线编程', '[]', 'METHOD', NULL, '["JC-13JY55ICL2"]', 'LLM_GEN', 'SK091388', 4, 2, NULL),
  ('MED091402', '交付文档标准化', '[]', 'METHOD', NULL, '["JC-13JY55ICL2"]', 'LLM_GEN', 'SK091388', 4, 2, NULL),
  ('MED091403', '网络与工业协议配置', '[]', 'METHOD', NULL, '["JC-13JY55ICL2"]', 'LLM_GEN', 'SK091388', 4, 2, NULL),
  ('EXP091404', '系统集成经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立交付 5 个以上机器人系统集成项目"}', '["JC-13JY55ICL2"]', 'LLM_GEN', 'SK091145', 3, 2, NULL);
COMMIT;
-- [REVIEW] SK091388 机器人系统集成 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091389 交付方案设计 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091390 系统部署与配置 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091391 产线集成对接 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091392 设备通信对接 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091393 视觉系统集成 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091394 联调试运行 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091395 客户培训移交 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091396 运行数据采集 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091397 持续优化建议 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091398 验收资料编制 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091399 交付后支持 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091400 多项目并行管理 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091401 仿真与离线编程 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091402 交付文档标准化 | LLM_GEN 待人工补充来源
-- [REVIEW] MED091403 网络与工业协议配置 | LLM_GEN 待人工补充来源
-- [REVIEW] EXP091404 系统集成经验 | LLM_GEN 待人工补充来源

-- =============================================================
-- 经验标签补建批次 | 2026-11-30 | agentR2 存量经验标签回挂战役第 2/4 分片
-- 来源登记: [998100005] BOSS-023 智能硬件·消费电子 各职位 JD 经验语料与存量树复核 | 本仓库 | file:docs/知识库/技能库/BOSS/02-技能_BOSS-023_智能硬件·消费电子.sql
-- BATCH: 行业 BOSS-023 智能硬件·消费电子 × 经验标签补建 | 2026-11-30 | 编码区间 EXP420069~EXP420084 | 来源清单 [998100005] | 覆盖: 16条带行业限定L2经验标签(每职位配额补至2条+) | 缺口: 每职位仅2条L2经验标签, 处于3~8条配额下限, 后续按JD样本补抽
-- =============================================================
START TRANSACTION;
INSERT INTO kb_skill
  (concept_code, concept_name, aliases, skill_kind, evidence_rules_json, job_families_json, origin, parent_code, level_no, state, source_ids)
VALUES
  ('EXP420069', '机器人结构仿真经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 3 个以上机器人结构强度与运动仿真专项"}', '["JC-155K5SF5BP"]', 'MINED', 'SK091142', 3, 2, '[998100005]'),
  ('EXP420070', '机器人运动控制调参经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 3 台以上机器人运动控制参数整定"}', '["JC-101RLDIN4J"]', 'MINED', 'SK091142', 3, 2, '[998100005]'),
  ('EXP420071', '机器人现场部署调试经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"独立完成 10 台以上机器人现场部署调试"}', '["JC-135Q4ZNHP6"]', 'MINED', 'SK091142', 3, 2, '[998100005]'),
  ('EXP420072', '机器人整机可靠性测试经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 3 款以上机器人整机可靠性测试方案"}', '["JC-13CVL53ZR1"]', 'MINED', 'SK091142', 3, 2, '[998100005]'),
  ('EXP420073', '机器人线束装配经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 5 款以上机器人线束的设计与装配导入"}', '["JC-16A597VAQV"]', 'MINED', 'SK091142', 3, 2, '[998100005]'),
  ('EXP420074', '无人机飞控调试经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 3 款以上无人机飞控参数调试与试飞"}', '["JC-15YJUDHVK1"]', 'MINED', 'SK091142', 3, 2, '[998100005]'),
  ('EXP420075', '光学模组建模仿真经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 3 个以上光学模组的建模与公差仿真"}', '["JC-2RYN3QDYZK"]', 'MINED', 'SK091143', 3, 2, '[998100005]'),
  ('EXP420076', '模组量产导入经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 3 款以上模组的量产导入与良率达标"}', '["JC-2AMMKKYEO9"]', 'MINED', 'SK091143', 3, 2, '[998100005]'),
  ('EXP420077', '关节模组寿命测试经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 3 款以上关节模组寿命测试与判定"}', '["JC-QX1CDRWSO"]', 'MINED', 'SK091143', 3, 2, '[998100005]'),
  ('EXP420078', '关节模组装配调试经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成 50 套以上关节模组的装配与精度调试"}', '["JC-1Y82SE8683"]', 'MINED', 'SK091143', 3, 2, '[998100005]'),
  ('EXP420079', '整机音频调试经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 3 款以上整机音频链路调试与量产"}', '["JC-5SVZI1UFH"]', 'MINED', 'SK091144', 3, 2, '[998100005]'),
  ('EXP420080', 'GNSS 多源融合定位经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 2 个以上 GNSS 多源融合定位算法落地"}', '["JC-1E1GXD60E7"]', 'MINED', 'SK091143', 3, 2, '[998100005]'),
  ('EXP420081', 'IoT 平台对接经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"完成 5 个以上 IoT 平台的设备接入对接"}', '["JC-OCQ50ULBP"]', 'MINED', 'SK091145', 3, 2, '[998100005]'),
  ('EXP420082', '消费电子量产爬坡经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 3 款以上消费电子整机量产爬坡"}', '["JC-22YUENK0YB"]', 'MINED', 'SK091145', 3, 2, '[998100005]'),
  ('EXP420083', '机器人产品定义经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 3 款以上机器人产品的需求定义与立项"}', '["JC-2D7FZRQUA0"]', 'MINED', 'SK091145', 3, 2, '[998100005]'),
  ('EXP420084', '机器人现场交付验收经验', '[]', 'EXPERIENCE', '{"auto_apply":false,"rule":"主导过 10 个以上机器人项目现场交付验收"}', '["JC-13JY55ICL2"]', 'MINED', 'SK091145', 3, 2, '[998100005]');
COMMIT;
-- [REVIEW] EXP420069 机器人结构仿真经验 待人工复核
-- [REVIEW] EXP420070 机器人运动控制调参经验 待人工复核
-- [REVIEW] EXP420071 机器人现场部署调试经验 待人工复核
-- [REVIEW] EXP420072 机器人整机可靠性测试经验 待人工复核
-- [REVIEW] EXP420073 机器人线束装配经验 待人工复核
-- [REVIEW] EXP420074 无人机飞控调试经验 待人工复核
-- [REVIEW] EXP420075 光学模组建模仿真经验 待人工复核
-- [REVIEW] EXP420076 模组量产导入经验 待人工复核
-- [REVIEW] EXP420077 关节模组寿命测试经验 待人工复核
-- [REVIEW] EXP420078 关节模组装配调试经验 待人工复核
-- [REVIEW] EXP420079 整机音频调试经验 待人工复核
-- [REVIEW] EXP420080 GNSS 多源融合定位经验 待人工复核
-- [REVIEW] EXP420081 IoT 平台对接经验 待人工复核
-- [REVIEW] EXP420082 消费电子量产爬坡经验 待人工复核
-- [REVIEW] EXP420083 机器人产品定义经验 待人工复核
-- [REVIEW] EXP420084 机器人现场交付验收经验 待人工复核
