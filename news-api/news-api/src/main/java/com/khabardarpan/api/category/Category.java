package com.khabardarpan.api.category;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;

/** A section such as मध्य प्रदेश; parent is set for city sub-categories such as भोपाल. */
@Entity
@Table(name = "categories")
public class Category {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    private String slug;
    private String nameHi;
    private String nameEn;
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "parent_id")
    private Category parent;
    private int sortOrder;
    private boolean showInNav;
    @Column(name = "is_active")
    private boolean active;

    protected Category() {}

    public Category(String slug, String nameHi) {
        this.slug = slug;
        this.nameHi = nameHi;
        this.showInNav = true;
        this.active = true;
    }

    public Long getId() { return id; }
    public String getSlug() { return slug; }
    public String getNameHi() { return nameHi; }
    public String getNameEn() { return nameEn; }
    public Category getParent() { return parent; }
    public int getSortOrder() { return sortOrder; }
    public boolean isShowInNav() { return showInNav; }
    public boolean isActive() { return active; }

    public void setSlug(String slug) { this.slug = slug; }
    public void setNameHi(String nameHi) { this.nameHi = nameHi; }
    public void setNameEn(String nameEn) { this.nameEn = nameEn; }
    public void setParent(Category parent) { this.parent = parent; }
    public void setSortOrder(int sortOrder) { this.sortOrder = sortOrder; }
    public void setShowInNav(boolean showInNav) { this.showInNav = showInNav; }
    public void setActive(boolean active) { this.active = active; }
}
