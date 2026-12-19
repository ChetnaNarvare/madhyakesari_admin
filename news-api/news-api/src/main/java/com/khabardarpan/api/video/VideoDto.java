package com.khabardarpan.api.video;

import com.khabardarpan.api.category.CategoryRef;
import com.khabardarpan.api.common.ImageDto;
import java.time.OffsetDateTime;

public record VideoDto(Long id, String slug, String title, String description, String youtubeId, String videoUrl,
                       ImageDto thumbnail, Integer durationSec, CategoryRef category, OffsetDateTime publishedAt) {

    public static VideoDto from(Video v) {
        return new VideoDto(v.getId(), v.getSlug(), v.getTitle(), v.getDescription(), v.getYoutubeId(),
                v.getVideoUrl(), ImageDto.from(v.getThumbnail()), v.getDurationSec(),
                CategoryRef.from(v.getCategory()), v.getPublishedAt());
    }
}
