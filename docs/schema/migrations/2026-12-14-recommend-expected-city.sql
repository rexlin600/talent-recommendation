-- An explicit candidate city criterion can filter or rank. Job addresses remain offerings.
UPDATE kb_facet
SET allowed_uses = JSON_ARRAY('opportunity', 'qualification', 'ranking')
WHERE version = 1 AND facet_code = 'INTENT.CITY';
