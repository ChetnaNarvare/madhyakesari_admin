-- V101: simpler category list.
--  * City sub-categories (Bhopal, Indore, Raipur ...) are removed; their stories and videos move to the state.
--  * Uttar Pradesh is removed; its stories and videos move to India (भारत).
-- Numbered 101 so it also runs after the V100 demo data on local (dev) databases.

UPDATE articles a SET category_id = c.parent_id
FROM categories c
WHERE a.category_id = c.id AND c.parent_id IS NOT NULL;

UPDATE videos v SET category_id = c.parent_id
FROM categories c
WHERE v.category_id = c.id AND c.parent_id IS NOT NULL;

DELETE FROM categories WHERE parent_id IS NOT NULL;

UPDATE articles SET category_id = (SELECT id FROM categories WHERE slug = 'india')
WHERE category_id = (SELECT id FROM categories WHERE slug = 'uttar-pradesh')
  AND EXISTS (SELECT 1 FROM categories WHERE slug = 'india');

UPDATE videos SET category_id = (SELECT id FROM categories WHERE slug = 'india')
WHERE category_id = (SELECT id FROM categories WHERE slug = 'uttar-pradesh');

DELETE FROM categories
WHERE slug = 'uttar-pradesh'
  AND NOT EXISTS (SELECT 1 FROM articles a JOIN categories c ON c.id = a.category_id WHERE c.slug = 'uttar-pradesh');
