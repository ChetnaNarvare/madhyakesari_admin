-- V100: DEMO CONTENT (loaded only with the "dev" profile).
-- Invented headlines matching the Flutter mock data. Never runs in production.

-- Demo staff. password_hash "!" can never match a real password (login arrives in Phase 2).
INSERT INTO users (name, email, password_hash, role) VALUES
    ('न्यूज़ डेस्क', 'desk@demo.local', '!', 'EDITOR'),
    ('रिया शर्मा', 'riya@demo.local', '!', 'REPORTER'),
    ('अमन वर्मा', 'aman@demo.local', '!', 'REPORTER'),
    ('संदीप मिश्रा', 'sandeep@demo.local', '!', 'EDITOR');

INSERT INTO tags (slug, name) VALUES ('taza-khabar', 'ताज़ा खबर'), ('hindi-news', 'हिंदी न्यूज़');

-- india
INSERT INTO media (url, thumb_url, alt_text, credit, width, height) VALUES ('https://picsum.photos/seed/india-1/1200/675', 'https://picsum.photos/seed/india-1/300/169', 'संसद के शीतकालीन सत्र की तारीखें तय, कई अहम विधेयक होंगे पेश', 'डेमो तस्वीर', 1200, 675);
INSERT INTO articles (slug, title, summary, body, category_id, author_id, featured_image_id, status, is_live, is_breaking, is_featured, published_at, view_count) VALUES (
    'india-1', 'संसद के शीतकालीन सत्र की तारीखें तय, कई अहम विधेयक होंगे पेश',
    'इस खबर से जुड़ी सभी अहम जानकारियां, अधिकारियों के बयान और आगे की स्थिति के बारे में यहां विस्तार से पढ़ें।',
    '<p>संसद के शीतकालीन सत्र की तारीखें तय, कई अहम विधेयक होंगे पेश। इस मामले में ताज़ा जानकारी सामने आई है और संबंधित विभाग ने कहा है कि स्थिति पर लगातार नज़र रखी जा रही है।</p><p>अधिकारियों के मुताबिक़ आने वाले दिनों में इससे जुड़े और अपडेट जारी किए जाएंगे। स्थानीय लोगों ने भी इस पर अपनी प्रतिक्रिया दी है।</p><p>जानकारों का मानना है कि यह फैसला लंबे समय में अहम साबित हो सकता है। फिलहाल सभी पक्षों से बातचीत जारी है।</p><p>यह एक डेमो लेख है। असली लेख एडमिन पैनल से प्रकाशित किए जाएंगे।</p>',
    (SELECT id FROM categories WHERE slug = 'india'),
    (SELECT id FROM users WHERE email = 'desk@demo.local'),
    (SELECT id FROM media WHERE url = 'https://picsum.photos/seed/india-1/1200/675'),
    'PUBLISHED', TRUE, TRUE, TRUE,
    now() - INTERVAL '12 minutes', 1840);
INSERT INTO media (url, thumb_url, alt_text, credit, width, height) VALUES ('https://picsum.photos/seed/india-2/1200/675', 'https://picsum.photos/seed/india-2/300/169', 'देशभर में बदलेगा मौसम, कई राज्यों में बारिश का अलर्ट जारी', 'डेमो तस्वीर', 1200, 675);
INSERT INTO articles (slug, title, summary, body, category_id, author_id, featured_image_id, status, is_live, is_breaking, is_featured, published_at, view_count) VALUES (
    'india-2', 'देशभर में बदलेगा मौसम, कई राज्यों में बारिश का अलर्ट जारी',
    'इस खबर से जुड़ी सभी अहम जानकारियां, अधिकारियों के बयान और आगे की स्थिति के बारे में यहां विस्तार से पढ़ें।',
    '<p>देशभर में बदलेगा मौसम, कई राज्यों में बारिश का अलर्ट जारी। इस मामले में ताज़ा जानकारी सामने आई है और संबंधित विभाग ने कहा है कि स्थिति पर लगातार नज़र रखी जा रही है।</p><p>अधिकारियों के मुताबिक़ आने वाले दिनों में इससे जुड़े और अपडेट जारी किए जाएंगे। स्थानीय लोगों ने भी इस पर अपनी प्रतिक्रिया दी है।</p><p>जानकारों का मानना है कि यह फैसला लंबे समय में अहम साबित हो सकता है। फिलहाल सभी पक्षों से बातचीत जारी है।</p><p>यह एक डेमो लेख है। असली लेख एडमिन पैनल से प्रकाशित किए जाएंगे।</p>',
    (SELECT id FROM categories WHERE slug = 'india'),
    (SELECT id FROM users WHERE email = 'riya@demo.local'),
    (SELECT id FROM media WHERE url = 'https://picsum.photos/seed/india-2/1200/675'),
    'PUBLISHED', FALSE, FALSE, FALSE,
    now() - INTERVAL '82 minutes', 920);
INSERT INTO media (url, thumb_url, alt_text, credit, width, height) VALUES ('https://picsum.photos/seed/india-3/1200/675', 'https://picsum.photos/seed/india-3/300/169', 'रेलवे ने त्योहारों के लिए चलाईं 200 स्पेशल ट्रेनें, देखें पूरी सूची', 'डेमो तस्वीर', 1200, 675);
INSERT INTO articles (slug, title, summary, body, category_id, author_id, featured_image_id, status, is_live, is_breaking, is_featured, published_at, view_count) VALUES (
    'india-3', 'रेलवे ने त्योहारों के लिए चलाईं 200 स्पेशल ट्रेनें, देखें पूरी सूची',
    'इस खबर से जुड़ी सभी अहम जानकारियां, अधिकारियों के बयान और आगे की स्थिति के बारे में यहां विस्तार से पढ़ें।',
    '<p>रेलवे ने त्योहारों के लिए चलाईं 200 स्पेशल ट्रेनें, देखें पूरी सूची। इस मामले में ताज़ा जानकारी सामने आई है और संबंधित विभाग ने कहा है कि स्थिति पर लगातार नज़र रखी जा रही है।</p><p>अधिकारियों के मुताबिक़ आने वाले दिनों में इससे जुड़े और अपडेट जारी किए जाएंगे। स्थानीय लोगों ने भी इस पर अपनी प्रतिक्रिया दी है।</p><p>जानकारों का मानना है कि यह फैसला लंबे समय में अहम साबित हो सकता है। फिलहाल सभी पक्षों से बातचीत जारी है।</p><p>यह एक डेमो लेख है। असली लेख एडमिन पैनल से प्रकाशित किए जाएंगे।</p>',
    (SELECT id FROM categories WHERE slug = 'india'),
    (SELECT id FROM users WHERE email = 'aman@demo.local'),
    (SELECT id FROM media WHERE url = 'https://picsum.photos/seed/india-3/1200/675'),
    'PUBLISHED', FALSE, FALSE, FALSE,
    now() - INTERVAL '152 minutes', 4310);
INSERT INTO media (url, thumb_url, alt_text, credit, width, height) VALUES ('https://picsum.photos/seed/india-4/1200/675', 'https://picsum.photos/seed/india-4/300/169', 'गांवों तक पहुंचेगा हाई-स्पीड इंटरनेट, नई योजना को मंजूरी', 'डेमो तस्वीर', 1200, 675);
INSERT INTO articles (slug, title, summary, body, category_id, author_id, featured_image_id, status, is_live, is_breaking, is_featured, published_at, view_count) VALUES (
    'india-4', 'गांवों तक पहुंचेगा हाई-स्पीड इंटरनेट, नई योजना को मंजूरी',
    'इस खबर से जुड़ी सभी अहम जानकारियां, अधिकारियों के बयान और आगे की स्थिति के बारे में यहां विस्तार से पढ़ें।',
    '<p>गांवों तक पहुंचेगा हाई-स्पीड इंटरनेट, नई योजना को मंजूरी। इस मामले में ताज़ा जानकारी सामने आई है और संबंधित विभाग ने कहा है कि स्थिति पर लगातार नज़र रखी जा रही है।</p><p>अधिकारियों के मुताबिक़ आने वाले दिनों में इससे जुड़े और अपडेट जारी किए जाएंगे। स्थानीय लोगों ने भी इस पर अपनी प्रतिक्रिया दी है।</p><p>जानकारों का मानना है कि यह फैसला लंबे समय में अहम साबित हो सकता है। फिलहाल सभी पक्षों से बातचीत जारी है।</p><p>यह एक डेमो लेख है। असली लेख एडमिन पैनल से प्रकाशित किए जाएंगे।</p>',
    (SELECT id FROM categories WHERE slug = 'india'),
    (SELECT id FROM users WHERE email = 'sandeep@demo.local'),
    (SELECT id FROM media WHERE url = 'https://picsum.photos/seed/india-4/1200/675'),
    'PUBLISHED', FALSE, FALSE, FALSE,
    now() - INTERVAL '222 minutes', 610);
INSERT INTO media (url, thumb_url, alt_text, credit, width, height) VALUES ('https://picsum.photos/seed/india-5/1200/675', 'https://picsum.photos/seed/india-5/300/169', 'पर्यावरण से जुड़े मामले में सुप्रीम कोर्ट ने केंद्र से मांगा जवाब', 'डेमो तस्वीर', 1200, 675);
INSERT INTO articles (slug, title, summary, body, category_id, author_id, featured_image_id, status, is_live, is_breaking, is_featured, published_at, view_count) VALUES (
    'india-5', 'पर्यावरण से जुड़े मामले में सुप्रीम कोर्ट ने केंद्र से मांगा जवाब',
    'इस खबर से जुड़ी सभी अहम जानकारियां, अधिकारियों के बयान और आगे की स्थिति के बारे में यहां विस्तार से पढ़ें।',
    '<p>पर्यावरण से जुड़े मामले में सुप्रीम कोर्ट ने केंद्र से मांगा जवाब। इस मामले में ताज़ा जानकारी सामने आई है और संबंधित विभाग ने कहा है कि स्थिति पर लगातार नज़र रखी जा रही है।</p><p>अधिकारियों के मुताबिक़ आने वाले दिनों में इससे जुड़े और अपडेट जारी किए जाएंगे। स्थानीय लोगों ने भी इस पर अपनी प्रतिक्रिया दी है।</p><p>जानकारों का मानना है कि यह फैसला लंबे समय में अहम साबित हो सकता है। फिलहाल सभी पक्षों से बातचीत जारी है।</p><p>यह एक डेमो लेख है। असली लेख एडमिन पैनल से प्रकाशित किए जाएंगे।</p>',
    (SELECT id FROM categories WHERE slug = 'india'),
    (SELECT id FROM users WHERE email = 'desk@demo.local'),
    (SELECT id FROM media WHERE url = 'https://picsum.photos/seed/india-5/1200/675'),
    'PUBLISHED', FALSE, FALSE, FALSE,
    now() - INTERVAL '292 minutes', 2775);

-- madhya-pradesh
INSERT INTO media (url, thumb_url, alt_text, credit, width, height) VALUES ('https://picsum.photos/seed/madhya-pradesh-1/1200/675', 'https://picsum.photos/seed/madhya-pradesh-1/300/169', 'भोपाल में बड़ी झील के किनारे बनेगा नया पर्यटन कॉरिडोर', 'डेमो तस्वीर', 1200, 675);
INSERT INTO articles (slug, title, summary, body, category_id, author_id, featured_image_id, status, is_live, is_breaking, is_featured, published_at, view_count) VALUES (
    'madhya-pradesh-1', 'भोपाल में बड़ी झील के किनारे बनेगा नया पर्यटन कॉरिडोर',
    'इस खबर से जुड़ी सभी अहम जानकारियां, अधिकारियों के बयान और आगे की स्थिति के बारे में यहां विस्तार से पढ़ें।',
    '<p>भोपाल में बड़ी झील के किनारे बनेगा नया पर्यटन कॉरिडोर। इस मामले में ताज़ा जानकारी सामने आई है और संबंधित विभाग ने कहा है कि स्थिति पर लगातार नज़र रखी जा रही है।</p><p>अधिकारियों के मुताबिक़ आने वाले दिनों में इससे जुड़े और अपडेट जारी किए जाएंगे। स्थानीय लोगों ने भी इस पर अपनी प्रतिक्रिया दी है।</p><p>जानकारों का मानना है कि यह फैसला लंबे समय में अहम साबित हो सकता है। फिलहाल सभी पक्षों से बातचीत जारी है।</p><p>यह एक डेमो लेख है। असली लेख एडमिन पैनल से प्रकाशित किए जाएंगे।</p>',
    (SELECT id FROM categories WHERE slug = 'madhya-pradesh'),
    (SELECT id FROM users WHERE email = 'riya@demo.local'),
    (SELECT id FROM media WHERE url = 'https://picsum.photos/seed/madhya-pradesh-1/1200/675'),
    'PUBLISHED', FALSE, TRUE, FALSE,
    now() - INTERVAL '23 minutes', 1877);
INSERT INTO media (url, thumb_url, alt_text, credit, width, height) VALUES ('https://picsum.photos/seed/madhya-pradesh-2/1200/675', 'https://picsum.photos/seed/madhya-pradesh-2/300/169', 'इंदौर फिर बना स्वच्छता में नंबर वन, शहर में जश्न का माहौल', 'डेमो तस्वीर', 1200, 675);
INSERT INTO articles (slug, title, summary, body, category_id, author_id, featured_image_id, status, is_live, is_breaking, is_featured, published_at, view_count) VALUES (
    'madhya-pradesh-2', 'इंदौर फिर बना स्वच्छता में नंबर वन, शहर में जश्न का माहौल',
    'इस खबर से जुड़ी सभी अहम जानकारियां, अधिकारियों के बयान और आगे की स्थिति के बारे में यहां विस्तार से पढ़ें।',
    '<p>इंदौर फिर बना स्वच्छता में नंबर वन, शहर में जश्न का माहौल। इस मामले में ताज़ा जानकारी सामने आई है और संबंधित विभाग ने कहा है कि स्थिति पर लगातार नज़र रखी जा रही है।</p><p>अधिकारियों के मुताबिक़ आने वाले दिनों में इससे जुड़े और अपडेट जारी किए जाएंगे। स्थानीय लोगों ने भी इस पर अपनी प्रतिक्रिया दी है।</p><p>जानकारों का मानना है कि यह फैसला लंबे समय में अहम साबित हो सकता है। फिलहाल सभी पक्षों से बातचीत जारी है।</p><p>यह एक डेमो लेख है। असली लेख एडमिन पैनल से प्रकाशित किए जाएंगे।</p>',
    (SELECT id FROM categories WHERE slug = 'bhopal'),
    (SELECT id FROM users WHERE email = 'aman@demo.local'),
    (SELECT id FROM media WHERE url = 'https://picsum.photos/seed/madhya-pradesh-2/1200/675'),
    'PUBLISHED', FALSE, FALSE, FALSE,
    now() - INTERVAL '93 minutes', 957);
INSERT INTO media (url, thumb_url, alt_text, credit, width, height) VALUES ('https://picsum.photos/seed/madhya-pradesh-3/1200/675', 'https://picsum.photos/seed/madhya-pradesh-3/300/169', 'उज्जैन में दीपोत्सव की तैयारियां तेज, लाखों दीयों से जगमगाएंगे घाट', 'डेमो तस्वीर', 1200, 675);
INSERT INTO articles (slug, title, summary, body, category_id, author_id, featured_image_id, status, is_live, is_breaking, is_featured, published_at, view_count) VALUES (
    'madhya-pradesh-3', 'उज्जैन में दीपोत्सव की तैयारियां तेज, लाखों दीयों से जगमगाएंगे घाट',
    'इस खबर से जुड़ी सभी अहम जानकारियां, अधिकारियों के बयान और आगे की स्थिति के बारे में यहां विस्तार से पढ़ें।',
    '<p>उज्जैन में दीपोत्सव की तैयारियां तेज, लाखों दीयों से जगमगाएंगे घाट। इस मामले में ताज़ा जानकारी सामने आई है और संबंधित विभाग ने कहा है कि स्थिति पर लगातार नज़र रखी जा रही है।</p><p>अधिकारियों के मुताबिक़ आने वाले दिनों में इससे जुड़े और अपडेट जारी किए जाएंगे। स्थानीय लोगों ने भी इस पर अपनी प्रतिक्रिया दी है।</p><p>जानकारों का मानना है कि यह फैसला लंबे समय में अहम साबित हो सकता है। फिलहाल सभी पक्षों से बातचीत जारी है।</p><p>यह एक डेमो लेख है। असली लेख एडमिन पैनल से प्रकाशित किए जाएंगे।</p>',
    (SELECT id FROM categories WHERE slug = 'indore'),
    (SELECT id FROM users WHERE email = 'sandeep@demo.local'),
    (SELECT id FROM media WHERE url = 'https://picsum.photos/seed/madhya-pradesh-3/1200/675'),
    'PUBLISHED', FALSE, FALSE, FALSE,
    now() - INTERVAL '163 minutes', 4347);
INSERT INTO media (url, thumb_url, alt_text, credit, width, height) VALUES ('https://picsum.photos/seed/madhya-pradesh-4/1200/675', 'https://picsum.photos/seed/madhya-pradesh-4/300/169', 'जबलपुर के किसान ने जैविक खेती से बदली गांव की तस्वीर', 'डेमो तस्वीर', 1200, 675);
INSERT INTO articles (slug, title, summary, body, category_id, author_id, featured_image_id, status, is_live, is_breaking, is_featured, published_at, view_count) VALUES (
    'madhya-pradesh-4', 'जबलपुर के किसान ने जैविक खेती से बदली गांव की तस्वीर',
    'इस खबर से जुड़ी सभी अहम जानकारियां, अधिकारियों के बयान और आगे की स्थिति के बारे में यहां विस्तार से पढ़ें।',
    '<p>जबलपुर के किसान ने जैविक खेती से बदली गांव की तस्वीर। इस मामले में ताज़ा जानकारी सामने आई है और संबंधित विभाग ने कहा है कि स्थिति पर लगातार नज़र रखी जा रही है।</p><p>अधिकारियों के मुताबिक़ आने वाले दिनों में इससे जुड़े और अपडेट जारी किए जाएंगे। स्थानीय लोगों ने भी इस पर अपनी प्रतिक्रिया दी है।</p><p>जानकारों का मानना है कि यह फैसला लंबे समय में अहम साबित हो सकता है। फिलहाल सभी पक्षों से बातचीत जारी है।</p><p>यह एक डेमो लेख है। असली लेख एडमिन पैनल से प्रकाशित किए जाएंगे।</p>',
    (SELECT id FROM categories WHERE slug = 'ujjain'),
    (SELECT id FROM users WHERE email = 'desk@demo.local'),
    (SELECT id FROM media WHERE url = 'https://picsum.photos/seed/madhya-pradesh-4/1200/675'),
    'PUBLISHED', FALSE, FALSE, FALSE,
    now() - INTERVAL '233 minutes', 647);
INSERT INTO media (url, thumb_url, alt_text, credit, width, height) VALUES ('https://picsum.photos/seed/madhya-pradesh-5/1200/675', 'https://picsum.photos/seed/madhya-pradesh-5/300/169', 'ग्वालियर में नए मेडिकल कॉलेज का शिलान्यास, 500 सीटें होंगी', 'डेमो तस्वीर', 1200, 675);
INSERT INTO articles (slug, title, summary, body, category_id, author_id, featured_image_id, status, is_live, is_breaking, is_featured, published_at, view_count) VALUES (
    'madhya-pradesh-5', 'ग्वालियर में नए मेडिकल कॉलेज का शिलान्यास, 500 सीटें होंगी',
    'इस खबर से जुड़ी सभी अहम जानकारियां, अधिकारियों के बयान और आगे की स्थिति के बारे में यहां विस्तार से पढ़ें।',
    '<p>ग्वालियर में नए मेडिकल कॉलेज का शिलान्यास, 500 सीटें होंगी। इस मामले में ताज़ा जानकारी सामने आई है और संबंधित विभाग ने कहा है कि स्थिति पर लगातार नज़र रखी जा रही है।</p><p>अधिकारियों के मुताबिक़ आने वाले दिनों में इससे जुड़े और अपडेट जारी किए जाएंगे। स्थानीय लोगों ने भी इस पर अपनी प्रतिक्रिया दी है।</p><p>जानकारों का मानना है कि यह फैसला लंबे समय में अहम साबित हो सकता है। फिलहाल सभी पक्षों से बातचीत जारी है।</p><p>यह एक डेमो लेख है। असली लेख एडमिन पैनल से प्रकाशित किए जाएंगे।</p>',
    (SELECT id FROM categories WHERE slug = 'madhya-pradesh'),
    (SELECT id FROM users WHERE email = 'riya@demo.local'),
    (SELECT id FROM media WHERE url = 'https://picsum.photos/seed/madhya-pradesh-5/1200/675'),
    'PUBLISHED', FALSE, FALSE, FALSE,
    now() - INTERVAL '303 minutes', 2812);

-- chhattisgarh
INSERT INTO media (url, thumb_url, alt_text, credit, width, height) VALUES ('https://picsum.photos/seed/chhattisgarh-1/1200/675', 'https://picsum.photos/seed/chhattisgarh-1/300/169', 'रायपुर में स्मार्ट सिटी के तहत 50 नई इलेक्ट्रिक बसें शुरू', 'डेमो तस्वीर', 1200, 675);
INSERT INTO articles (slug, title, summary, body, category_id, author_id, featured_image_id, status, is_live, is_breaking, is_featured, published_at, view_count) VALUES (
    'chhattisgarh-1', 'रायपुर में स्मार्ट सिटी के तहत 50 नई इलेक्ट्रिक बसें शुरू',
    'इस खबर से जुड़ी सभी अहम जानकारियां, अधिकारियों के बयान और आगे की स्थिति के बारे में यहां विस्तार से पढ़ें।',
    '<p>रायपुर में स्मार्ट सिटी के तहत 50 नई इलेक्ट्रिक बसें शुरू। इस मामले में ताज़ा जानकारी सामने आई है और संबंधित विभाग ने कहा है कि स्थिति पर लगातार नज़र रखी जा रही है।</p><p>अधिकारियों के मुताबिक़ आने वाले दिनों में इससे जुड़े और अपडेट जारी किए जाएंगे। स्थानीय लोगों ने भी इस पर अपनी प्रतिक्रिया दी है।</p><p>जानकारों का मानना है कि यह फैसला लंबे समय में अहम साबित हो सकता है। फिलहाल सभी पक्षों से बातचीत जारी है।</p><p>यह एक डेमो लेख है। असली लेख एडमिन पैनल से प्रकाशित किए जाएंगे।</p>',
    (SELECT id FROM categories WHERE slug = 'chhattisgarh'),
    (SELECT id FROM users WHERE email = 'aman@demo.local'),
    (SELECT id FROM media WHERE url = 'https://picsum.photos/seed/chhattisgarh-1/1200/675'),
    'PUBLISHED', FALSE, TRUE, FALSE,
    now() - INTERVAL '34 minutes', 1914);
INSERT INTO media (url, thumb_url, alt_text, credit, width, height) VALUES ('https://picsum.photos/seed/chhattisgarh-2/1200/675', 'https://picsum.photos/seed/chhattisgarh-2/300/169', 'बस्तर दशहरा देखने उमड़े पर्यटक, परंपराओं ने मोहा मन', 'डेमो तस्वीर', 1200, 675);
INSERT INTO articles (slug, title, summary, body, category_id, author_id, featured_image_id, status, is_live, is_breaking, is_featured, published_at, view_count) VALUES (
    'chhattisgarh-2', 'बस्तर दशहरा देखने उमड़े पर्यटक, परंपराओं ने मोहा मन',
    'इस खबर से जुड़ी सभी अहम जानकारियां, अधिकारियों के बयान और आगे की स्थिति के बारे में यहां विस्तार से पढ़ें।',
    '<p>बस्तर दशहरा देखने उमड़े पर्यटक, परंपराओं ने मोहा मन। इस मामले में ताज़ा जानकारी सामने आई है और संबंधित विभाग ने कहा है कि स्थिति पर लगातार नज़र रखी जा रही है।</p><p>अधिकारियों के मुताबिक़ आने वाले दिनों में इससे जुड़े और अपडेट जारी किए जाएंगे। स्थानीय लोगों ने भी इस पर अपनी प्रतिक्रिया दी है।</p><p>जानकारों का मानना है कि यह फैसला लंबे समय में अहम साबित हो सकता है। फिलहाल सभी पक्षों से बातचीत जारी है।</p><p>यह एक डेमो लेख है। असली लेख एडमिन पैनल से प्रकाशित किए जाएंगे।</p>',
    (SELECT id FROM categories WHERE slug = 'raipur'),
    (SELECT id FROM users WHERE email = 'sandeep@demo.local'),
    (SELECT id FROM media WHERE url = 'https://picsum.photos/seed/chhattisgarh-2/1200/675'),
    'PUBLISHED', FALSE, FALSE, FALSE,
    now() - INTERVAL '104 minutes', 994);
INSERT INTO media (url, thumb_url, alt_text, credit, width, height) VALUES ('https://picsum.photos/seed/chhattisgarh-3/1200/675', 'https://picsum.photos/seed/chhattisgarh-3/300/169', 'भर्ती प्रक्रिया पर बिलासपुर हाईकोर्ट का अहम फैसला', 'डेमो तस्वीर', 1200, 675);
INSERT INTO articles (slug, title, summary, body, category_id, author_id, featured_image_id, status, is_live, is_breaking, is_featured, published_at, view_count) VALUES (
    'chhattisgarh-3', 'भर्ती प्रक्रिया पर बिलासपुर हाईकोर्ट का अहम फैसला',
    'इस खबर से जुड़ी सभी अहम जानकारियां, अधिकारियों के बयान और आगे की स्थिति के बारे में यहां विस्तार से पढ़ें।',
    '<p>भर्ती प्रक्रिया पर बिलासपुर हाईकोर्ट का अहम फैसला। इस मामले में ताज़ा जानकारी सामने आई है और संबंधित विभाग ने कहा है कि स्थिति पर लगातार नज़र रखी जा रही है।</p><p>अधिकारियों के मुताबिक़ आने वाले दिनों में इससे जुड़े और अपडेट जारी किए जाएंगे। स्थानीय लोगों ने भी इस पर अपनी प्रतिक्रिया दी है।</p><p>जानकारों का मानना है कि यह फैसला लंबे समय में अहम साबित हो सकता है। फिलहाल सभी पक्षों से बातचीत जारी है।</p><p>यह एक डेमो लेख है। असली लेख एडमिन पैनल से प्रकाशित किए जाएंगे।</p>',
    (SELECT id FROM categories WHERE slug = 'chhattisgarh'),
    (SELECT id FROM users WHERE email = 'desk@demo.local'),
    (SELECT id FROM media WHERE url = 'https://picsum.photos/seed/chhattisgarh-3/1200/675'),
    'PUBLISHED', FALSE, FALSE, FALSE,
    now() - INTERVAL '174 minutes', 4384);
INSERT INTO media (url, thumb_url, alt_text, credit, width, height) VALUES ('https://picsum.photos/seed/chhattisgarh-4/1200/675', 'https://picsum.photos/seed/chhattisgarh-4/300/169', 'धान खरीदी एक नवंबर से, किसानों के लिए जारी हुए नए नियम', 'डेमो तस्वीर', 1200, 675);
INSERT INTO articles (slug, title, summary, body, category_id, author_id, featured_image_id, status, is_live, is_breaking, is_featured, published_at, view_count) VALUES (
    'chhattisgarh-4', 'धान खरीदी एक नवंबर से, किसानों के लिए जारी हुए नए नियम',
    'इस खबर से जुड़ी सभी अहम जानकारियां, अधिकारियों के बयान और आगे की स्थिति के बारे में यहां विस्तार से पढ़ें।',
    '<p>धान खरीदी एक नवंबर से, किसानों के लिए जारी हुए नए नियम। इस मामले में ताज़ा जानकारी सामने आई है और संबंधित विभाग ने कहा है कि स्थिति पर लगातार नज़र रखी जा रही है।</p><p>अधिकारियों के मुताबिक़ आने वाले दिनों में इससे जुड़े और अपडेट जारी किए जाएंगे। स्थानीय लोगों ने भी इस पर अपनी प्रतिक्रिया दी है।</p><p>जानकारों का मानना है कि यह फैसला लंबे समय में अहम साबित हो सकता है। फिलहाल सभी पक्षों से बातचीत जारी है।</p><p>यह एक डेमो लेख है। असली लेख एडमिन पैनल से प्रकाशित किए जाएंगे।</p>',
    (SELECT id FROM categories WHERE slug = 'chhattisgarh'),
    (SELECT id FROM users WHERE email = 'riya@demo.local'),
    (SELECT id FROM media WHERE url = 'https://picsum.photos/seed/chhattisgarh-4/1200/675'),
    'PUBLISHED', FALSE, FALSE, FALSE,
    now() - INTERVAL '244 minutes', 684);
INSERT INTO media (url, thumb_url, alt_text, credit, width, height) VALUES ('https://picsum.photos/seed/chhattisgarh-5/1200/675', 'https://picsum.photos/seed/chhattisgarh-5/300/169', 'दुर्ग-भिलाई में ट्रैफिक सुधार के लिए बनेगा नया फ्लाईओवर', 'डेमो तस्वीर', 1200, 675);
INSERT INTO articles (slug, title, summary, body, category_id, author_id, featured_image_id, status, is_live, is_breaking, is_featured, published_at, view_count) VALUES (
    'chhattisgarh-5', 'दुर्ग-भिलाई में ट्रैफिक सुधार के लिए बनेगा नया फ्लाईओवर',
    'इस खबर से जुड़ी सभी अहम जानकारियां, अधिकारियों के बयान और आगे की स्थिति के बारे में यहां विस्तार से पढ़ें।',
    '<p>दुर्ग-भिलाई में ट्रैफिक सुधार के लिए बनेगा नया फ्लाईओवर। इस मामले में ताज़ा जानकारी सामने आई है और संबंधित विभाग ने कहा है कि स्थिति पर लगातार नज़र रखी जा रही है।</p><p>अधिकारियों के मुताबिक़ आने वाले दिनों में इससे जुड़े और अपडेट जारी किए जाएंगे। स्थानीय लोगों ने भी इस पर अपनी प्रतिक्रिया दी है।</p><p>जानकारों का मानना है कि यह फैसला लंबे समय में अहम साबित हो सकता है। फिलहाल सभी पक्षों से बातचीत जारी है।</p><p>यह एक डेमो लेख है। असली लेख एडमिन पैनल से प्रकाशित किए जाएंगे।</p>',
    (SELECT id FROM categories WHERE slug = 'chhattisgarh'),
    (SELECT id FROM users WHERE email = 'aman@demo.local'),
    (SELECT id FROM media WHERE url = 'https://picsum.photos/seed/chhattisgarh-5/1200/675'),
    'PUBLISHED', FALSE, FALSE, FALSE,
    now() - INTERVAL '314 minutes', 2849);

-- uttar-pradesh
INSERT INTO media (url, thumb_url, alt_text, credit, width, height) VALUES ('https://picsum.photos/seed/uttar-pradesh-1/1200/675', 'https://picsum.photos/seed/uttar-pradesh-1/300/169', 'लखनऊ मेट्रो के दूसरे चरण को मंजूरी, नए रूट पर जल्द शुरू होगा काम', 'डेमो तस्वीर', 1200, 675);
INSERT INTO articles (slug, title, summary, body, category_id, author_id, featured_image_id, status, is_live, is_breaking, is_featured, published_at, view_count) VALUES (
    'uttar-pradesh-1', 'लखनऊ मेट्रो के दूसरे चरण को मंजूरी, नए रूट पर जल्द शुरू होगा काम',
    'इस खबर से जुड़ी सभी अहम जानकारियां, अधिकारियों के बयान और आगे की स्थिति के बारे में यहां विस्तार से पढ़ें।',
    '<p>लखनऊ मेट्रो के दूसरे चरण को मंजूरी, नए रूट पर जल्द शुरू होगा काम। इस मामले में ताज़ा जानकारी सामने आई है और संबंधित विभाग ने कहा है कि स्थिति पर लगातार नज़र रखी जा रही है।</p><p>अधिकारियों के मुताबिक़ आने वाले दिनों में इससे जुड़े और अपडेट जारी किए जाएंगे। स्थानीय लोगों ने भी इस पर अपनी प्रतिक्रिया दी है।</p><p>जानकारों का मानना है कि यह फैसला लंबे समय में अहम साबित हो सकता है। फिलहाल सभी पक्षों से बातचीत जारी है।</p><p>यह एक डेमो लेख है। असली लेख एडमिन पैनल से प्रकाशित किए जाएंगे।</p>',
    (SELECT id FROM categories WHERE slug = 'uttar-pradesh'),
    (SELECT id FROM users WHERE email = 'sandeep@demo.local'),
    (SELECT id FROM media WHERE url = 'https://picsum.photos/seed/uttar-pradesh-1/1200/675'),
    'PUBLISHED', FALSE, FALSE, FALSE,
    now() - INTERVAL '45 minutes', 1951);
INSERT INTO media (url, thumb_url, alt_text, credit, width, height) VALUES ('https://picsum.photos/seed/uttar-pradesh-2/1200/675', 'https://picsum.photos/seed/uttar-pradesh-2/300/169', 'अयोध्या में दीपोत्सव के लिए सुरक्षा के कड़े इंतजाम', 'डेमो तस्वीर', 1200, 675);
INSERT INTO articles (slug, title, summary, body, category_id, author_id, featured_image_id, status, is_live, is_breaking, is_featured, published_at, view_count) VALUES (
    'uttar-pradesh-2', 'अयोध्या में दीपोत्सव के लिए सुरक्षा के कड़े इंतजाम',
    'इस खबर से जुड़ी सभी अहम जानकारियां, अधिकारियों के बयान और आगे की स्थिति के बारे में यहां विस्तार से पढ़ें।',
    '<p>अयोध्या में दीपोत्सव के लिए सुरक्षा के कड़े इंतजाम। इस मामले में ताज़ा जानकारी सामने आई है और संबंधित विभाग ने कहा है कि स्थिति पर लगातार नज़र रखी जा रही है।</p><p>अधिकारियों के मुताबिक़ आने वाले दिनों में इससे जुड़े और अपडेट जारी किए जाएंगे। स्थानीय लोगों ने भी इस पर अपनी प्रतिक्रिया दी है।</p><p>जानकारों का मानना है कि यह फैसला लंबे समय में अहम साबित हो सकता है। फिलहाल सभी पक्षों से बातचीत जारी है।</p><p>यह एक डेमो लेख है। असली लेख एडमिन पैनल से प्रकाशित किए जाएंगे।</p>',
    (SELECT id FROM categories WHERE slug = 'uttar-pradesh'),
    (SELECT id FROM users WHERE email = 'desk@demo.local'),
    (SELECT id FROM media WHERE url = 'https://picsum.photos/seed/uttar-pradesh-2/1200/675'),
    'PUBLISHED', FALSE, FALSE, FALSE,
    now() - INTERVAL '115 minutes', 1031);
INSERT INTO media (url, thumb_url, alt_text, credit, width, height) VALUES ('https://picsum.photos/seed/uttar-pradesh-3/1200/675', 'https://picsum.photos/seed/uttar-pradesh-3/300/169', 'वाराणसी के घाटों पर गंगा आरती का समय बदला', 'डेमो तस्वीर', 1200, 675);
INSERT INTO articles (slug, title, summary, body, category_id, author_id, featured_image_id, status, is_live, is_breaking, is_featured, published_at, view_count) VALUES (
    'uttar-pradesh-3', 'वाराणसी के घाटों पर गंगा आरती का समय बदला',
    'इस खबर से जुड़ी सभी अहम जानकारियां, अधिकारियों के बयान और आगे की स्थिति के बारे में यहां विस्तार से पढ़ें।',
    '<p>वाराणसी के घाटों पर गंगा आरती का समय बदला। इस मामले में ताज़ा जानकारी सामने आई है और संबंधित विभाग ने कहा है कि स्थिति पर लगातार नज़र रखी जा रही है।</p><p>अधिकारियों के मुताबिक़ आने वाले दिनों में इससे जुड़े और अपडेट जारी किए जाएंगे। स्थानीय लोगों ने भी इस पर अपनी प्रतिक्रिया दी है।</p><p>जानकारों का मानना है कि यह फैसला लंबे समय में अहम साबित हो सकता है। फिलहाल सभी पक्षों से बातचीत जारी है।</p><p>यह एक डेमो लेख है। असली लेख एडमिन पैनल से प्रकाशित किए जाएंगे।</p>',
    (SELECT id FROM categories WHERE slug = 'uttar-pradesh'),
    (SELECT id FROM users WHERE email = 'riya@demo.local'),
    (SELECT id FROM media WHERE url = 'https://picsum.photos/seed/uttar-pradesh-3/1200/675'),
    'PUBLISHED', FALSE, FALSE, FALSE,
    now() - INTERVAL '185 minutes', 4421);
INSERT INTO media (url, thumb_url, alt_text, credit, width, height) VALUES ('https://picsum.photos/seed/uttar-pradesh-4/1200/675', 'https://picsum.photos/seed/uttar-pradesh-4/300/169', 'नोएडा में आईटी कंपनियों के लिए नया हब, हजारों नौकरियों की उम्मीद', 'डेमो तस्वीर', 1200, 675);
INSERT INTO articles (slug, title, summary, body, category_id, author_id, featured_image_id, status, is_live, is_breaking, is_featured, published_at, view_count) VALUES (
    'uttar-pradesh-4', 'नोएडा में आईटी कंपनियों के लिए नया हब, हजारों नौकरियों की उम्मीद',
    'इस खबर से जुड़ी सभी अहम जानकारियां, अधिकारियों के बयान और आगे की स्थिति के बारे में यहां विस्तार से पढ़ें।',
    '<p>नोएडा में आईटी कंपनियों के लिए नया हब, हजारों नौकरियों की उम्मीद। इस मामले में ताज़ा जानकारी सामने आई है और संबंधित विभाग ने कहा है कि स्थिति पर लगातार नज़र रखी जा रही है।</p><p>अधिकारियों के मुताबिक़ आने वाले दिनों में इससे जुड़े और अपडेट जारी किए जाएंगे। स्थानीय लोगों ने भी इस पर अपनी प्रतिक्रिया दी है।</p><p>जानकारों का मानना है कि यह फैसला लंबे समय में अहम साबित हो सकता है। फिलहाल सभी पक्षों से बातचीत जारी है।</p><p>यह एक डेमो लेख है। असली लेख एडमिन पैनल से प्रकाशित किए जाएंगे।</p>',
    (SELECT id FROM categories WHERE slug = 'uttar-pradesh'),
    (SELECT id FROM users WHERE email = 'aman@demo.local'),
    (SELECT id FROM media WHERE url = 'https://picsum.photos/seed/uttar-pradesh-4/1200/675'),
    'PUBLISHED', FALSE, FALSE, FALSE,
    now() - INTERVAL '255 minutes', 721);
INSERT INTO media (url, thumb_url, alt_text, credit, width, height) VALUES ('https://picsum.photos/seed/uttar-pradesh-5/1200/675', 'https://picsum.photos/seed/uttar-pradesh-5/300/169', 'प्रयागराज में मेले की तैयारियों को लेकर समीक्षा बैठक', 'डेमो तस्वीर', 1200, 675);
INSERT INTO articles (slug, title, summary, body, category_id, author_id, featured_image_id, status, is_live, is_breaking, is_featured, published_at, view_count) VALUES (
    'uttar-pradesh-5', 'प्रयागराज में मेले की तैयारियों को लेकर समीक्षा बैठक',
    'इस खबर से जुड़ी सभी अहम जानकारियां, अधिकारियों के बयान और आगे की स्थिति के बारे में यहां विस्तार से पढ़ें।',
    '<p>प्रयागराज में मेले की तैयारियों को लेकर समीक्षा बैठक। इस मामले में ताज़ा जानकारी सामने आई है और संबंधित विभाग ने कहा है कि स्थिति पर लगातार नज़र रखी जा रही है।</p><p>अधिकारियों के मुताबिक़ आने वाले दिनों में इससे जुड़े और अपडेट जारी किए जाएंगे। स्थानीय लोगों ने भी इस पर अपनी प्रतिक्रिया दी है।</p><p>जानकारों का मानना है कि यह फैसला लंबे समय में अहम साबित हो सकता है। फिलहाल सभी पक्षों से बातचीत जारी है।</p><p>यह एक डेमो लेख है। असली लेख एडमिन पैनल से प्रकाशित किए जाएंगे।</p>',
    (SELECT id FROM categories WHERE slug = 'uttar-pradesh'),
    (SELECT id FROM users WHERE email = 'sandeep@demo.local'),
    (SELECT id FROM media WHERE url = 'https://picsum.photos/seed/uttar-pradesh-5/1200/675'),
    'PUBLISHED', FALSE, FALSE, FALSE,
    now() - INTERVAL '325 minutes', 2886);

-- sports
INSERT INTO media (url, thumb_url, alt_text, credit, width, height) VALUES ('https://picsum.photos/seed/sports-1/1200/675', 'https://picsum.photos/seed/sports-1/300/169', 'आखिरी ओवर के रोमांच में टीम इंडिया ने दर्ज की जीत', 'डेमो तस्वीर', 1200, 675);
INSERT INTO articles (slug, title, summary, body, category_id, author_id, featured_image_id, status, is_live, is_breaking, is_featured, published_at, view_count) VALUES (
    'sports-1', 'आखिरी ओवर के रोमांच में टीम इंडिया ने दर्ज की जीत',
    'इस खबर से जुड़ी सभी अहम जानकारियां, अधिकारियों के बयान और आगे की स्थिति के बारे में यहां विस्तार से पढ़ें।',
    '<p>आखिरी ओवर के रोमांच में टीम इंडिया ने दर्ज की जीत। इस मामले में ताज़ा जानकारी सामने आई है और संबंधित विभाग ने कहा है कि स्थिति पर लगातार नज़र रखी जा रही है।</p><p>अधिकारियों के मुताबिक़ आने वाले दिनों में इससे जुड़े और अपडेट जारी किए जाएंगे। स्थानीय लोगों ने भी इस पर अपनी प्रतिक्रिया दी है।</p><p>जानकारों का मानना है कि यह फैसला लंबे समय में अहम साबित हो सकता है। फिलहाल सभी पक्षों से बातचीत जारी है।</p><p>यह एक डेमो लेख है। असली लेख एडमिन पैनल से प्रकाशित किए जाएंगे।</p>',
    (SELECT id FROM categories WHERE slug = 'sports'),
    (SELECT id FROM users WHERE email = 'desk@demo.local'),
    (SELECT id FROM media WHERE url = 'https://picsum.photos/seed/sports-1/1200/675'),
    'PUBLISHED', FALSE, TRUE, FALSE,
    now() - INTERVAL '56 minutes', 1988);
INSERT INTO media (url, thumb_url, alt_text, credit, width, height) VALUES ('https://picsum.photos/seed/sports-2/1200/675', 'https://picsum.photos/seed/sports-2/300/169', 'युवा बल्लेबाज ने डेब्यू मैच में जड़ा शानदार शतक', 'डेमो तस्वीर', 1200, 675);
INSERT INTO articles (slug, title, summary, body, category_id, author_id, featured_image_id, status, is_live, is_breaking, is_featured, published_at, view_count) VALUES (
    'sports-2', 'युवा बल्लेबाज ने डेब्यू मैच में जड़ा शानदार शतक',
    'इस खबर से जुड़ी सभी अहम जानकारियां, अधिकारियों के बयान और आगे की स्थिति के बारे में यहां विस्तार से पढ़ें।',
    '<p>युवा बल्लेबाज ने डेब्यू मैच में जड़ा शानदार शतक। इस मामले में ताज़ा जानकारी सामने आई है और संबंधित विभाग ने कहा है कि स्थिति पर लगातार नज़र रखी जा रही है।</p><p>अधिकारियों के मुताबिक़ आने वाले दिनों में इससे जुड़े और अपडेट जारी किए जाएंगे। स्थानीय लोगों ने भी इस पर अपनी प्रतिक्रिया दी है।</p><p>जानकारों का मानना है कि यह फैसला लंबे समय में अहम साबित हो सकता है। फिलहाल सभी पक्षों से बातचीत जारी है।</p><p>यह एक डेमो लेख है। असली लेख एडमिन पैनल से प्रकाशित किए जाएंगे।</p>',
    (SELECT id FROM categories WHERE slug = 'sports'),
    (SELECT id FROM users WHERE email = 'riya@demo.local'),
    (SELECT id FROM media WHERE url = 'https://picsum.photos/seed/sports-2/1200/675'),
    'PUBLISHED', FALSE, FALSE, FALSE,
    now() - INTERVAL '126 minutes', 1068);
INSERT INTO media (url, thumb_url, alt_text, credit, width, height) VALUES ('https://picsum.photos/seed/sports-3/1200/675', 'https://picsum.photos/seed/sports-3/300/169', 'हॉकी: भारतीय महिला टीम एशियन चैंपियनशिप के फाइनल में', 'डेमो तस्वीर', 1200, 675);
INSERT INTO articles (slug, title, summary, body, category_id, author_id, featured_image_id, status, is_live, is_breaking, is_featured, published_at, view_count) VALUES (
    'sports-3', 'हॉकी: भारतीय महिला टीम एशियन चैंपियनशिप के फाइनल में',
    'इस खबर से जुड़ी सभी अहम जानकारियां, अधिकारियों के बयान और आगे की स्थिति के बारे में यहां विस्तार से पढ़ें।',
    '<p>हॉकी: भारतीय महिला टीम एशियन चैंपियनशिप के फाइनल में। इस मामले में ताज़ा जानकारी सामने आई है और संबंधित विभाग ने कहा है कि स्थिति पर लगातार नज़र रखी जा रही है।</p><p>अधिकारियों के मुताबिक़ आने वाले दिनों में इससे जुड़े और अपडेट जारी किए जाएंगे। स्थानीय लोगों ने भी इस पर अपनी प्रतिक्रिया दी है।</p><p>जानकारों का मानना है कि यह फैसला लंबे समय में अहम साबित हो सकता है। फिलहाल सभी पक्षों से बातचीत जारी है।</p><p>यह एक डेमो लेख है। असली लेख एडमिन पैनल से प्रकाशित किए जाएंगे।</p>',
    (SELECT id FROM categories WHERE slug = 'sports'),
    (SELECT id FROM users WHERE email = 'aman@demo.local'),
    (SELECT id FROM media WHERE url = 'https://picsum.photos/seed/sports-3/1200/675'),
    'PUBLISHED', FALSE, FALSE, FALSE,
    now() - INTERVAL '196 minutes', 4458);
INSERT INTO media (url, thumb_url, alt_text, credit, width, height) VALUES ('https://picsum.photos/seed/sports-4/1200/675', 'https://picsum.photos/seed/sports-4/300/169', 'पैरा एथलीट ने जीता कांस्य पदक, प्रदेश में खुशी की लहर', 'डेमो तस्वीर', 1200, 675);
INSERT INTO articles (slug, title, summary, body, category_id, author_id, featured_image_id, status, is_live, is_breaking, is_featured, published_at, view_count) VALUES (
    'sports-4', 'पैरा एथलीट ने जीता कांस्य पदक, प्रदेश में खुशी की लहर',
    'इस खबर से जुड़ी सभी अहम जानकारियां, अधिकारियों के बयान और आगे की स्थिति के बारे में यहां विस्तार से पढ़ें।',
    '<p>पैरा एथलीट ने जीता कांस्य पदक, प्रदेश में खुशी की लहर। इस मामले में ताज़ा जानकारी सामने आई है और संबंधित विभाग ने कहा है कि स्थिति पर लगातार नज़र रखी जा रही है।</p><p>अधिकारियों के मुताबिक़ आने वाले दिनों में इससे जुड़े और अपडेट जारी किए जाएंगे। स्थानीय लोगों ने भी इस पर अपनी प्रतिक्रिया दी है।</p><p>जानकारों का मानना है कि यह फैसला लंबे समय में अहम साबित हो सकता है। फिलहाल सभी पक्षों से बातचीत जारी है।</p><p>यह एक डेमो लेख है। असली लेख एडमिन पैनल से प्रकाशित किए जाएंगे।</p>',
    (SELECT id FROM categories WHERE slug = 'sports'),
    (SELECT id FROM users WHERE email = 'sandeep@demo.local'),
    (SELECT id FROM media WHERE url = 'https://picsum.photos/seed/sports-4/1200/675'),
    'PUBLISHED', FALSE, FALSE, FALSE,
    now() - INTERVAL '266 minutes', 758);
INSERT INTO media (url, thumb_url, alt_text, credit, width, height) VALUES ('https://picsum.photos/seed/sports-5/1200/675', 'https://picsum.photos/seed/sports-5/300/169', 'नीलामी से पहले फ्रेंचाइजियों ने जारी की रिटेंशन लिस्ट', 'डेमो तस्वीर', 1200, 675);
INSERT INTO articles (slug, title, summary, body, category_id, author_id, featured_image_id, status, is_live, is_breaking, is_featured, published_at, view_count) VALUES (
    'sports-5', 'नीलामी से पहले फ्रेंचाइजियों ने जारी की रिटेंशन लिस्ट',
    'इस खबर से जुड़ी सभी अहम जानकारियां, अधिकारियों के बयान और आगे की स्थिति के बारे में यहां विस्तार से पढ़ें।',
    '<p>नीलामी से पहले फ्रेंचाइजियों ने जारी की रिटेंशन लिस्ट। इस मामले में ताज़ा जानकारी सामने आई है और संबंधित विभाग ने कहा है कि स्थिति पर लगातार नज़र रखी जा रही है।</p><p>अधिकारियों के मुताबिक़ आने वाले दिनों में इससे जुड़े और अपडेट जारी किए जाएंगे। स्थानीय लोगों ने भी इस पर अपनी प्रतिक्रिया दी है।</p><p>जानकारों का मानना है कि यह फैसला लंबे समय में अहम साबित हो सकता है। फिलहाल सभी पक्षों से बातचीत जारी है।</p><p>यह एक डेमो लेख है। असली लेख एडमिन पैनल से प्रकाशित किए जाएंगे।</p>',
    (SELECT id FROM categories WHERE slug = 'sports'),
    (SELECT id FROM users WHERE email = 'desk@demo.local'),
    (SELECT id FROM media WHERE url = 'https://picsum.photos/seed/sports-5/1200/675'),
    'PUBLISHED', FALSE, FALSE, FALSE,
    now() - INTERVAL '336 minutes', 2923);

-- entertainment
INSERT INTO media (url, thumb_url, alt_text, credit, width, height) VALUES ('https://picsum.photos/seed/entertainment-1/1200/675', 'https://picsum.photos/seed/entertainment-1/300/169', 'बड़े बजट की पौराणिक फिल्म का ट्रेलर रिलीज, 24 घंटे में करोड़ों व्यूज', 'डेमो तस्वीर', 1200, 675);
INSERT INTO articles (slug, title, summary, body, category_id, author_id, featured_image_id, status, is_live, is_breaking, is_featured, published_at, view_count) VALUES (
    'entertainment-1', 'बड़े बजट की पौराणिक फिल्म का ट्रेलर रिलीज, 24 घंटे में करोड़ों व्यूज',
    'इस खबर से जुड़ी सभी अहम जानकारियां, अधिकारियों के बयान और आगे की स्थिति के बारे में यहां विस्तार से पढ़ें।',
    '<p>बड़े बजट की पौराणिक फिल्म का ट्रेलर रिलीज, 24 घंटे में करोड़ों व्यूज। इस मामले में ताज़ा जानकारी सामने आई है और संबंधित विभाग ने कहा है कि स्थिति पर लगातार नज़र रखी जा रही है।</p><p>अधिकारियों के मुताबिक़ आने वाले दिनों में इससे जुड़े और अपडेट जारी किए जाएंगे। स्थानीय लोगों ने भी इस पर अपनी प्रतिक्रिया दी है।</p><p>जानकारों का मानना है कि यह फैसला लंबे समय में अहम साबित हो सकता है। फिलहाल सभी पक्षों से बातचीत जारी है।</p><p>यह एक डेमो लेख है। असली लेख एडमिन पैनल से प्रकाशित किए जाएंगे।</p>',
    (SELECT id FROM categories WHERE slug = 'entertainment'),
    (SELECT id FROM users WHERE email = 'riya@demo.local'),
    (SELECT id FROM media WHERE url = 'https://picsum.photos/seed/entertainment-1/1200/675'),
    'PUBLISHED', FALSE, FALSE, FALSE,
    now() - INTERVAL '67 minutes', 2025);
INSERT INTO media (url, thumb_url, alt_text, credit, width, height) VALUES ('https://picsum.photos/seed/entertainment-2/1200/675', 'https://picsum.photos/seed/entertainment-2/300/169', 'दिवाली पर सिनेमाघरों में होगी तीन बड़ी फिल्मों की टक्कर', 'डेमो तस्वीर', 1200, 675);
INSERT INTO articles (slug, title, summary, body, category_id, author_id, featured_image_id, status, is_live, is_breaking, is_featured, published_at, view_count) VALUES (
    'entertainment-2', 'दिवाली पर सिनेमाघरों में होगी तीन बड़ी फिल्मों की टक्कर',
    'इस खबर से जुड़ी सभी अहम जानकारियां, अधिकारियों के बयान और आगे की स्थिति के बारे में यहां विस्तार से पढ़ें।',
    '<p>दिवाली पर सिनेमाघरों में होगी तीन बड़ी फिल्मों की टक्कर। इस मामले में ताज़ा जानकारी सामने आई है और संबंधित विभाग ने कहा है कि स्थिति पर लगातार नज़र रखी जा रही है।</p><p>अधिकारियों के मुताबिक़ आने वाले दिनों में इससे जुड़े और अपडेट जारी किए जाएंगे। स्थानीय लोगों ने भी इस पर अपनी प्रतिक्रिया दी है।</p><p>जानकारों का मानना है कि यह फैसला लंबे समय में अहम साबित हो सकता है। फिलहाल सभी पक्षों से बातचीत जारी है।</p><p>यह एक डेमो लेख है। असली लेख एडमिन पैनल से प्रकाशित किए जाएंगे।</p>',
    (SELECT id FROM categories WHERE slug = 'entertainment'),
    (SELECT id FROM users WHERE email = 'aman@demo.local'),
    (SELECT id FROM media WHERE url = 'https://picsum.photos/seed/entertainment-2/1200/675'),
    'PUBLISHED', FALSE, FALSE, FALSE,
    now() - INTERVAL '137 minutes', 1105);
INSERT INTO media (url, thumb_url, alt_text, credit, width, height) VALUES ('https://picsum.photos/seed/entertainment-3/1200/675', 'https://picsum.photos/seed/entertainment-3/300/169', 'लोकप्रिय टीवी शो का फिनाले, मेकर्स ने दिया नए सीजन का संकेत', 'डेमो तस्वीर', 1200, 675);
INSERT INTO articles (slug, title, summary, body, category_id, author_id, featured_image_id, status, is_live, is_breaking, is_featured, published_at, view_count) VALUES (
    'entertainment-3', 'लोकप्रिय टीवी शो का फिनाले, मेकर्स ने दिया नए सीजन का संकेत',
    'इस खबर से जुड़ी सभी अहम जानकारियां, अधिकारियों के बयान और आगे की स्थिति के बारे में यहां विस्तार से पढ़ें।',
    '<p>लोकप्रिय टीवी शो का फिनाले, मेकर्स ने दिया नए सीजन का संकेत। इस मामले में ताज़ा जानकारी सामने आई है और संबंधित विभाग ने कहा है कि स्थिति पर लगातार नज़र रखी जा रही है।</p><p>अधिकारियों के मुताबिक़ आने वाले दिनों में इससे जुड़े और अपडेट जारी किए जाएंगे। स्थानीय लोगों ने भी इस पर अपनी प्रतिक्रिया दी है।</p><p>जानकारों का मानना है कि यह फैसला लंबे समय में अहम साबित हो सकता है। फिलहाल सभी पक्षों से बातचीत जारी है।</p><p>यह एक डेमो लेख है। असली लेख एडमिन पैनल से प्रकाशित किए जाएंगे।</p>',
    (SELECT id FROM categories WHERE slug = 'entertainment'),
    (SELECT id FROM users WHERE email = 'sandeep@demo.local'),
    (SELECT id FROM media WHERE url = 'https://picsum.photos/seed/entertainment-3/1200/675'),
    'PUBLISHED', FALSE, FALSE, FALSE,
    now() - INTERVAL '207 minutes', 4495);
INSERT INTO media (url, thumb_url, alt_text, credit, width, height) VALUES ('https://picsum.photos/seed/entertainment-4/1200/675', 'https://picsum.photos/seed/entertainment-4/300/169', 'ओटीटी पर इस हफ्ते रिलीज होंगी ये 7 वेब सीरीज', 'डेमो तस्वीर', 1200, 675);
INSERT INTO articles (slug, title, summary, body, category_id, author_id, featured_image_id, status, is_live, is_breaking, is_featured, published_at, view_count) VALUES (
    'entertainment-4', 'ओटीटी पर इस हफ्ते रिलीज होंगी ये 7 वेब सीरीज',
    'इस खबर से जुड़ी सभी अहम जानकारियां, अधिकारियों के बयान और आगे की स्थिति के बारे में यहां विस्तार से पढ़ें।',
    '<p>ओटीटी पर इस हफ्ते रिलीज होंगी ये 7 वेब सीरीज। इस मामले में ताज़ा जानकारी सामने आई है और संबंधित विभाग ने कहा है कि स्थिति पर लगातार नज़र रखी जा रही है।</p><p>अधिकारियों के मुताबिक़ आने वाले दिनों में इससे जुड़े और अपडेट जारी किए जाएंगे। स्थानीय लोगों ने भी इस पर अपनी प्रतिक्रिया दी है।</p><p>जानकारों का मानना है कि यह फैसला लंबे समय में अहम साबित हो सकता है। फिलहाल सभी पक्षों से बातचीत जारी है।</p><p>यह एक डेमो लेख है। असली लेख एडमिन पैनल से प्रकाशित किए जाएंगे।</p>',
    (SELECT id FROM categories WHERE slug = 'entertainment'),
    (SELECT id FROM users WHERE email = 'desk@demo.local'),
    (SELECT id FROM media WHERE url = 'https://picsum.photos/seed/entertainment-4/1200/675'),
    'PUBLISHED', FALSE, FALSE, FALSE,
    now() - INTERVAL '277 minutes', 795);
INSERT INTO media (url, thumb_url, alt_text, credit, width, height) VALUES ('https://picsum.photos/seed/entertainment-5/1200/675', 'https://picsum.photos/seed/entertainment-5/300/169', 'मशहूर गायक के कॉन्सर्ट के टिकट मिनटों में बिके', 'डेमो तस्वीर', 1200, 675);
INSERT INTO articles (slug, title, summary, body, category_id, author_id, featured_image_id, status, is_live, is_breaking, is_featured, published_at, view_count) VALUES (
    'entertainment-5', 'मशहूर गायक के कॉन्सर्ट के टिकट मिनटों में बिके',
    'इस खबर से जुड़ी सभी अहम जानकारियां, अधिकारियों के बयान और आगे की स्थिति के बारे में यहां विस्तार से पढ़ें।',
    '<p>मशहूर गायक के कॉन्सर्ट के टिकट मिनटों में बिके। इस मामले में ताज़ा जानकारी सामने आई है और संबंधित विभाग ने कहा है कि स्थिति पर लगातार नज़र रखी जा रही है।</p><p>अधिकारियों के मुताबिक़ आने वाले दिनों में इससे जुड़े और अपडेट जारी किए जाएंगे। स्थानीय लोगों ने भी इस पर अपनी प्रतिक्रिया दी है।</p><p>जानकारों का मानना है कि यह फैसला लंबे समय में अहम साबित हो सकता है। फिलहाल सभी पक्षों से बातचीत जारी है।</p><p>यह एक डेमो लेख है। असली लेख एडमिन पैनल से प्रकाशित किए जाएंगे।</p>',
    (SELECT id FROM categories WHERE slug = 'entertainment'),
    (SELECT id FROM users WHERE email = 'riya@demo.local'),
    (SELECT id FROM media WHERE url = 'https://picsum.photos/seed/entertainment-5/1200/675'),
    'PUBLISHED', FALSE, FALSE, FALSE,
    now() - INTERVAL '347 minutes', 2960);

-- world
INSERT INTO media (url, thumb_url, alt_text, credit, width, height) VALUES ('https://picsum.photos/seed/world-1/1200/675', 'https://picsum.photos/seed/world-1/300/169', 'जलवायु सम्मेलन में 100 से ज्यादा देशों ने नए समझौते पर किए हस्ताक्षर', 'डेमो तस्वीर', 1200, 675);
INSERT INTO articles (slug, title, summary, body, category_id, author_id, featured_image_id, status, is_live, is_breaking, is_featured, published_at, view_count) VALUES (
    'world-1', 'जलवायु सम्मेलन में 100 से ज्यादा देशों ने नए समझौते पर किए हस्ताक्षर',
    'इस खबर से जुड़ी सभी अहम जानकारियां, अधिकारियों के बयान और आगे की स्थिति के बारे में यहां विस्तार से पढ़ें।',
    '<p>जलवायु सम्मेलन में 100 से ज्यादा देशों ने नए समझौते पर किए हस्ताक्षर। इस मामले में ताज़ा जानकारी सामने आई है और संबंधित विभाग ने कहा है कि स्थिति पर लगातार नज़र रखी जा रही है।</p><p>अधिकारियों के मुताबिक़ आने वाले दिनों में इससे जुड़े और अपडेट जारी किए जाएंगे। स्थानीय लोगों ने भी इस पर अपनी प्रतिक्रिया दी है।</p><p>जानकारों का मानना है कि यह फैसला लंबे समय में अहम साबित हो सकता है। फिलहाल सभी पक्षों से बातचीत जारी है।</p><p>यह एक डेमो लेख है। असली लेख एडमिन पैनल से प्रकाशित किए जाएंगे।</p>',
    (SELECT id FROM categories WHERE slug = 'world'),
    (SELECT id FROM users WHERE email = 'aman@demo.local'),
    (SELECT id FROM media WHERE url = 'https://picsum.photos/seed/world-1/1200/675'),
    'PUBLISHED', FALSE, TRUE, FALSE,
    now() - INTERVAL '78 minutes', 2062);
INSERT INTO media (url, thumb_url, alt_text, credit, width, height) VALUES ('https://picsum.photos/seed/world-2/1200/675', 'https://picsum.photos/seed/world-2/300/169', 'यूरोप में महंगाई के खिलाफ सड़कों पर उतरे लोग', 'डेमो तस्वीर', 1200, 675);
INSERT INTO articles (slug, title, summary, body, category_id, author_id, featured_image_id, status, is_live, is_breaking, is_featured, published_at, view_count) VALUES (
    'world-2', 'यूरोप में महंगाई के खिलाफ सड़कों पर उतरे लोग',
    'इस खबर से जुड़ी सभी अहम जानकारियां, अधिकारियों के बयान और आगे की स्थिति के बारे में यहां विस्तार से पढ़ें।',
    '<p>यूरोप में महंगाई के खिलाफ सड़कों पर उतरे लोग। इस मामले में ताज़ा जानकारी सामने आई है और संबंधित विभाग ने कहा है कि स्थिति पर लगातार नज़र रखी जा रही है।</p><p>अधिकारियों के मुताबिक़ आने वाले दिनों में इससे जुड़े और अपडेट जारी किए जाएंगे। स्थानीय लोगों ने भी इस पर अपनी प्रतिक्रिया दी है।</p><p>जानकारों का मानना है कि यह फैसला लंबे समय में अहम साबित हो सकता है। फिलहाल सभी पक्षों से बातचीत जारी है।</p><p>यह एक डेमो लेख है। असली लेख एडमिन पैनल से प्रकाशित किए जाएंगे।</p>',
    (SELECT id FROM categories WHERE slug = 'world'),
    (SELECT id FROM users WHERE email = 'sandeep@demo.local'),
    (SELECT id FROM media WHERE url = 'https://picsum.photos/seed/world-2/1200/675'),
    'PUBLISHED', FALSE, FALSE, FALSE,
    now() - INTERVAL '148 minutes', 1142);
INSERT INTO media (url, thumb_url, alt_text, credit, width, height) VALUES ('https://picsum.photos/seed/world-3/1200/675', 'https://picsum.photos/seed/world-3/300/169', 'अंतरिक्ष एजेंसी ने चांद के लिए नया मिशन किया लॉन्च', 'डेमो तस्वीर', 1200, 675);
INSERT INTO articles (slug, title, summary, body, category_id, author_id, featured_image_id, status, is_live, is_breaking, is_featured, published_at, view_count) VALUES (
    'world-3', 'अंतरिक्ष एजेंसी ने चांद के लिए नया मिशन किया लॉन्च',
    'इस खबर से जुड़ी सभी अहम जानकारियां, अधिकारियों के बयान और आगे की स्थिति के बारे में यहां विस्तार से पढ़ें।',
    '<p>अंतरिक्ष एजेंसी ने चांद के लिए नया मिशन किया लॉन्च। इस मामले में ताज़ा जानकारी सामने आई है और संबंधित विभाग ने कहा है कि स्थिति पर लगातार नज़र रखी जा रही है।</p><p>अधिकारियों के मुताबिक़ आने वाले दिनों में इससे जुड़े और अपडेट जारी किए जाएंगे। स्थानीय लोगों ने भी इस पर अपनी प्रतिक्रिया दी है।</p><p>जानकारों का मानना है कि यह फैसला लंबे समय में अहम साबित हो सकता है। फिलहाल सभी पक्षों से बातचीत जारी है।</p><p>यह एक डेमो लेख है। असली लेख एडमिन पैनल से प्रकाशित किए जाएंगे।</p>',
    (SELECT id FROM categories WHERE slug = 'world'),
    (SELECT id FROM users WHERE email = 'desk@demo.local'),
    (SELECT id FROM media WHERE url = 'https://picsum.photos/seed/world-3/1200/675'),
    'PUBLISHED', FALSE, FALSE, FALSE,
    now() - INTERVAL '218 minutes', 4532);
INSERT INTO media (url, thumb_url, alt_text, credit, width, height) VALUES ('https://picsum.photos/seed/world-4/1200/675', 'https://picsum.photos/seed/world-4/300/169', 'भारत और जापान के बीच व्यापार समझौते पर बनी सहमति', 'डेमो तस्वीर', 1200, 675);
INSERT INTO articles (slug, title, summary, body, category_id, author_id, featured_image_id, status, is_live, is_breaking, is_featured, published_at, view_count) VALUES (
    'world-4', 'भारत और जापान के बीच व्यापार समझौते पर बनी सहमति',
    'इस खबर से जुड़ी सभी अहम जानकारियां, अधिकारियों के बयान और आगे की स्थिति के बारे में यहां विस्तार से पढ़ें।',
    '<p>भारत और जापान के बीच व्यापार समझौते पर बनी सहमति। इस मामले में ताज़ा जानकारी सामने आई है और संबंधित विभाग ने कहा है कि स्थिति पर लगातार नज़र रखी जा रही है।</p><p>अधिकारियों के मुताबिक़ आने वाले दिनों में इससे जुड़े और अपडेट जारी किए जाएंगे। स्थानीय लोगों ने भी इस पर अपनी प्रतिक्रिया दी है।</p><p>जानकारों का मानना है कि यह फैसला लंबे समय में अहम साबित हो सकता है। फिलहाल सभी पक्षों से बातचीत जारी है।</p><p>यह एक डेमो लेख है। असली लेख एडमिन पैनल से प्रकाशित किए जाएंगे।</p>',
    (SELECT id FROM categories WHERE slug = 'world'),
    (SELECT id FROM users WHERE email = 'riya@demo.local'),
    (SELECT id FROM media WHERE url = 'https://picsum.photos/seed/world-4/1200/675'),
    'PUBLISHED', FALSE, FALSE, FALSE,
    now() - INTERVAL '288 minutes', 832);
INSERT INTO media (url, thumb_url, alt_text, credit, width, height) VALUES ('https://picsum.photos/seed/world-5/1200/675', 'https://picsum.photos/seed/world-5/300/169', 'पश्चिम एशिया में फंसे भारतीयों की वापसी के लिए विशेष उड़ानें', 'डेमो तस्वीर', 1200, 675);
INSERT INTO articles (slug, title, summary, body, category_id, author_id, featured_image_id, status, is_live, is_breaking, is_featured, published_at, view_count) VALUES (
    'world-5', 'पश्चिम एशिया में फंसे भारतीयों की वापसी के लिए विशेष उड़ानें',
    'इस खबर से जुड़ी सभी अहम जानकारियां, अधिकारियों के बयान और आगे की स्थिति के बारे में यहां विस्तार से पढ़ें।',
    '<p>पश्चिम एशिया में फंसे भारतीयों की वापसी के लिए विशेष उड़ानें। इस मामले में ताज़ा जानकारी सामने आई है और संबंधित विभाग ने कहा है कि स्थिति पर लगातार नज़र रखी जा रही है।</p><p>अधिकारियों के मुताबिक़ आने वाले दिनों में इससे जुड़े और अपडेट जारी किए जाएंगे। स्थानीय लोगों ने भी इस पर अपनी प्रतिक्रिया दी है।</p><p>जानकारों का मानना है कि यह फैसला लंबे समय में अहम साबित हो सकता है। फिलहाल सभी पक्षों से बातचीत जारी है।</p><p>यह एक डेमो लेख है। असली लेख एडमिन पैनल से प्रकाशित किए जाएंगे।</p>',
    (SELECT id FROM categories WHERE slug = 'world'),
    (SELECT id FROM users WHERE email = 'aman@demo.local'),
    (SELECT id FROM media WHERE url = 'https://picsum.photos/seed/world-5/1200/675'),
    'PUBLISHED', FALSE, FALSE, FALSE,
    now() - INTERVAL '358 minutes', 2997);

-- religion
INSERT INTO media (url, thumb_url, alt_text, credit, width, height) VALUES ('https://picsum.photos/seed/religion-1/1200/675', 'https://picsum.photos/seed/religion-1/300/169', 'दीपावली पर लक्ष्मी पूजन का शुभ मुहूर्त और पूजा विधि', 'डेमो तस्वीर', 1200, 675);
INSERT INTO articles (slug, title, summary, body, category_id, author_id, featured_image_id, status, is_live, is_breaking, is_featured, published_at, view_count) VALUES (
    'religion-1', 'दीपावली पर लक्ष्मी पूजन का शुभ मुहूर्त और पूजा विधि',
    'इस खबर से जुड़ी सभी अहम जानकारियां, अधिकारियों के बयान और आगे की स्थिति के बारे में यहां विस्तार से पढ़ें।',
    '<p>दीपावली पर लक्ष्मी पूजन का शुभ मुहूर्त और पूजा विधि। इस मामले में ताज़ा जानकारी सामने आई है और संबंधित विभाग ने कहा है कि स्थिति पर लगातार नज़र रखी जा रही है।</p><p>अधिकारियों के मुताबिक़ आने वाले दिनों में इससे जुड़े और अपडेट जारी किए जाएंगे। स्थानीय लोगों ने भी इस पर अपनी प्रतिक्रिया दी है।</p><p>जानकारों का मानना है कि यह फैसला लंबे समय में अहम साबित हो सकता है। फिलहाल सभी पक्षों से बातचीत जारी है।</p><p>यह एक डेमो लेख है। असली लेख एडमिन पैनल से प्रकाशित किए जाएंगे।</p>',
    (SELECT id FROM categories WHERE slug = 'religion'),
    (SELECT id FROM users WHERE email = 'sandeep@demo.local'),
    (SELECT id FROM media WHERE url = 'https://picsum.photos/seed/religion-1/1200/675'),
    'PUBLISHED', FALSE, FALSE, FALSE,
    now() - INTERVAL '89 minutes', 2099);
INSERT INTO media (url, thumb_url, alt_text, credit, width, height) VALUES ('https://picsum.photos/seed/religion-2/1200/675', 'https://picsum.photos/seed/religion-2/300/169', 'छठ पूजा कब है, जानें नहाय-खाय से उषा अर्घ्य तक की तारीखें', 'डेमो तस्वीर', 1200, 675);
INSERT INTO articles (slug, title, summary, body, category_id, author_id, featured_image_id, status, is_live, is_breaking, is_featured, published_at, view_count) VALUES (
    'religion-2', 'छठ पूजा कब है, जानें नहाय-खाय से उषा अर्घ्य तक की तारीखें',
    'इस खबर से जुड़ी सभी अहम जानकारियां, अधिकारियों के बयान और आगे की स्थिति के बारे में यहां विस्तार से पढ़ें।',
    '<p>छठ पूजा कब है, जानें नहाय-खाय से उषा अर्घ्य तक की तारीखें। इस मामले में ताज़ा जानकारी सामने आई है और संबंधित विभाग ने कहा है कि स्थिति पर लगातार नज़र रखी जा रही है।</p><p>अधिकारियों के मुताबिक़ आने वाले दिनों में इससे जुड़े और अपडेट जारी किए जाएंगे। स्थानीय लोगों ने भी इस पर अपनी प्रतिक्रिया दी है।</p><p>जानकारों का मानना है कि यह फैसला लंबे समय में अहम साबित हो सकता है। फिलहाल सभी पक्षों से बातचीत जारी है।</p><p>यह एक डेमो लेख है। असली लेख एडमिन पैनल से प्रकाशित किए जाएंगे।</p>',
    (SELECT id FROM categories WHERE slug = 'religion'),
    (SELECT id FROM users WHERE email = 'desk@demo.local'),
    (SELECT id FROM media WHERE url = 'https://picsum.photos/seed/religion-2/1200/675'),
    'PUBLISHED', FALSE, FALSE, FALSE,
    now() - INTERVAL '159 minutes', 1179);
INSERT INTO media (url, thumb_url, alt_text, credit, width, height) VALUES ('https://picsum.photos/seed/religion-3/1200/675', 'https://picsum.photos/seed/religion-3/300/169', 'प्रदोष व्रत पर ऐसे करें भगवान शिव की आराधना', 'डेमो तस्वीर', 1200, 675);
INSERT INTO articles (slug, title, summary, body, category_id, author_id, featured_image_id, status, is_live, is_breaking, is_featured, published_at, view_count) VALUES (
    'religion-3', 'प्रदोष व्रत पर ऐसे करें भगवान शिव की आराधना',
    'इस खबर से जुड़ी सभी अहम जानकारियां, अधिकारियों के बयान और आगे की स्थिति के बारे में यहां विस्तार से पढ़ें।',
    '<p>प्रदोष व्रत पर ऐसे करें भगवान शिव की आराधना। इस मामले में ताज़ा जानकारी सामने आई है और संबंधित विभाग ने कहा है कि स्थिति पर लगातार नज़र रखी जा रही है।</p><p>अधिकारियों के मुताबिक़ आने वाले दिनों में इससे जुड़े और अपडेट जारी किए जाएंगे। स्थानीय लोगों ने भी इस पर अपनी प्रतिक्रिया दी है।</p><p>जानकारों का मानना है कि यह फैसला लंबे समय में अहम साबित हो सकता है। फिलहाल सभी पक्षों से बातचीत जारी है।</p><p>यह एक डेमो लेख है। असली लेख एडमिन पैनल से प्रकाशित किए जाएंगे।</p>',
    (SELECT id FROM categories WHERE slug = 'religion'),
    (SELECT id FROM users WHERE email = 'riya@demo.local'),
    (SELECT id FROM media WHERE url = 'https://picsum.photos/seed/religion-3/1200/675'),
    'PUBLISHED', FALSE, FALSE, FALSE,
    now() - INTERVAL '229 minutes', 4569);
INSERT INTO media (url, thumb_url, alt_text, credit, width, height) VALUES ('https://picsum.photos/seed/religion-4/1200/675', 'https://picsum.photos/seed/religion-4/300/169', 'धनतेरस पर क्या खरीदना होता है शुभ, जानें परंपरा', 'डेमो तस्वीर', 1200, 675);
INSERT INTO articles (slug, title, summary, body, category_id, author_id, featured_image_id, status, is_live, is_breaking, is_featured, published_at, view_count) VALUES (
    'religion-4', 'धनतेरस पर क्या खरीदना होता है शुभ, जानें परंपरा',
    'इस खबर से जुड़ी सभी अहम जानकारियां, अधिकारियों के बयान और आगे की स्थिति के बारे में यहां विस्तार से पढ़ें।',
    '<p>धनतेरस पर क्या खरीदना होता है शुभ, जानें परंपरा। इस मामले में ताज़ा जानकारी सामने आई है और संबंधित विभाग ने कहा है कि स्थिति पर लगातार नज़र रखी जा रही है।</p><p>अधिकारियों के मुताबिक़ आने वाले दिनों में इससे जुड़े और अपडेट जारी किए जाएंगे। स्थानीय लोगों ने भी इस पर अपनी प्रतिक्रिया दी है।</p><p>जानकारों का मानना है कि यह फैसला लंबे समय में अहम साबित हो सकता है। फिलहाल सभी पक्षों से बातचीत जारी है।</p><p>यह एक डेमो लेख है। असली लेख एडमिन पैनल से प्रकाशित किए जाएंगे।</p>',
    (SELECT id FROM categories WHERE slug = 'religion'),
    (SELECT id FROM users WHERE email = 'aman@demo.local'),
    (SELECT id FROM media WHERE url = 'https://picsum.photos/seed/religion-4/1200/675'),
    'PUBLISHED', FALSE, FALSE, FALSE,
    now() - INTERVAL '299 minutes', 869);
INSERT INTO media (url, thumb_url, alt_text, credit, width, height) VALUES ('https://picsum.photos/seed/religion-5/1200/675', 'https://picsum.photos/seed/religion-5/300/169', 'कार्तिक पूर्णिमा पर गंगा स्नान का महत्व', 'डेमो तस्वीर', 1200, 675);
INSERT INTO articles (slug, title, summary, body, category_id, author_id, featured_image_id, status, is_live, is_breaking, is_featured, published_at, view_count) VALUES (
    'religion-5', 'कार्तिक पूर्णिमा पर गंगा स्नान का महत्व',
    'इस खबर से जुड़ी सभी अहम जानकारियां, अधिकारियों के बयान और आगे की स्थिति के बारे में यहां विस्तार से पढ़ें।',
    '<p>कार्तिक पूर्णिमा पर गंगा स्नान का महत्व। इस मामले में ताज़ा जानकारी सामने आई है और संबंधित विभाग ने कहा है कि स्थिति पर लगातार नज़र रखी जा रही है।</p><p>अधिकारियों के मुताबिक़ आने वाले दिनों में इससे जुड़े और अपडेट जारी किए जाएंगे। स्थानीय लोगों ने भी इस पर अपनी प्रतिक्रिया दी है।</p><p>जानकारों का मानना है कि यह फैसला लंबे समय में अहम साबित हो सकता है। फिलहाल सभी पक्षों से बातचीत जारी है।</p><p>यह एक डेमो लेख है। असली लेख एडमिन पैनल से प्रकाशित किए जाएंगे।</p>',
    (SELECT id FROM categories WHERE slug = 'religion'),
    (SELECT id FROM users WHERE email = 'sandeep@demo.local'),
    (SELECT id FROM media WHERE url = 'https://picsum.photos/seed/religion-5/1200/675'),
    'PUBLISHED', FALSE, FALSE, FALSE,
    now() - INTERVAL '369 minutes', 3034);

-- lifestyle
INSERT INTO media (url, thumb_url, alt_text, credit, width, height) VALUES ('https://picsum.photos/seed/lifestyle-1/1200/675', 'https://picsum.photos/seed/lifestyle-1/300/169', 'सर्दियों में डाइट में शामिल करें ये 5 मौसमी चीजें', 'डेमो तस्वीर', 1200, 675);
INSERT INTO articles (slug, title, summary, body, category_id, author_id, featured_image_id, status, is_live, is_breaking, is_featured, published_at, view_count) VALUES (
    'lifestyle-1', 'सर्दियों में डाइट में शामिल करें ये 5 मौसमी चीजें',
    'इस खबर से जुड़ी सभी अहम जानकारियां, अधिकारियों के बयान और आगे की स्थिति के बारे में यहां विस्तार से पढ़ें।',
    '<p>सर्दियों में डाइट में शामिल करें ये 5 मौसमी चीजें। इस मामले में ताज़ा जानकारी सामने आई है और संबंधित विभाग ने कहा है कि स्थिति पर लगातार नज़र रखी जा रही है।</p><p>अधिकारियों के मुताबिक़ आने वाले दिनों में इससे जुड़े और अपडेट जारी किए जाएंगे। स्थानीय लोगों ने भी इस पर अपनी प्रतिक्रिया दी है।</p><p>जानकारों का मानना है कि यह फैसला लंबे समय में अहम साबित हो सकता है। फिलहाल सभी पक्षों से बातचीत जारी है।</p><p>यह एक डेमो लेख है। असली लेख एडमिन पैनल से प्रकाशित किए जाएंगे।</p>',
    (SELECT id FROM categories WHERE slug = 'lifestyle'),
    (SELECT id FROM users WHERE email = 'desk@demo.local'),
    (SELECT id FROM media WHERE url = 'https://picsum.photos/seed/lifestyle-1/1200/675'),
    'PUBLISHED', FALSE, FALSE, FALSE,
    now() - INTERVAL '100 minutes', 2136);
INSERT INTO media (url, thumb_url, alt_text, credit, width, height) VALUES ('https://picsum.photos/seed/lifestyle-2/1200/675', 'https://picsum.photos/seed/lifestyle-2/300/169', 'घर पर बनाएं हलवाई जैसी काजू कतली, आसान है तरीका', 'डेमो तस्वीर', 1200, 675);
INSERT INTO articles (slug, title, summary, body, category_id, author_id, featured_image_id, status, is_live, is_breaking, is_featured, published_at, view_count) VALUES (
    'lifestyle-2', 'घर पर बनाएं हलवाई जैसी काजू कतली, आसान है तरीका',
    'इस खबर से जुड़ी सभी अहम जानकारियां, अधिकारियों के बयान और आगे की स्थिति के बारे में यहां विस्तार से पढ़ें।',
    '<p>घर पर बनाएं हलवाई जैसी काजू कतली, आसान है तरीका। इस मामले में ताज़ा जानकारी सामने आई है और संबंधित विभाग ने कहा है कि स्थिति पर लगातार नज़र रखी जा रही है।</p><p>अधिकारियों के मुताबिक़ आने वाले दिनों में इससे जुड़े और अपडेट जारी किए जाएंगे। स्थानीय लोगों ने भी इस पर अपनी प्रतिक्रिया दी है।</p><p>जानकारों का मानना है कि यह फैसला लंबे समय में अहम साबित हो सकता है। फिलहाल सभी पक्षों से बातचीत जारी है।</p><p>यह एक डेमो लेख है। असली लेख एडमिन पैनल से प्रकाशित किए जाएंगे।</p>',
    (SELECT id FROM categories WHERE slug = 'lifestyle'),
    (SELECT id FROM users WHERE email = 'riya@demo.local'),
    (SELECT id FROM media WHERE url = 'https://picsum.photos/seed/lifestyle-2/1200/675'),
    'PUBLISHED', FALSE, FALSE, FALSE,
    now() - INTERVAL '170 minutes', 1216);
INSERT INTO media (url, thumb_url, alt_text, credit, width, height) VALUES ('https://picsum.photos/seed/lifestyle-3/1200/675', 'https://picsum.photos/seed/lifestyle-3/300/169', 'त्योहारों में घर सजाने के 10 बजट-फ्रेंडली आइडिया', 'डेमो तस्वीर', 1200, 675);
INSERT INTO articles (slug, title, summary, body, category_id, author_id, featured_image_id, status, is_live, is_breaking, is_featured, published_at, view_count) VALUES (
    'lifestyle-3', 'त्योहारों में घर सजाने के 10 बजट-फ्रेंडली आइडिया',
    'इस खबर से जुड़ी सभी अहम जानकारियां, अधिकारियों के बयान और आगे की स्थिति के बारे में यहां विस्तार से पढ़ें।',
    '<p>त्योहारों में घर सजाने के 10 बजट-फ्रेंडली आइडिया। इस मामले में ताज़ा जानकारी सामने आई है और संबंधित विभाग ने कहा है कि स्थिति पर लगातार नज़र रखी जा रही है।</p><p>अधिकारियों के मुताबिक़ आने वाले दिनों में इससे जुड़े और अपडेट जारी किए जाएंगे। स्थानीय लोगों ने भी इस पर अपनी प्रतिक्रिया दी है।</p><p>जानकारों का मानना है कि यह फैसला लंबे समय में अहम साबित हो सकता है। फिलहाल सभी पक्षों से बातचीत जारी है।</p><p>यह एक डेमो लेख है। असली लेख एडमिन पैनल से प्रकाशित किए जाएंगे।</p>',
    (SELECT id FROM categories WHERE slug = 'lifestyle'),
    (SELECT id FROM users WHERE email = 'aman@demo.local'),
    (SELECT id FROM media WHERE url = 'https://picsum.photos/seed/lifestyle-3/1200/675'),
    'PUBLISHED', FALSE, FALSE, FALSE,
    now() - INTERVAL '240 minutes', 4606);
INSERT INTO media (url, thumb_url, alt_text, credit, width, height) VALUES ('https://picsum.photos/seed/lifestyle-4/1200/675', 'https://picsum.photos/seed/lifestyle-4/300/169', 'वर्क फ्रॉम होम के लिए ऐसे सेट करें आरामदायक डेस्क', 'डेमो तस्वीर', 1200, 675);
INSERT INTO articles (slug, title, summary, body, category_id, author_id, featured_image_id, status, is_live, is_breaking, is_featured, published_at, view_count) VALUES (
    'lifestyle-4', 'वर्क फ्रॉम होम के लिए ऐसे सेट करें आरामदायक डेस्क',
    'इस खबर से जुड़ी सभी अहम जानकारियां, अधिकारियों के बयान और आगे की स्थिति के बारे में यहां विस्तार से पढ़ें।',
    '<p>वर्क फ्रॉम होम के लिए ऐसे सेट करें आरामदायक डेस्क। इस मामले में ताज़ा जानकारी सामने आई है और संबंधित विभाग ने कहा है कि स्थिति पर लगातार नज़र रखी जा रही है।</p><p>अधिकारियों के मुताबिक़ आने वाले दिनों में इससे जुड़े और अपडेट जारी किए जाएंगे। स्थानीय लोगों ने भी इस पर अपनी प्रतिक्रिया दी है।</p><p>जानकारों का मानना है कि यह फैसला लंबे समय में अहम साबित हो सकता है। फिलहाल सभी पक्षों से बातचीत जारी है।</p><p>यह एक डेमो लेख है। असली लेख एडमिन पैनल से प्रकाशित किए जाएंगे।</p>',
    (SELECT id FROM categories WHERE slug = 'lifestyle'),
    (SELECT id FROM users WHERE email = 'sandeep@demo.local'),
    (SELECT id FROM media WHERE url = 'https://picsum.photos/seed/lifestyle-4/1200/675'),
    'PUBLISHED', FALSE, FALSE, FALSE,
    now() - INTERVAL '310 minutes', 906);
INSERT INTO media (url, thumb_url, alt_text, credit, width, height) VALUES ('https://picsum.photos/seed/lifestyle-5/1200/675', 'https://picsum.photos/seed/lifestyle-5/300/169', 'वीकेंड पर घूमने के लिए शहर के पास की 6 खूबसूरत जगहें', 'डेमो तस्वीर', 1200, 675);
INSERT INTO articles (slug, title, summary, body, category_id, author_id, featured_image_id, status, is_live, is_breaking, is_featured, published_at, view_count) VALUES (
    'lifestyle-5', 'वीकेंड पर घूमने के लिए शहर के पास की 6 खूबसूरत जगहें',
    'इस खबर से जुड़ी सभी अहम जानकारियां, अधिकारियों के बयान और आगे की स्थिति के बारे में यहां विस्तार से पढ़ें।',
    '<p>वीकेंड पर घूमने के लिए शहर के पास की 6 खूबसूरत जगहें। इस मामले में ताज़ा जानकारी सामने आई है और संबंधित विभाग ने कहा है कि स्थिति पर लगातार नज़र रखी जा रही है।</p><p>अधिकारियों के मुताबिक़ आने वाले दिनों में इससे जुड़े और अपडेट जारी किए जाएंगे। स्थानीय लोगों ने भी इस पर अपनी प्रतिक्रिया दी है।</p><p>जानकारों का मानना है कि यह फैसला लंबे समय में अहम साबित हो सकता है। फिलहाल सभी पक्षों से बातचीत जारी है।</p><p>यह एक डेमो लेख है। असली लेख एडमिन पैनल से प्रकाशित किए जाएंगे।</p>',
    (SELECT id FROM categories WHERE slug = 'lifestyle'),
    (SELECT id FROM users WHERE email = 'desk@demo.local'),
    (SELECT id FROM media WHERE url = 'https://picsum.photos/seed/lifestyle-5/1200/675'),
    'PUBLISHED', FALSE, FALSE, FALSE,
    now() - INTERVAL '380 minutes', 3071);

-- utility
INSERT INTO media (url, thumb_url, alt_text, credit, width, height) VALUES ('https://picsum.photos/seed/utility-1/1200/675', 'https://picsum.photos/seed/utility-1/300/169', 'एक नवंबर से बदल जाएंगे ये 5 नियम, सीधे आपकी जेब पर असर', 'डेमो तस्वीर', 1200, 675);
INSERT INTO articles (slug, title, summary, body, category_id, author_id, featured_image_id, status, is_live, is_breaking, is_featured, published_at, view_count) VALUES (
    'utility-1', 'एक नवंबर से बदल जाएंगे ये 5 नियम, सीधे आपकी जेब पर असर',
    'इस खबर से जुड़ी सभी अहम जानकारियां, अधिकारियों के बयान और आगे की स्थिति के बारे में यहां विस्तार से पढ़ें।',
    '<p>एक नवंबर से बदल जाएंगे ये 5 नियम, सीधे आपकी जेब पर असर। इस मामले में ताज़ा जानकारी सामने आई है और संबंधित विभाग ने कहा है कि स्थिति पर लगातार नज़र रखी जा रही है।</p><p>अधिकारियों के मुताबिक़ आने वाले दिनों में इससे जुड़े और अपडेट जारी किए जाएंगे। स्थानीय लोगों ने भी इस पर अपनी प्रतिक्रिया दी है।</p><p>जानकारों का मानना है कि यह फैसला लंबे समय में अहम साबित हो सकता है। फिलहाल सभी पक्षों से बातचीत जारी है।</p><p>यह एक डेमो लेख है। असली लेख एडमिन पैनल से प्रकाशित किए जाएंगे।</p>',
    (SELECT id FROM categories WHERE slug = 'utility'),
    (SELECT id FROM users WHERE email = 'riya@demo.local'),
    (SELECT id FROM media WHERE url = 'https://picsum.photos/seed/utility-1/1200/675'),
    'PUBLISHED', FALSE, TRUE, FALSE,
    now() - INTERVAL '111 minutes', 2173);
INSERT INTO media (url, thumb_url, alt_text, credit, width, height) VALUES ('https://picsum.photos/seed/utility-2/1200/675', 'https://picsum.photos/seed/utility-2/300/169', 'आधार-पैन लिंक की आखिरी तारीख नजदीक, ऐसे करें स्टेटस चेक', 'डेमो तस्वीर', 1200, 675);
INSERT INTO articles (slug, title, summary, body, category_id, author_id, featured_image_id, status, is_live, is_breaking, is_featured, published_at, view_count) VALUES (
    'utility-2', 'आधार-पैन लिंक की आखिरी तारीख नजदीक, ऐसे करें स्टेटस चेक',
    'इस खबर से जुड़ी सभी अहम जानकारियां, अधिकारियों के बयान और आगे की स्थिति के बारे में यहां विस्तार से पढ़ें।',
    '<p>आधार-पैन लिंक की आखिरी तारीख नजदीक, ऐसे करें स्टेटस चेक। इस मामले में ताज़ा जानकारी सामने आई है और संबंधित विभाग ने कहा है कि स्थिति पर लगातार नज़र रखी जा रही है।</p><p>अधिकारियों के मुताबिक़ आने वाले दिनों में इससे जुड़े और अपडेट जारी किए जाएंगे। स्थानीय लोगों ने भी इस पर अपनी प्रतिक्रिया दी है।</p><p>जानकारों का मानना है कि यह फैसला लंबे समय में अहम साबित हो सकता है। फिलहाल सभी पक्षों से बातचीत जारी है।</p><p>यह एक डेमो लेख है। असली लेख एडमिन पैनल से प्रकाशित किए जाएंगे।</p>',
    (SELECT id FROM categories WHERE slug = 'utility'),
    (SELECT id FROM users WHERE email = 'aman@demo.local'),
    (SELECT id FROM media WHERE url = 'https://picsum.photos/seed/utility-2/1200/675'),
    'PUBLISHED', FALSE, FALSE, FALSE,
    now() - INTERVAL '181 minutes', 1253);
INSERT INTO media (url, thumb_url, alt_text, credit, width, height) VALUES ('https://picsum.photos/seed/utility-3/1200/675', 'https://picsum.photos/seed/utility-3/300/169', 'ड्राइविंग लाइसेंस के लिए अब घर बैठे करें आवेदन', 'डेमो तस्वीर', 1200, 675);
INSERT INTO articles (slug, title, summary, body, category_id, author_id, featured_image_id, status, is_live, is_breaking, is_featured, published_at, view_count) VALUES (
    'utility-3', 'ड्राइविंग लाइसेंस के लिए अब घर बैठे करें आवेदन',
    'इस खबर से जुड़ी सभी अहम जानकारियां, अधिकारियों के बयान और आगे की स्थिति के बारे में यहां विस्तार से पढ़ें।',
    '<p>ड्राइविंग लाइसेंस के लिए अब घर बैठे करें आवेदन। इस मामले में ताज़ा जानकारी सामने आई है और संबंधित विभाग ने कहा है कि स्थिति पर लगातार नज़र रखी जा रही है।</p><p>अधिकारियों के मुताबिक़ आने वाले दिनों में इससे जुड़े और अपडेट जारी किए जाएंगे। स्थानीय लोगों ने भी इस पर अपनी प्रतिक्रिया दी है।</p><p>जानकारों का मानना है कि यह फैसला लंबे समय में अहम साबित हो सकता है। फिलहाल सभी पक्षों से बातचीत जारी है।</p><p>यह एक डेमो लेख है। असली लेख एडमिन पैनल से प्रकाशित किए जाएंगे।</p>',
    (SELECT id FROM categories WHERE slug = 'utility'),
    (SELECT id FROM users WHERE email = 'sandeep@demo.local'),
    (SELECT id FROM media WHERE url = 'https://picsum.photos/seed/utility-3/1200/675'),
    'PUBLISHED', FALSE, FALSE, FALSE,
    now() - INTERVAL '251 minutes', 4643);
INSERT INTO media (url, thumb_url, alt_text, credit, width, height) VALUES ('https://picsum.photos/seed/utility-4/1200/675', 'https://picsum.photos/seed/utility-4/300/169', 'मोबाइल पर दिखेगा कॉल करने वाले का नाम, नया नियम लागू', 'डेमो तस्वीर', 1200, 675);
INSERT INTO articles (slug, title, summary, body, category_id, author_id, featured_image_id, status, is_live, is_breaking, is_featured, published_at, view_count) VALUES (
    'utility-4', 'मोबाइल पर दिखेगा कॉल करने वाले का नाम, नया नियम लागू',
    'इस खबर से जुड़ी सभी अहम जानकारियां, अधिकारियों के बयान और आगे की स्थिति के बारे में यहां विस्तार से पढ़ें।',
    '<p>मोबाइल पर दिखेगा कॉल करने वाले का नाम, नया नियम लागू। इस मामले में ताज़ा जानकारी सामने आई है और संबंधित विभाग ने कहा है कि स्थिति पर लगातार नज़र रखी जा रही है।</p><p>अधिकारियों के मुताबिक़ आने वाले दिनों में इससे जुड़े और अपडेट जारी किए जाएंगे। स्थानीय लोगों ने भी इस पर अपनी प्रतिक्रिया दी है।</p><p>जानकारों का मानना है कि यह फैसला लंबे समय में अहम साबित हो सकता है। फिलहाल सभी पक्षों से बातचीत जारी है।</p><p>यह एक डेमो लेख है। असली लेख एडमिन पैनल से प्रकाशित किए जाएंगे।</p>',
    (SELECT id FROM categories WHERE slug = 'utility'),
    (SELECT id FROM users WHERE email = 'desk@demo.local'),
    (SELECT id FROM media WHERE url = 'https://picsum.photos/seed/utility-4/1200/675'),
    'PUBLISHED', FALSE, FALSE, FALSE,
    now() - INTERVAL '321 minutes', 943);
INSERT INTO media (url, thumb_url, alt_text, credit, width, height) VALUES ('https://picsum.photos/seed/utility-5/1200/675', 'https://picsum.photos/seed/utility-5/300/169', 'पेंशनर्स के लिए जीवन प्रमाण पत्र जमा करने की नई सुविधा', 'डेमो तस्वीर', 1200, 675);
INSERT INTO articles (slug, title, summary, body, category_id, author_id, featured_image_id, status, is_live, is_breaking, is_featured, published_at, view_count) VALUES (
    'utility-5', 'पेंशनर्स के लिए जीवन प्रमाण पत्र जमा करने की नई सुविधा',
    'इस खबर से जुड़ी सभी अहम जानकारियां, अधिकारियों के बयान और आगे की स्थिति के बारे में यहां विस्तार से पढ़ें।',
    '<p>पेंशनर्स के लिए जीवन प्रमाण पत्र जमा करने की नई सुविधा। इस मामले में ताज़ा जानकारी सामने आई है और संबंधित विभाग ने कहा है कि स्थिति पर लगातार नज़र रखी जा रही है।</p><p>अधिकारियों के मुताबिक़ आने वाले दिनों में इससे जुड़े और अपडेट जारी किए जाएंगे। स्थानीय लोगों ने भी इस पर अपनी प्रतिक्रिया दी है।</p><p>जानकारों का मानना है कि यह फैसला लंबे समय में अहम साबित हो सकता है। फिलहाल सभी पक्षों से बातचीत जारी है।</p><p>यह एक डेमो लेख है। असली लेख एडमिन पैनल से प्रकाशित किए जाएंगे।</p>',
    (SELECT id FROM categories WHERE slug = 'utility'),
    (SELECT id FROM users WHERE email = 'riya@demo.local'),
    (SELECT id FROM media WHERE url = 'https://picsum.photos/seed/utility-5/1200/675'),
    'PUBLISHED', FALSE, FALSE, FALSE,
    now() - INTERVAL '391 minutes', 3108);

-- Every demo article gets both demo tags.
INSERT INTO article_tags (article_id, tag_id) SELECT a.id, t.id FROM articles a CROSS JOIN tags t;

-- Videos: youtube_id is left empty on purpose; add real IDs from your channel.
INSERT INTO media (url, thumb_url, alt_text, credit, width, height) VALUES ('https://picsum.photos/seed/video-1/1200/675', 'https://picsum.photos/seed/video-1/300/169', 'मुख्यमंत्री ने नई सड़क परियोजना का किया उद्घाटन', 'डेमो तस्वीर', 1200, 675);
INSERT INTO videos (slug, title, description, thumbnail_id, duration_sec, category_id, status, published_at) VALUES ('video-1', 'मुख्यमंत्री ने नई सड़क परियोजना का किया उद्घाटन', 'इस वीडियो रिपोर्ट में देखिए पूरी खबर और जानकारों की राय। (डेमो विवरण)', (SELECT id FROM media WHERE url = 'https://picsum.photos/seed/video-1/1200/675'), 222, (SELECT id FROM categories WHERE slug = 'madhya-pradesh'), 'PUBLISHED', now() - INTERVAL '2 hours');
INSERT INTO media (url, thumb_url, alt_text, credit, width, height) VALUES ('https://picsum.photos/seed/video-2/1200/675', 'https://picsum.photos/seed/video-2/300/169', 'दिवाली से पहले बाज़ारों में रौनक, ग्राउंड रिपोर्ट', 'डेमो तस्वीर', 1200, 675);
INSERT INTO videos (slug, title, description, thumbnail_id, duration_sec, category_id, status, published_at) VALUES ('video-2', 'दिवाली से पहले बाज़ारों में रौनक, ग्राउंड रिपोर्ट', 'इस वीडियो रिपोर्ट में देखिए पूरी खबर और जानकारों की राय। (डेमो विवरण)', (SELECT id FROM media WHERE url = 'https://picsum.photos/seed/video-2/1200/675'), 375, (SELECT id FROM categories WHERE slug = 'india'), 'PUBLISHED', now() - INTERVAL '7 hours');
INSERT INTO media (url, thumb_url, alt_text, credit, width, height) VALUES ('https://picsum.photos/seed/video-3/1200/675', 'https://picsum.photos/seed/video-3/300/169', 'किसानों से सीधी बात: इस बार कैसी है फसल?', 'डेमो तस्वीर', 1200, 675);
INSERT INTO videos (slug, title, description, thumbnail_id, duration_sec, category_id, status, published_at) VALUES ('video-3', 'किसानों से सीधी बात: इस बार कैसी है फसल?', 'इस वीडियो रिपोर्ट में देखिए पूरी खबर और जानकारों की राय। (डेमो विवरण)', (SELECT id FROM media WHERE url = 'https://picsum.photos/seed/video-3/1200/675'), 483, (SELECT id FROM categories WHERE slug = 'chhattisgarh'), 'PUBLISHED', now() - INTERVAL '12 hours');
INSERT INTO media (url, thumb_url, alt_text, credit, width, height) VALUES ('https://picsum.photos/seed/video-4/1200/675', 'https://picsum.photos/seed/video-4/300/169', 'संपादक की चर्चा: चुनावी समीकरण पर बड़ी बहस', 'डेमो तस्वीर', 1200, 675);
INSERT INTO videos (slug, title, description, thumbnail_id, duration_sec, category_id, status, published_at) VALUES ('video-4', 'संपादक की चर्चा: चुनावी समीकरण पर बड़ी बहस', 'इस वीडियो रिपोर्ट में देखिए पूरी खबर और जानकारों की राय। (डेमो विवरण)', (SELECT id FROM media WHERE url = 'https://picsum.photos/seed/video-4/1200/675'), 1470, (SELECT id FROM categories WHERE slug = 'india'), 'PUBLISHED', now() - INTERVAL '17 hours');
INSERT INTO media (url, thumb_url, alt_text, credit, width, height) VALUES ('https://picsum.photos/seed/video-5/1200/675', 'https://picsum.photos/seed/video-5/300/169', 'बस्तर की कला और संस्कृति पर खास रिपोर्ट', 'डेमो तस्वीर', 1200, 675);
INSERT INTO videos (slug, title, description, thumbnail_id, duration_sec, category_id, status, published_at) VALUES ('video-5', 'बस्तर की कला और संस्कृति पर खास रिपोर्ट', 'इस वीडियो रिपोर्ट में देखिए पूरी खबर और जानकारों की राय। (डेमो विवरण)', (SELECT id FROM media WHERE url = 'https://picsum.photos/seed/video-5/1200/675'), 348, (SELECT id FROM categories WHERE slug = 'chhattisgarh'), 'PUBLISHED', now() - INTERVAL '22 hours');
INSERT INTO media (url, thumb_url, alt_text, credit, width, height) VALUES ('https://picsum.photos/seed/video-6/1200/675', 'https://picsum.photos/seed/video-6/300/169', 'युवा खिलाड़ियों का शानदार प्रदर्शन', 'डेमो तस्वीर', 1200, 675);
INSERT INTO videos (slug, title, description, thumbnail_id, duration_sec, category_id, status, published_at) VALUES ('video-6', 'युवा खिलाड़ियों का शानदार प्रदर्शन', 'इस वीडियो रिपोर्ट में देखिए पूरी खबर और जानकारों की राय। (डेमो विवरण)', (SELECT id FROM media WHERE url = 'https://picsum.photos/seed/video-6/1200/675'), 177, (SELECT id FROM categories WHERE slug = 'sports'), 'PUBLISHED', now() - INTERVAL '27 hours');
INSERT INTO media (url, thumb_url, alt_text, credit, width, height) VALUES ('https://picsum.photos/seed/video-7/1200/675', 'https://picsum.photos/seed/video-7/300/169', 'शहर में ट्रैफिक की समस्या, क्या है समाधान?', 'डेमो तस्वीर', 1200, 675);
INSERT INTO videos (slug, title, description, thumbnail_id, duration_sec, category_id, status, published_at) VALUES ('video-7', 'शहर में ट्रैफिक की समस्या, क्या है समाधान?', 'इस वीडियो रिपोर्ट में देखिए पूरी खबर और जानकारों की राय। (डेमो विवरण)', (SELECT id FROM media WHERE url = 'https://picsum.photos/seed/video-7/1200/675'), 441, (SELECT id FROM categories WHERE slug = 'madhya-pradesh'), 'PUBLISHED', now() - INTERVAL '32 hours');
INSERT INTO media (url, thumb_url, alt_text, credit, width, height) VALUES ('https://picsum.photos/seed/video-8/1200/675', 'https://picsum.photos/seed/video-8/300/169', 'त्योहारों में सेहत का ख्याल कैसे रखें', 'डेमो तस्वीर', 1200, 675);
INSERT INTO videos (slug, title, description, thumbnail_id, duration_sec, category_id, status, published_at) VALUES ('video-8', 'त्योहारों में सेहत का ख्याल कैसे रखें', 'इस वीडियो रिपोर्ट में देखिए पूरी खबर और जानकारों की राय। (डेमो विवरण)', (SELECT id FROM media WHERE url = 'https://picsum.photos/seed/video-8/1200/675'), 249, (SELECT id FROM categories WHERE slug = 'lifestyle'), 'PUBLISHED', now() - INTERVAL '37 hours');

-- One short per top-level category, built from its top story.
INSERT INTO shorts (article_id, title, image_id, sort_order, status, published_at)
SELECT a.id, a.title, a.featured_image_id, c.sort_order, 'PUBLISHED', a.published_at
FROM articles a
JOIN categories c ON a.slug = c.slug || '-1'
WHERE c.parent_id IS NULL;
