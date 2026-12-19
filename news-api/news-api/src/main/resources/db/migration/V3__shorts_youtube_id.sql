-- V3: shorts can now be YouTube Shorts videos.
-- youtube_id holds the 11-character ID from youtube.com/shorts/<ID>.
-- A short with no youtube_id still works as a picture + headline card.
ALTER TABLE shorts ADD COLUMN youtube_id VARCHAR(20);
