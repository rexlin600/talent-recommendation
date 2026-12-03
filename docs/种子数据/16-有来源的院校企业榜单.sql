-- 已核验的部分榜单记录。每条绑定实体的稳定编码和标准全称。
-- QS 为 2027 世界大学综合排名，六校逐条链接至 QS 官方院校历年榜单，南京大学为并列第 90。
-- 财富为 2026 年中国 500 强（按营业收入），集团、分支机构和客户分别核对。
SET NAMES utf8mb4;
START TRANSACTION;

INSERT INTO kb_entity_listing (catalog, entity_id, listing_key, listing_name, edition_year, rank_no, is_tied, source_url)
SELECT 'school', e.id, 'QS_WUR', 'QS 世界大学排名', 2027, v.rank_no, v.is_tied,
    CONCAT('https://www.topuniversities.com/universities/', v.school_slug)
FROM kb_school e
JOIN (
    SELECT '4111010001' AS code, '北京大学' AS label, 13 AS rank_no, 0 AS is_tied, 'peking-university' AS school_slug
    UNION ALL
    SELECT '4111010003' AS code, '清华大学' AS label, 14 AS rank_no, 0 AS is_tied, 'tsinghua-university' AS school_slug
    UNION ALL
    SELECT '4131010246' AS code, '复旦大学' AS label, 26 AS rank_no, 0 AS is_tied, 'fudan-university' AS school_slug
    UNION ALL
    SELECT '4131010248' AS code, '上海交通大学' AS label, 36 AS rank_no, 0 AS is_tied, 'shanghai-jiao-tong-university' AS school_slug
    UNION ALL
    SELECT '4133010335' AS code, '浙江大学' AS label, 47 AS rank_no, 0 AS is_tied, 'zhejiang-university' AS school_slug
    UNION ALL
    SELECT '4132010284' AS code, '南京大学' AS label, 90 AS rank_no, 1 AS is_tied, 'nanjing-university' AS school_slug
) v ON e.school_code = v.code AND BINARY e.school_name = BINARY v.label
WHERE e.state = 1 AND e.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_entity_listing l WHERE l.catalog = 'school' AND l.entity_id = e.id
    AND l.listing_key = 'QS_WUR' AND l.edition_year = 2027);

INSERT INTO kb_entity_listing (catalog, entity_id, listing_key, listing_name, edition_year, rank_no, is_tied, source_url)
SELECT 'company', e.id, 'FORTUNE_CN_500', '《财富》中国500强', 2026, v.rank_no, v.is_tied,
    'https://www.fortunechina.com/fortune500/c/2026-07/21/content_475181.htm'
FROM kb_company e
JOIN (
    SELECT '91440300100012316L' AS code, '中国平安保险(集团)股份有限公司' AS label, 12 AS rank_no, 0 AS is_tied
    UNION ALL
    SELECT '91440300192317458F' AS code, '比亚迪股份有限公司' AS label, 26 AS rank_no, 0 AS is_tied
    UNION ALL
    SELECT '9144030010001686XA' AS code, '招商银行股份有限公司' AS label, 55 AS rank_no, 0 AS is_tied
) v ON e.company_code = v.code AND BINARY e.company_name = BINARY v.label
WHERE e.state = 1 AND e.is_deleted = 0
  AND NOT EXISTS (SELECT 1 FROM kb_entity_listing l WHERE l.catalog = 'company' AND l.entity_id = e.id
    AND l.listing_key = 'FORTUNE_CN_500' AND l.edition_year = 2026);

COMMIT;
