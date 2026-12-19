package com.khabardarpan.api.video;

import com.khabardarpan.api.audit.AuditService;
import com.khabardarpan.api.auth.CurrentUser;
import com.khabardarpan.api.category.CategoryRepository;
import com.khabardarpan.api.common.BadRequestException;
import com.khabardarpan.api.common.CacheService;
import com.khabardarpan.api.common.ContentStatus;
import com.khabardarpan.api.common.DisplayStatus;
import com.khabardarpan.api.common.NotFoundException;
import com.khabardarpan.api.common.PageResponse;
import com.khabardarpan.api.common.Slugs;
import com.khabardarpan.api.common.YouTubeIds;
import com.khabardarpan.api.video.VideoAdminDtos.VideoRequest;
import com.khabardarpan.api.video.VideoAdminDtos.VideoRow;
import java.time.OffsetDateTime;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@Transactional
public class AdminVideoService {

    private final VideoRepository videos;
    private final CategoryRepository categories;
    private final CacheService cache;
    private final AuditService audit;

    public AdminVideoService(VideoRepository videos, CategoryRepository categories, CacheService cache,
                             AuditService audit) {
        this.videos = videos;
        this.categories = categories;
        this.cache = cache;
        this.audit = audit;
    }

    @Transactional(readOnly = true)
    public PageResponse<VideoRow> list(int page, int size) {
        return PageResponse.from(videos.findAll(PageRequest.of(page, size, Sort.by(Sort.Order.desc("id")))),
                VideoRow::from);
    }

    public VideoRow create(VideoRequest req, CurrentUser me) {
        Video v = new Video(req.title().trim());
        apply(v, req, true);
        v = videos.save(v);
        audit.log(me.id(), "CREATE", "video", v.getId());
        cache.clearPublicCaches();
        return VideoRow.from(v);
    }

    public VideoRow update(Long id, VideoRequest req, CurrentUser me) {
        Video v = find(id);
        apply(v, req, false);
        audit.log(me.id(), "UPDATE", "video", id);
        cache.clearPublicCaches();
        return VideoRow.from(v);
    }

    public void delete(Long id, CurrentUser me) {
        videos.delete(find(id));
        audit.log(me.id(), "DELETE", "video", id);
        cache.clearPublicCaches();
    }

    private void apply(Video v, VideoRequest req, boolean isNew) {
        v.setTitle(req.title().trim());
        // Keep an existing web address unless a new slug was typed, so old links keep working.
        if (!isNew && (req.slug() == null || req.slug().isBlank()) && v.getSlug() != null) {
            applyRest(v, req);
            return;
        }
        String base = Slugs.pick(req.slug(), req.title(), "video");
        String slug = base;
        int n = 2;
        while (isNew ? videos.existsBySlug(slug) : videos.existsBySlugAndIdNot(slug, v.getId())) {
            slug = base + "-" + n++;
        }
        v.setSlug(slug);
        applyRest(v, req);
    }

    private void applyRest(Video v, VideoRequest req) {
        v.setDescription(req.description() == null || req.description().isBlank() ? null : req.description().trim());
        v.setYoutubeId(YouTubeIds.parse(req.youtube()));
        v.setCategory(req.categoryId() == null ? null
                : categories.findById(req.categoryId()).orElseThrow(() -> new BadRequestException("Category not found.")));
        v.setDurationSec(req.durationSec());

        ContentStatus status = DisplayStatus.toStored(req.status());
        if (status == ContentStatus.PUBLISHED && req.publishedAt() == null && v.getPublishedAt() == null) {
            v.setPublishedAt(OffsetDateTime.now());
        } else if (req.publishedAt() != null) {
            v.setPublishedAt(req.publishedAt());
        }
        v.setStatus(status);
    }

    private Video find(Long id) {
        return videos.findById(id).orElseThrow(() -> new NotFoundException("Video not found: " + id));
    }
}
