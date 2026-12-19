package com.khabardarpan.api.video;

import com.khabardarpan.api.category.Category;
import com.khabardarpan.api.common.ContentStatus;
import com.khabardarpan.api.media.Media;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;
import java.time.OffsetDateTime;

/** A video story. v1 plays YouTube embeds (youtubeId); videoUrl is for self-hosted files later. */
@Entity
@Table(name = "videos")
public class Video {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    private String slug;
    private String title;
    private String description;
    private String youtubeId;
    private String videoUrl;
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "thumbnail_id")
    private Media thumbnail;
    private Integer durationSec;
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "category_id")
    private Category category;
    @Enumerated(EnumType.STRING)
    private ContentStatus status;
    private OffsetDateTime publishedAt;

    protected Video() {}

    public Video(String title) {
        this.title = title;
        this.status = ContentStatus.DRAFT;
    }

    public Long getId() { return id; }
    public String getSlug() { return slug; }
    public String getTitle() { return title; }
    public String getDescription() { return description; }
    public String getYoutubeId() { return youtubeId; }
    public String getVideoUrl() { return videoUrl; }
    public Media getThumbnail() { return thumbnail; }
    public Integer getDurationSec() { return durationSec; }
    public Category getCategory() { return category; }
    public ContentStatus getStatus() { return status; }
    public OffsetDateTime getPublishedAt() { return publishedAt; }

    public void setSlug(String slug) { this.slug = slug; }
    public void setTitle(String title) { this.title = title; }
    public void setDescription(String description) { this.description = description; }
    public void setYoutubeId(String youtubeId) { this.youtubeId = youtubeId; }
    public void setDurationSec(Integer durationSec) { this.durationSec = durationSec; }
    public void setCategory(Category category) { this.category = category; }
    public void setStatus(ContentStatus status) { this.status = status; }
    public void setPublishedAt(OffsetDateTime publishedAt) { this.publishedAt = publishedAt; }
}
