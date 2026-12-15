-- Align the existing v1 dictionary with the supported residence and travel predicates.
START TRANSACTION;

UPDATE kb_facet
SET allowed_uses = JSON_ARRAY('qualification', 'ranking', 'review')
WHERE version = 1 AND facet_code = 'BASIC.LOCATION';

UPDATE kb_facet
SET allowed_uses = JSON_ARRAY('opportunity', 'qualification', 'ranking', 'review')
WHERE version = 1 AND facet_code = 'INTENT.TRAVEL';

COMMIT;
