package com.khabardarpan.api.video;

import com.khabardarpan.api.common.NotFoundException;
import com.khabardarpan.api.common.PageResponse;
import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import org.springframework.cache.annotation.Cacheable;
import org.springframework.data.domain.PageRequest;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@Transactional(readOnly = true)
public class VideoService {

    private final VideoRepository repo;

    public VideoService(VideoRepository repo) {
        this.repo = repo;
    }

    @Cacheable(cacheNames = "videos", key = "#page + ':' + #size")
    public PageResponse<VideoDto> list(int page, int size) {
        return PageResponse.from(repo.findVisible(now(), PageRequest.of(page, size)), VideoDto::from);
    }

    @Cacheable(cacheNames = "video", key = "#slug")
    public VideoDto bySlug(String slug) {
        return repo.findVisibleBySlug(slug, now())
                .map(VideoDto::from)
                .orElseThrow(() -> new NotFoundException("Video not found: " + slug));
    }

    private static OffsetDateTime now() {
        return OffsetDateTime.now(ZoneOffset.UTC);
    }
}
