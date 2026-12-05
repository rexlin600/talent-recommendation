SET NAMES utf8mb4;

-- 湖北交通投资集团的统一社会信用代码及行业见发行人 2023 年募集说明书。
-- https://static.cninfo.com.cn/finalpage/2023-03-03/1216049874.PDF#page=51
-- 湖北交投集团简称见公司招聘公告。https://job.hust.edu.cn/zpinfo1/2386788.htm
INSERT INTO kb_company (company_code, company_name, unified_code, industry_json, main_business, aliases, origin)
SELECT '91420000562707438F', '湖北交通投资集团有限公司', '91420000562707438F',
       JSON_ARRAY(i.concept_code), '交通基础设施的投资、建设与运营。', JSON_ARRAY('湖北交投集团'), 1
FROM kb_industry i
WHERE i.concept_code = 'HY000683' AND i.state = 1 AND i.is_deleted = 0 AND i.review_status <> 2
  AND NOT EXISTS (
    SELECT 1 FROM kb_company c
    WHERE c.is_deleted = 0 AND (
      c.company_code = '91420000562707438F' OR c.unified_code = '91420000562707438F'
      OR c.company_name = '湖北交通投资集团有限公司'
      OR JSON_CONTAINS(c.aliases, JSON_QUOTE('湖北交投集团'))
    )
  );

-- 武汉城市建设集团：信用代码见发行人年报，公司官网列建筑施工为核心业务。
-- https://static.sse.com.cn/disclosure/bond/announcement/company/c/new/2024-04-26/115296_20240426_N036.pdf#page=5
-- https://whucg.cn/company-profile.html
-- 中建三局集团：发行人所属行业为建筑业，披露的控股股东为中国建筑第三工程局有限公司。
-- https://static.sse.com.cn/bond/bridge2/disclosure/announcement/c/202611/6d556e_20261104_HTSW.pdf#page=38
-- 中国建筑第三工程局：信用代码及工程施工经营范围见披露文件。
-- https://cwcg.cscec.com/zjxb/tzzgx/gsgg/xibu2023/202303/P020230324619137853283.pdf#page=20
INSERT INTO kb_company (company_code, company_name, unified_code, industry_json, main_business, aliases, origin)
SELECT e.company_code, e.company_name, e.company_code, JSON_ARRAY(i.concept_code),
       e.main_business, e.aliases, 1
FROM (
    SELECT '91420100737546008W' AS company_code, '武汉城市建设集团有限公司' AS company_name,
           '城市更新、建筑施工及城市运营。' AS main_business, JSON_ARRAY('武汉城建集团') AS aliases
    UNION ALL
    SELECT '91420000757013137P', '中建三局集团有限公司', '房屋建筑、基础设施建设及工程总承包。', JSON_ARRAY()
    UNION ALL
    SELECT '91420100177738297E', '中国建筑第三工程局有限公司', '房屋建筑、基础设施建设及工程总承包。', JSON_ARRAY()
) e
JOIN kb_industry i ON i.concept_code = 'HY000278' AND i.state = 1 AND i.is_deleted = 0 AND i.review_status <> 2
WHERE NOT EXISTS (
    SELECT 1 FROM kb_company c
    WHERE c.is_deleted = 0 AND (
      c.company_code = e.company_code OR c.unified_code = e.company_code
      OR c.company_name = e.company_name OR JSON_OVERLAPS(c.aliases, e.aliases)
    )
);
