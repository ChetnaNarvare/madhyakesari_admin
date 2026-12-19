-- V2: the site's real category structure (needed in every environment).
-- Slugs match the Flutter app's routes (/category/<slug>).

INSERT INTO categories (slug, name_hi, name_en, sort_order) VALUES
    ('india',          'भारत',         'India',          10),
    ('madhya-pradesh', 'मध्य प्रदेश',   'Madhya Pradesh', 20),
    ('chhattisgarh',   'छत्तीसगढ़',     'Chhattisgarh',   30),
    ('uttar-pradesh',  'उत्तर प्रदेश',   'Uttar Pradesh',  40),
    ('sports',         'खेल',          'Sports',         50),
    ('entertainment',  'मनोरंजन',       'Entertainment',  60),
    ('world',          'विदेश',         'World',          70),
    ('religion',       'धर्म',          'Religion',       80),
    ('lifestyle',      'लाइफस्टाइल',    'Lifestyle',      90),
    ('utility',        'यूटिलिटी',      'Utility',        100);

-- City sub-categories. show_in_nav = FALSE: they appear under their state, not in the top nav.
INSERT INTO categories (slug, name_hi, name_en, parent_id, sort_order, show_in_nav)
SELECT v.slug, v.name_hi, v.name_en, p.id, v.sort_order, FALSE
FROM (VALUES
    ('bhopal',   'भोपाल',   'Bhopal',   'madhya-pradesh', 1),
    ('indore',   'इंदौर',    'Indore',   'madhya-pradesh', 2),
    ('ujjain',   'उज्जैन',   'Ujjain',   'madhya-pradesh', 3),
    ('jabalpur', 'जबलपुर',  'Jabalpur', 'madhya-pradesh', 4),
    ('gwalior',  'ग्वालियर', 'Gwalior',  'madhya-pradesh', 5),
    ('raipur',   'रायपुर',   'Raipur',   'chhattisgarh',   1),
    ('bilaspur', 'बिलासपुर', 'Bilaspur', 'chhattisgarh',   2),
    ('bastar',   'बस्तर',    'Bastar',   'chhattisgarh',   3)
) AS v (slug, name_hi, name_en, parent_slug, sort_order)
JOIN categories p ON p.slug = v.parent_slug;
