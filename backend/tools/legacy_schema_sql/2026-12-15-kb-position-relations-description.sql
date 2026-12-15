-- Run via tools.migrate_kb_position_relations to back up and verify the target first.
-- Stop if any of the three legacy columns has populated relationship data.
ALTER TABLE kb_position
  ADD COLUMN description VARCHAR(512) NULL COMMENT '岗位职责和典型工作概述' AFTER concept_name,
  DROP COLUMN related_json,
  DROP COLUMN function_json,
  DROP COLUMN relation_rules;
