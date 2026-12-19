package com.khabardarpan.api.article;

import com.khabardarpan.api.category.Category;
import com.khabardarpan.api.common.ContentStatus;
import com.khabardarpan.api.media.Media;
import com.khabardarpan.api.tag.Tag;
import com.khabardarpan.api.user.User;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.JoinTable;
import jakarta.persistence.ManyToMany;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.PrePersist;
import jakarta.persistence.PreUpdate;
import jakarta.persistence.Table;
import java.time.OffsetDateTime;
import java.util.LinkedHashSet;
import java.util.Set;

@Entity
@Table(name = "articles")
public class Article {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    private String slug;
    private String title;
    private String summary;
    /** HTML from the admin editor. */
    private String body;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "category_id")
    private Category category;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "author_id")
    private User author;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "featured_image_id")
    private Media featuredImage;

    @Enumerated(EnumType.STRING)
    private ContentStatus status;

    @Column(name = "is_live")
    private boolean live;
    @Column(name = "is_breaking")
    private boolean breaking;
    @Column(name = "is_featured")
    private boolean featured;

    private OffsetDateTime publishedAt;
    private OffsetDateTime scheduledAt;
    private long viewCount;
    private String seoTitle;
    private String seoDescription;
    private String focusKeywords;
    /** 0-10: higher shows first on home and category pages. */
    private int priority;
    private OffsetDateTime createdAt;
    private OffsetDateTime updatedAt;

    @ManyToMany(fetch = FetchType.LAZY)
    @JoinTable(name = "article_tags",
            joinColumns = @JoinColumn(name = "article_id"),
            inverseJoinColumns = @JoinColumn(name = "tag_id"))
    private Set<Tag> tags = new LinkedHashSet<>();

    protected Article() {}

    public Article(String title, Category category) {
        this.title = title;
        this.category = category;
        this.status = ContentStatus.DRAFT;
        this.body = "";
    }

    @PrePersist
    void onCreate() {
        createdAt = OffsetDateTime.now();
        updatedAt = createdAt;
        if (body == null) body = "";
    }

    @PreUpdate
    void onUpdate() {
        updatedAt = OffsetDateTime.now();
        if (body == null) body = "";
    }

    public Long getId() { return id; }
    public String getSlug() { return slug; }
    public String getTitle() { return title; }
    public String getSummary() { return summary; }
    public String getBody() { return body; }
    public Category getCategory() { return category; }
    public User getAuthor() { return author; }
    public Media getFeaturedImage() { return featuredImage; }
    public ContentStatus getStatus() { return status; }
    public boolean isLive() { return live; }
    public boolean isBreaking() { return breaking; }
    public boolean isFeatured() { return featured; }
    public OffsetDateTime getPublishedAt() { return publishedAt; }
    public OffsetDateTime getScheduledAt() { return scheduledAt; }
    public long getViewCount() { return viewCount; }
    public String getSeoTitle() { return seoTitle; }
    public String getSeoDescription() { return seoDescription; }
    public OffsetDateTime getCreatedAt() { return createdAt; }
    public OffsetDateTime getUpdatedAt() { return updatedAt; }
    public Set<Tag> getTags() { return tags; }

    public String getFocusKeywords() { return focusKeywords; }
    public int getPriority() { return priority; }

    public void setSlug(String slug) { this.slug = slug; }
    public void setTitle(String title) { this.title = title; }
    public void setSummary(String summary) { this.summary = summary; }
    public void setBody(String body) { this.body = body; }
    public void setCategory(Category category) { this.category = category; }
    public void setAuthor(User author) { this.author = author; }
    public void setFeaturedImage(Media featuredImage) { this.featuredImage = featuredImage; }
    public void setStatus(ContentStatus status) { this.status = status; }
    public void setLive(boolean live) { this.live = live; }
    public void setBreaking(boolean breaking) { this.breaking = breaking; }
    public void setFeatured(boolean featured) { this.featured = featured; }
    public void setPublishedAt(OffsetDateTime publishedAt) { this.publishedAt = publishedAt; }
    public void setSeoTitle(String seoTitle) { this.seoTitle = seoTitle; }
    public void setSeoDescription(String seoDescription) { this.seoDescription = seoDescription; }
    public void setFocusKeywords(String focusKeywords) { this.focusKeywords = focusKeywords; }
    public void setPriority(int priority) { this.priority = priority; }
    public void setTags(Set<Tag> tags) {
        this.tags.clear();
        this.tags.addAll(tags);
    }
}
