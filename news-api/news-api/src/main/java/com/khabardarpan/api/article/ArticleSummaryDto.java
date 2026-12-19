package com.khabardarpan.api.article;

import com.khabardarpan.api.category.CategoryRef;
import com.khabardarpan.api.common.ImageDto;
import java.time.OffsetDateTime;

/** What every article card on the site needs. */
public record ArticleSummaryDto(Long id, String slug, String title, String summary, CategoryRef category,
                                ImageDto image, OffsetDateTime publishedAt, boolean live, boolean breaking) {

    public static ArticleSummaryDto from(Article a) {
        return new ArticleSummaryDto(a.getId(), a.getSlug(), a.getTitle(), a.getSummary(),
                CategoryRef.from(a.getCategory()), ImageDto.from(a.getFeaturedImage()),
                a.getPublishedAt(), a.isLive(), a.isBreaking());
    }
}
