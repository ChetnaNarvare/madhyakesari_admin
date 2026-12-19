package com.khabardarpan.api.media;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

/**
 * One uploaded image. The url points at storage (local disk in dev, Cloudflare R2 or S3 later),
 * so changing storage only changes how urls are produced, not this table.
 */
@Entity
@Table(name = "media")
public class Media {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    private String url;
    private String thumbUrl;
    private String altText;
    private String caption;
    private String credit;
    private Integer width;
    private Integer height;
    @Column(name = "uploaded_by")
    private Long uploadedBy;

    protected Media() {}

    public Media(String url, String thumbUrl, String altText, String credit, Integer width, Integer height,
                 Long uploadedBy) {
        this.url = url;
        this.thumbUrl = thumbUrl;
        this.altText = altText;
        this.credit = credit;
        this.width = width;
        this.height = height;
        this.uploadedBy = uploadedBy;
    }

    public Long getId() { return id; }
    public String getUrl() { return url; }
    public String getThumbUrl() { return thumbUrl; }
    public String getAltText() { return altText; }
    public String getCaption() { return caption; }
    public String getCredit() { return credit; }
    public Integer getWidth() { return width; }
    public Integer getHeight() { return height; }

    public Long getUploadedBy() { return uploadedBy; }

    public void setAltText(String altText) { this.altText = altText; }
    public void setCredit(String credit) { this.credit = credit; }
}
