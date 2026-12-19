package com.khabardarpan.api.article;

import com.khabardarpan.api.category.CategoryRef;
import com.khabardarpan.api.common.ImageDto;
import com.khabardarpan.api.tag.TagDto;
import com.khabardarpan.api.user.AuthorDto;
import java.time.OffsetDateTime;
import java.util.List;

/** Everything the article page needs in one response, including related stories. */
public record ArticleDetailDto(Long id, String slug, String title, String summary, String body,
                               CategoryRef category, ImageDto image, AuthorDto author, List<TagDto> tags,
                               OffsetDateTime publishedAt, OffsetDateTime updatedAt, boolean live, boolean breaking,
                               String seoTitle, String seoDescription, List<ArticleSummaryDto> related) {

    public static ArticleDetailDto from(Article a, List<ArticleSummaryDto> related) {
        return new ArticleDetailDto(a.getId(), a.getSlug(), a.getTitle(), a.getSummary(), a.getBody(),
                CategoryRef.from(a.getCategory()), ImageDto.from(a.getFeaturedImage()),
                AuthorDto.from(a.getAuthor()), a.getTags().stream().map(TagDto::from).toList(),
                a.getPublishedAt(), a.getUpdatedAt(), a.isLive(), a.isBreaking(),
                a.getSeoTitle() != null ? a.getSeoTitle() : a.getTitle(),
                a.getSeoDescription() != null ? a.getSeoDescription() : a.getSummary(),
                related);
    }
}
