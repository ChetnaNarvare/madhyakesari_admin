package com.khabardarpan.api.shorts;

import com.khabardarpan.api.common.ContentStatus;
import com.khabardarpan.api.common.DisplayStatus;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import java.time.OffsetDateTime;

public final class ShortAdminDtos {

    private ShortAdminDtos() {}

    /**
     * youtube: a YouTube Shorts link or ID (plays as a video). articleId: optional linked story
     * ("read full story" button). At least one of the two is needed.
     */
    public record ShortRequest(
            @NotBlank(message = "Headline is required") @Size(max = 300) String title,
            String youtube,
            Long articleId,
            Integer sortOrder,
            @NotNull ContentStatus status,
            OffsetDateTime publishedAt,
            OffsetDateTime expiresAt) {}

    public record ShortRow(Long id, String title, String youtubeId, Long articleId, String articleTitle,
                           String imageUrl, int sortOrder, String status, OffsetDateTime publishedAt,
                           OffsetDateTime expiresAt) {

        public static ShortRow from(ShortItem s) {
            return new ShortRow(s.getId(), s.getTitle(), s.getYoutubeId(),
                    s.getArticle() == null ? null : s.getArticle().getId(),
                    s.getArticle() == null ? null : s.getArticle().getTitle(),
                    s.getImage() == null ? null : s.getImage().getThumbUrl(),
                    s.getSortOrder(), DisplayStatus.of(s.getStatus(), s.getPublishedAt()),
                    s.getPublishedAt(), s.getExpiresAt());
        }
    }
}
