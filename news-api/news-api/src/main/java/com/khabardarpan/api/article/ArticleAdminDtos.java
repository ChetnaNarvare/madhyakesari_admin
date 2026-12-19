package com.khabardarpan.api.article;

import com.khabardarpan.api.common.ContentStatus;
import com.khabardarpan.api.common.DisplayStatus;
import com.khabardarpan.api.media.MediaDto;
import com.khabardarpan.api.tag.Tag;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import java.time.OffsetDateTime;
import java.util.List;

/** Shapes used by the admin panel's article screens. */
public final class ArticleAdminDtos {

    private ArticleAdminDtos() {}

    /**
     * What the editor sends when saving. status: DRAFT, IN_REVIEW, PUBLISHED or ARCHIVED.
     * PUBLISHED with a future publishedAt = scheduled. slug may be empty (it's generated).
     */
    public record ArticleRequest(
            @NotBlank(message = "Headline is required") @Size(max = 300) String title,
            @Size(max = 200) String slug,
            @Size(max = 1000) String summary,
            String body,
            @NotNull(message = "Choose a category") Long categoryId,
            Long authorId,
            Long imageId,
            @NotNull ContentStatus status,
            OffsetDateTime publishedAt,
            boolean live,
            boolean breaking,
            boolean featured,
            @Size(max = 300) String seoTitle,
            @Size(max = 500) String seoDescription,
            @Size(max = 500) String focusKeywords,
            List<@Size(max = 60) String> tags,
            @jakarta.validation.constraints.Min(value = 0, message = "Priority must be 0 to 10")
            @jakarta.validation.constraints.Max(value = 10, message = "Priority must be 0 to 10") Integer priority) {}

    /** One line in the articles list. */
    public record ArticleRow(Long id, String slug, String title, String status, Long categoryId, String categoryName,
                             Long authorId, String authorName, String thumbUrl, OffsetDateTime publishedAt,
                             OffsetDateTime updatedAt, long viewCount, boolean live, boolean breaking,
                             boolean featured, int priority) {

        public static ArticleRow from(Article a) {
            return new ArticleRow(a.getId(), a.getSlug(), a.getTitle(),
                    DisplayStatus.of(a.getStatus(), a.getPublishedAt()),
                    a.getCategory().getId(), a.getCategory().getNameHi(),
                    a.getAuthor() == null ? null : a.getAuthor().getId(),
                    a.getAuthor() == null ? null : a.getAuthor().getName(),
                    a.getFeaturedImage() == null ? null : a.getFeaturedImage().getThumbUrl(),
                    a.getPublishedAt(), a.getUpdatedAt(), a.getViewCount(),
                    a.isLive(), a.isBreaking(), a.isFeatured(), a.getPriority());
        }
    }

    /** Everything the editor needs to open an existing article. */
    public record ArticleDetail(Long id, String slug, String title, String summary, String body,
                                Long categoryId, String categoryName, Long authorId, String authorName,
                                MediaDto image, String status, OffsetDateTime publishedAt,
                                boolean live, boolean breaking, boolean featured,
                                String seoTitle, String seoDescription, String focusKeywords,
                                List<String> tags, long viewCount, OffsetDateTime createdAt,
                                OffsetDateTime updatedAt, int priority) {

        public static ArticleDetail from(Article a) {
            return new ArticleDetail(a.getId(), a.getSlug(), a.getTitle(), a.getSummary(), a.getBody(),
                    a.getCategory().getId(), a.getCategory().getNameHi(),
                    a.getAuthor() == null ? null : a.getAuthor().getId(),
                    a.getAuthor() == null ? null : a.getAuthor().getName(),
                    MediaDto.from(a.getFeaturedImage()),
                    DisplayStatus.of(a.getStatus(), a.getPublishedAt()), a.getPublishedAt(),
                    a.isLive(), a.isBreaking(), a.isFeatured(),
                    a.getSeoTitle(), a.getSeoDescription(), a.getFocusKeywords(),
                    a.getTags().stream().map(Tag::getName).toList(),
                    a.getViewCount(), a.getCreatedAt(), a.getUpdatedAt(), a.getPriority());
        }
    }
}
