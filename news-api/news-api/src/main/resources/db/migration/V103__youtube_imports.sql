-- V103: remembers every YouTube video the importer has already brought in,
-- so a video an editor deleted is not imported again on the next hourly sync.
CREATE TABLE youtube_imports (
    youtube_id  VARCHAR(20) PRIMARY KEY,
    kind        VARCHAR(10) NOT NULL CHECK (kind IN ('VIDEO', 'SHORT')),
    imported_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
-- Videos and shorts added by hand before this feature count as already imported.
INSERT INTO youtube_imports (youtube_id, kind)
SELECT DISTINCT youtube_id, 'VIDEO' FROM videos WHERE youtube_id IS NOT NULL
ON CONFLICT DO NOTHING;
INSERT INTO youtube_imports (youtube_id, kind)
SELECT DISTINCT youtube_id, 'SHORT' FROM shorts WHERE youtube_id IS NOT NULL
ON CONFLICT DO NOTHING;
