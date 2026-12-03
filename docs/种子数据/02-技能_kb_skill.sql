-- Java 语言（Oracle）https://www.oracle.com/java/
-- Python 语言（Python Software Foundation）https://www.python.org/about/
-- Office 办公套件（Microsoft）https://support.microsoft.com/en-us/office/lifecycle/lc-account/what-s-the-difference-between-microsoft-365-and-office-2024
-- 只补充当前库中没有的概念。运营已占用的编码、标准名称或别名保留原状。
INSERT INTO kb_skill (concept_code, concept_name, skill_kind, aliases, origin)
WITH seed AS (
  SELECT 'skill-java' AS code, 'Java' AS label, 'SKILL' AS kind, NULL AS alias_name
  UNION ALL SELECT 'skill-python', 'Python', 'SKILL', NULL
  UNION ALL SELECT 'tool-microsoft-office', 'Microsoft Office', 'TOOL', 'Office'
)
SELECT s.code, s.label, s.kind,
       IF(s.alias_name IS NULL, JSON_ARRAY(), JSON_ARRAY(s.alias_name)), 1
FROM seed s
WHERE NOT EXISTS (
  SELECT 1 FROM kb_skill k
  WHERE k.concept_code = s.code
     OR k.concept_name IN (s.label, s.alias_name)
     OR EXISTS (
       SELECT 1
       FROM JSON_TABLE(COALESCE(k.aliases, JSON_ARRAY()), '$[*]'
         COLUMNS (alias_name VARCHAR(192) PATH '$')) a
       WHERE TRIM(a.alias_name) IN (s.label, s.alias_name)
     )
);
