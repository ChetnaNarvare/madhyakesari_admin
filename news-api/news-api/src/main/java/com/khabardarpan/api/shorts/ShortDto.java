package com.khabardarpan.api.shorts;

import com.khabardarpan.api.common.ImageDto;
import java.time.OffsetDateTime;

/**
 * youtubeId set = play this YouTube Short. articleSlug set = show a "read full story" button.
 */
public record ShortDto(Long id, String title, String youtubeId, ImageDto image, String articleSlug,
                       OffsetDateTime publishedAt) {

    public static ShortDto from(ShortItem s) {
        return new ShortDto(s.getId(), s.getTitle(), s.getYoutubeId(), ImageDto.from(s.getImage()),
                s.getArticle() == null ? null : s.getArticle().getSlug(), s.getPublishedAt());
    }
}
