-- Run only on an existing database that has completed the previous two-table cutover.
-- Keep API and executor writers stopped until they load the matching code.
-- This statement preserves rows, keys, and column definitions.
RENAME TABLE
  `kb_mapping_occurrence` TO `ops_kb_mapping_occurrence`,
  `kb_mapping_review_event` TO `ops_kb_mapping_review_event`;
