package com.khabardarpan.api.youtube;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.khabardarpan.api.common.BadRequestException;
import com.khabardarpan.api.common.CacheService;
import com.khabardarpan.api.common.ContentStatus;
import com.khabardarpan.api.common.Slugs;
import com.khabardarpan.api.shorts.ShortItem;
import com.khabardarpan.api.shorts.ShortRepository;
import com.khabardarpan.api.video.Video;
import com.khabardarpan.api.video.VideoRepository;
import java.net.URI;
import java.net.URLEncoder;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.charset.StandardCharsets;
import java.time.Duration;
import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Set;
import java.util.concurrent.atomic.AtomicBoolean;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;

/**
 * Brings the YouTube channel's videos into the site.
 *
 * <ul>
 *   <li>Normal videos go to the Videos page; YouTube Shorts go to the Shorts page.</li>
 *   <li>Each YouTube video is imported once. The youtube_imports table remembers it, so a video an
 *       editor deletes on the site is not brought back by the next sync.</li>
 *   <li>Runs by itself every hour (first run after start-up scans the whole channel), and from the
 *       admin panel's "Import from YouTube" button.</li>
 * </ul>
 *
 * Needs YOUTUBE_API_KEY (free, from Google Cloud). YOUTUBE_CHANNEL is the channel handle
 * (e.g. @madhyakesari6126) or its channel ID (starts with UC).
 */
@Service
public class YouTubeImportService {

    private static final Logger log = LoggerFactory.getLogger(YouTubeImportService.class);
    private static final String API = "https://www.googleapis.com/youtube/v3/";

    public record ImportResult(int videosAdded, int shortsAdded, int alreadyThere, int skipped, String message) {}

    private final VideoRepository videos;
    private final ShortRepository shorts;
    private final JdbcTemplate jdbc;
    private final CacheService cache;
    private final ObjectMapper json;
    private final String apiKey;
    private final String channel;
    private final HttpClient http = HttpClient.newBuilder()
            .connectTimeout(Duration.ofSeconds(15))
            .followRedirects(HttpClient.Redirect.NEVER)
            .build();
    private final AtomicBoolean running = new AtomicBoolean(false);
    private volatile boolean fullScanDone = false;

    public YouTubeImportService(VideoRepository videos, ShortRepository shorts, JdbcTemplate jdbc,
                                CacheService cache, ObjectMapper json,
                                @Value("${youtube.api-key:}") String apiKey,
                                @Value("${youtube.channel:@madhyakesari6126}") String channel) {
        this.videos = videos;
        this.shorts = shorts;
        this.jdbc = jdbc;
        this.cache = cache;
        this.json = json;
        this.apiKey = apiKey == null ? "" : apiKey.trim();
        this.channel = channel == null ? "" : channel.trim();
    }

    public boolean isConfigured() {
        return !apiKey.isEmpty() && !channel.isEmpty();
    }

    /** Hourly. The first run after start-up checks the whole channel; later runs only the newest uploads. */
    @Scheduled(initialDelayString = "${youtube.initial-delay-ms:120000}",
               fixedDelayString = "${youtube.sync-interval-ms:3600000}")
    public void scheduledSync() {
        if (!isConfigured()) return;
        try {
            ImportResult r = run(!fullScanDone);
            log.info("YouTube sync: {}", r.message());
        } catch (Exception e) {
            log.warn("YouTube sync failed: {}", e.getMessage());
        }
    }

    /** Admin button: always checks the whole channel. */
    public ImportResult importAll() {
        if (!isConfigured()) {
            throw new BadRequestException(
                    "YouTube import is not set up yet. Add YOUTUBE_API_KEY in Render → Environment, then try again.");
        }
        return run(true);
    }

    private ImportResult run(boolean full) {
        if (!running.compareAndSet(false, true)) {
            throw new BadRequestException("An import is already running. Please wait a minute and try again.");
        }
        try {
            ImportResult r = doRun(full);
            if (full) fullScanDone = true;
            if (r.videosAdded() + r.shortsAdded() > 0) cache.clearPublicCaches();
            return r;
        } finally {
            running.set(false);
        }
    }

    private ImportResult doRun(boolean full) {
        String uploads = uploadsPlaylistId();
        int videosAdded = 0, shortsAdded = 0, already = 0, skipped = 0;
        String pageToken = null;

        do {
            String url = API + "playlistItems?part=contentDetails&maxResults=50&playlistId=" + enc(uploads)
                    + (pageToken == null ? "" : "&pageToken=" + enc(pageToken)) + "&key=" + enc(apiKey);
            JsonNode page = getJson(url);
            pageToken = page.path("nextPageToken").asText(null);

            List<String> ids = new ArrayList<>();
            for (JsonNode item : page.path("items")) {
                String id = item.path("contentDetails").path("videoId").asText("");
                if (!id.isEmpty()) ids.add(id);
            }
            if (ids.isEmpty()) break;

            Set<String> known = knownIds(ids);
            already += known.size();
            List<String> fresh = ids.stream().filter(id -> !known.contains(id)).toList();

            if (!fresh.isEmpty()) {
                JsonNode details = getJson(API + "videos?part=snippet,contentDetails,status&id="
                        + enc(String.join(",", fresh)) + "&key=" + enc(apiKey));
                for (JsonNode v : details.path("items")) {
                    switch (importOne(v)) {
                        case VIDEO -> videosAdded++;
                        case SHORT -> shortsAdded++;
                        case SKIPPED -> skipped++;
                    }
                }
            }
            // Quick (hourly) sync: stop as soon as a whole page is already on the site.
            if (!full && fresh.isEmpty()) break;
        } while (pageToken != null);

        String msg = videosAdded + " videos and " + shortsAdded + " shorts added"
                + (already > 0 ? ", " + already + " were already on the site" : "")
                + (skipped > 0 ? ", " + skipped + " skipped (private, live or upcoming)" : "") + ".";
        return new ImportResult(videosAdded, shortsAdded, already, skipped, msg);
    }

    private enum Outcome { VIDEO, SHORT, SKIPPED }

    private Outcome importOne(JsonNode v) {
        String id = v.path("id").asText("");
        JsonNode snippet = v.path("snippet");
        String privacy = v.path("status").path("privacyStatus").asText("");
        String live = snippet.path("liveBroadcastContent").asText("none");
        if (id.isEmpty() || !"public".equals(privacy) || !"none".equals(live)) return Outcome.SKIPPED;

        String title = clip(snippet.path("title").asText("YouTube video").trim(), 300);
        if (title.isEmpty()) title = "YouTube video";
        String description = snippet.path("description").asText("").trim();
        OffsetDateTime published = parseTime(snippet.path("publishedAt").asText(null));
        int seconds = durationSeconds(v.path("contentDetails").path("duration").asText(""));

        if (isShort(id, seconds)) {
            ShortItem s = new ShortItem(title);
            s.setYoutubeId(id);
            s.setStatus(ContentStatus.PUBLISHED);
            s.setPublishedAt(published);
            shorts.save(s);
            remember(id, "SHORT");
            return Outcome.SHORT;
        }

        Video video = new Video(title);
        video.setSlug(uniqueVideoSlug(title, id));
        video.setDescription(description.isEmpty() ? null : description);
        video.setYoutubeId(id);
        video.setDurationSec(seconds > 0 ? seconds : null);
        video.setStatus(ContentStatus.PUBLISHED);
        video.setPublishedAt(published);
        videos.save(video);
        remember(id, "VIDEO");
        return Outcome.VIDEO;
    }

    /**
     * YouTube's API does not say which uploads are Shorts. Shorts are at most 3 minutes, and
     * youtube.com/shorts/ID opens directly only for a Short (other videos redirect to /watch).
     */
    private boolean isShort(String id, int seconds) {
        if (seconds <= 0 || seconds > 180) return false;
        try {
            HttpRequest req = HttpRequest.newBuilder(URI.create("https://www.youtube.com/shorts/" + id))
                    .method("HEAD", HttpRequest.BodyPublishers.noBody())
                    .timeout(Duration.ofSeconds(10))
                    .header("User-Agent", "Mozilla/5.0 (compatible; MadhyaKesariImporter/1.0)")
                    .build();
            int code = http.send(req, HttpResponse.BodyHandlers.discarding()).statusCode();
            if (code == 200) return true;
            if (code >= 300 && code < 400) return false;
        } catch (Exception e) {
            log.debug("Shorts check failed for {}: {}", id, e.getMessage());
        }
        return seconds <= 60; // could not check: very short clips are treated as Shorts
    }

    private String uploadsPlaylistId() {
        String query = channel.startsWith("UC") ? "id=" + enc(channel)
                : "forHandle=" + enc(channel.startsWith("@") ? channel : "@" + channel);
        JsonNode res = getJson(API + "channels?part=contentDetails&" + query + "&key=" + enc(apiKey));
        String uploads = res.path("items").path(0).path("contentDetails").path("relatedPlaylists")
                .path("uploads").asText("");
        if (uploads.isEmpty()) {
            throw new BadRequestException("YouTube channel not found: " + channel + ". Check YOUTUBE_CHANNEL in Render.");
        }
        return uploads;
    }

    private JsonNode getJson(String url) {
        try {
            HttpRequest req = HttpRequest.newBuilder(URI.create(url)).timeout(Duration.ofSeconds(30)).GET().build();
            HttpResponse<String> res = http.send(req, HttpResponse.BodyHandlers.ofString(StandardCharsets.UTF_8));
            JsonNode body = json.readTree(res.body());
            if (res.statusCode() != 200) {
                String reason = body.path("error").path("message").asText("HTTP " + res.statusCode());
                if (res.statusCode() == 400 || res.statusCode() == 403) {
                    throw new BadRequestException("YouTube refused the request: " + reason
                            + " Check that YOUTUBE_API_KEY is correct and 'YouTube Data API v3' is enabled.");
                }
                throw new BadRequestException("YouTube error: " + reason);
            }
            return body;
        } catch (BadRequestException e) {
            throw e;
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
            throw new BadRequestException("YouTube import was interrupted. Try again.");
        } catch (Exception e) {
            throw new BadRequestException("Could not reach YouTube: " + e.getMessage());
        }
    }

    private Set<String> knownIds(List<String> ids) {
        String marks = String.join(",", ids.stream().map(i -> "?").toList());
        return new HashSet<>(jdbc.queryForList(
                "select youtube_id from youtube_imports where youtube_id in (" + marks + ")",
                String.class, ids.toArray()));
    }

    private void remember(String id, String kind) {
        jdbc.update("insert into youtube_imports (youtube_id, kind) values (?, ?) on conflict do nothing", id, kind);
    }

    private String uniqueVideoSlug(String title, String youtubeId) {
        String base = Slugs.from(title);
        if (base.length() < 3) base = "video-" + Slugs.from(youtubeId);
        String slug = base;
        int n = 2;
        while (videos.existsBySlug(slug)) slug = base + "-" + n++;
        return slug;
    }

    private static int durationSeconds(String iso) {
        try {
            return iso == null || iso.isEmpty() ? 0 : (int) Duration.parse(iso).getSeconds();
        } catch (Exception e) {
            return 0; // e.g. "P1DT2H" for very long streams is still parsed; anything odd counts as unknown
        }
    }

    private static OffsetDateTime parseTime(String s) {
        try {
            return s == null ? OffsetDateTime.now(ZoneOffset.UTC) : OffsetDateTime.parse(s);
        } catch (Exception e) {
            return OffsetDateTime.now(ZoneOffset.UTC);
        }
    }

    private static String clip(String s, int max) {
        return s.length() <= max ? s : s.substring(0, max);
    }

    private static String enc(String s) {
        return URLEncoder.encode(s, StandardCharsets.UTF_8);
    }
}
