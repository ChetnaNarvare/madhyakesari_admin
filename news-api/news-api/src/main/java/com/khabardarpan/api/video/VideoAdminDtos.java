package com.khabardarpan.api.video;

import com.khabardarpan.api.common.ContentStatus;
import com.khabardarpan.api.common.DisplayStatus;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.PositiveOrZero;
import jakarta.validation.constraints.Size;
import java.time.OffsetDateTime;

public final class VideoAdminDtos {

    private VideoAdminDtos() {}

    /** youtube: the full YouTube link or just the 11-character ID. */
    public record VideoRequest(
            @NotBlank(message = "Headline is required") @Size(max = 300) String title,
            @Size(max = 200) String slug,
            String description,
            @NotBlank(message = "YouTube link is required") String youtube,
            Long categoryId,
            @PositiveOrZero Integer durationSec,
            @NotNull ContentStatus status,
            OffsetDateTime publishedAt) {}

    public record VideoRow(Long id, String slug, String title, String description, String youtubeId,
                           Long categoryId, String categoryName, Integer durationSec, String status,
                           OffsetDateTime publishedAt) {

        public static VideoRow from(Video v) {
            return new VideoRow(v.getId(), v.getSlug(), v.getTitle(), v.getDescription(), v.getYoutubeId(),
                    v.getCategory() == null ? null : v.getCategory().getId(),
                    v.getCategory() == null ? null : v.getCategory().getNameHi(),
                    v.getDurationSec(), DisplayStatus.of(v.getStatus(), v.getPublishedAt()), v.getPublishedAt());
        }
    }
}
