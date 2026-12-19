-- V102: priority 0-10 for ordering stories. Higher shows first on the home and category pages;
-- equal priority = newest first. 0 = normal.
ALTER TABLE articles ADD COLUMN priority SMALLINT NOT NULL DEFAULT 0;
ALTER TABLE articles ADD CONSTRAINT articles_priority_range CHECK (priority BETWEEN 0 AND 10);
CREATE INDEX idx_articles_priority_published ON articles (priority DESC, published_at DESC);
