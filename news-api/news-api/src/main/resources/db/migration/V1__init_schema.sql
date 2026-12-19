-- V1: full schema for the news platform.
-- Tables used only by later phases (refresh_tokens, audit_log) are created now
-- so the schema doesn't need restructuring when login and admin APIs arrive.

CREATE EXTENSION IF NOT EXISTS pg_trgm;   -- partial-word search on Hindi titles

CREATE TABLE users (
    id            BIGSERIAL PRIMARY KEY,
    name          VARCHAR(120)  NOT NULL,
    email         VARCHAR(255)  NOT NULL UNIQUE,
    password_hash VARCHAR(255)  NOT NULL,
    role          VARCHAR(20)   NOT NULL CHECK (role IN ('ADMIN', 'EDITOR', 'REPORTER')),
    avatar_url    VARCHAR(1000),
    is_active     BOOLEAN       NOT NULL DEFAULT TRUE,
    created_at    TIMESTAMPTZ   NOT NULL DEFAULT now()
);

CREATE TABLE refresh_tokens (
    id         BIGSERIAL PRIMARY KEY,
    user_id    BIGINT       NOT NULL REFERENCES users (id) ON DELETE CASCADE,
    token_hash VARCHAR(255) NOT NULL UNIQUE,
    expires_at TIMESTAMPTZ  NOT NULL,
    revoked    BOOLEAN      NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ  NOT NULL DEFAULT now()
);

CREATE TABLE categories (
    id          BIGSERIAL PRIMARY KEY,
    slug        VARCHAR(120) NOT NULL UNIQUE,
    name_hi     VARCHAR(120) NOT NULL,
    name_en     VARCHAR(120),
    parent_id   BIGINT REFERENCES categories (id) ON DELETE SET NULL,
    sort_order  INT          NOT NULL DEFAULT 0,
    show_in_nav BOOLEAN      NOT NULL DEFAULT TRUE,
    is_active   BOOLEAN      NOT NULL DEFAULT TRUE
);
CREATE INDEX idx_categories_parent ON categories (parent_id);

CREATE TABLE media (
    id          BIGSERIAL PRIMARY KEY,
    url         VARCHAR(1000) NOT NULL,
    thumb_url   VARCHAR(1000),
    alt_text    VARCHAR(500),
    caption     VARCHAR(500),
    credit      VARCHAR(200),
    width       INT,
    height      INT,
    uploaded_by BIGINT REFERENCES users (id) ON DELETE SET NULL,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE articles (
    id                BIGSERIAL PRIMARY KEY,
    slug              VARCHAR(200)  NOT NULL UNIQUE,
    title             VARCHAR(300)  NOT NULL,
    summary           VARCHAR(1000),
    body              TEXT          NOT NULL DEFAULT '',
    category_id       BIGINT        NOT NULL REFERENCES categories (id),
    author_id         BIGINT REFERENCES users (id) ON DELETE SET NULL,
    featured_image_id BIGINT REFERENCES media (id) ON DELETE SET NULL,
    status            VARCHAR(20)   NOT NULL DEFAULT 'DRAFT'
                      CHECK (status IN ('DRAFT', 'IN_REVIEW', 'SCHEDULED', 'PUBLISHED', 'ARCHIVED')),
    is_live           BOOLEAN       NOT NULL DEFAULT FALSE,
    is_breaking       BOOLEAN       NOT NULL DEFAULT FALSE,
    is_featured       BOOLEAN       NOT NULL DEFAULT FALSE,
    published_at      TIMESTAMPTZ,
    scheduled_at      TIMESTAMPTZ,
    view_count        BIGINT        NOT NULL DEFAULT 0,
    seo_title         VARCHAR(300),
    seo_description   VARCHAR(500),
    created_at        TIMESTAMPTZ   NOT NULL DEFAULT now(),
    updated_at        TIMESTAMPTZ   NOT NULL DEFAULT now(),
    -- Postgres has no Hindi stemmer, so 'simple' splits on spaces and lowercases.
    search_vector     TSVECTOR GENERATED ALWAYS AS (
                          to_tsvector('simple'::regconfig, coalesce(title, '') || ' ' || coalesce(summary, ''))
                      ) STORED
);
CREATE INDEX idx_articles_feed          ON articles (status, published_at DESC);
CREATE INDEX idx_articles_category_feed ON articles (category_id, status, published_at DESC);
CREATE INDEX idx_articles_search        ON articles USING GIN (search_vector);
CREATE INDEX idx_articles_title_trgm    ON articles USING GIN (title gin_trgm_ops);

CREATE TABLE tags (
    id   BIGSERIAL PRIMARY KEY,
    slug VARCHAR(120) NOT NULL UNIQUE,
    name VARCHAR(120) NOT NULL
);

CREATE TABLE article_tags (
    article_id BIGINT NOT NULL REFERENCES articles (id) ON DELETE CASCADE,
    tag_id     BIGINT NOT NULL REFERENCES tags (id) ON DELETE CASCADE,
    PRIMARY KEY (article_id, tag_id)
);
CREATE INDEX idx_article_tags_tag ON article_tags (tag_id);

CREATE TABLE videos (
    id           BIGSERIAL PRIMARY KEY,
    slug         VARCHAR(200) NOT NULL UNIQUE,
    title        VARCHAR(300) NOT NULL,
    description  TEXT,
    youtube_id   VARCHAR(20),
    video_url    VARCHAR(1000),
    thumbnail_id BIGINT REFERENCES media (id) ON DELETE SET NULL,
    duration_sec INT,
    category_id  BIGINT REFERENCES categories (id) ON DELETE SET NULL,
    status       VARCHAR(20)  NOT NULL DEFAULT 'DRAFT'
                 CHECK (status IN ('DRAFT', 'IN_REVIEW', 'SCHEDULED', 'PUBLISHED', 'ARCHIVED')),
    published_at TIMESTAMPTZ,
    created_at   TIMESTAMPTZ  NOT NULL DEFAULT now(),
    updated_at   TIMESTAMPTZ  NOT NULL DEFAULT now()
);
CREATE INDEX idx_videos_feed ON videos (status, published_at DESC);

CREATE TABLE shorts (
    id           BIGSERIAL PRIMARY KEY,
    article_id   BIGINT REFERENCES articles (id) ON DELETE SET NULL,
    title        VARCHAR(300) NOT NULL,
    image_id     BIGINT REFERENCES media (id) ON DELETE SET NULL,
    sort_order   INT          NOT NULL DEFAULT 0,
    status       VARCHAR(20)  NOT NULL DEFAULT 'DRAFT'
                 CHECK (status IN ('DRAFT', 'IN_REVIEW', 'SCHEDULED', 'PUBLISHED', 'ARCHIVED')),
    published_at TIMESTAMPTZ,
    expires_at   TIMESTAMPTZ,
    created_at   TIMESTAMPTZ  NOT NULL DEFAULT now()
);
CREATE INDEX idx_shorts_feed ON shorts (status, sort_order);

CREATE TABLE audit_log (
    id          BIGSERIAL PRIMARY KEY,
    user_id     BIGINT REFERENCES users (id) ON DELETE SET NULL,
    action      VARCHAR(50) NOT NULL,
    entity_type VARCHAR(50) NOT NULL,
    entity_id   BIGINT,
    changes     JSONB,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX idx_audit_entity ON audit_log (entity_type, entity_id);
