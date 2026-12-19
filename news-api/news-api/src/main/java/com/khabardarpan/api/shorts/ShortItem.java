package com.khabardarpan.api.shorts;

import com.khabardarpan.api.article.Article;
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

/**
 * A card in the shorts feed: a YouTube Short (youtubeId set) or a picture + headline card.
 * Named ShortItem because "Short" clashes with java.lang.Short.
 */
@Entity
@Table(name = "shorts")
public class ShortItem {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "article_id")
    private Article article;
    private String title;
    private String youtubeId;
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "image_id")
    private Media image;
    private int sortOrder;
    @Enumerated(EnumType.STRING)
    private ContentStatus status;
    private OffsetDateTime publishedAt;
    private OffsetDateTime expiresAt;

    protected ShortItem() {}

    public ShortItem(String title) {
        this.title = title;
        this.status = ContentStatus.DRAFT;
    }

    public Long getId() { return id; }
    public Article getArticle() { return article; }
    public String getTitle() { return title; }
    public String getYoutubeId() { return youtubeId; }
    public Media getImage() { return image; }
    public int getSortOrder() { return sortOrder; }
    public ContentStatus getStatus() { return status; }
    public OffsetDateTime getPublishedAt() { return publishedAt; }
    public OffsetDateTime getExpiresAt() { return expiresAt; }

    public void setArticle(Article article) { this.article = article; }
    public void setTitle(String title) { this.title = title; }
    public void setYoutubeId(String youtubeId) { this.youtubeId = youtubeId; }
    public void setImage(Media image) { this.image = image; }
    public void setSortOrder(int sortOrder) { this.sortOrder = sortOrder; }
    public void setStatus(ContentStatus status) { this.status = status; }
    public void setPublishedAt(OffsetDateTime publishedAt) { this.publishedAt = publishedAt; }
    public void setExpiresAt(OffsetDateTime expiresAt) { this.expiresAt = expiresAt; }
}
