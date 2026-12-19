package com.khabardarpan.api.article;

import com.khabardarpan.api.article.ArticleAdminDtos.ArticleDetail;
import com.khabardarpan.api.article.ArticleAdminDtos.ArticleRequest;
import com.khabardarpan.api.article.ArticleAdminDtos.ArticleRow;
import com.khabardarpan.api.audit.AuditService;
import com.khabardarpan.api.auth.CurrentUser;
import com.khabardarpan.api.category.Category;
import com.khabardarpan.api.category.CategoryRepository;
import com.khabardarpan.api.common.BadRequestException;
import com.khabardarpan.api.common.CacheService;
import com.khabardarpan.api.common.ContentStatus;
import com.khabardarpan.api.common.DisplayStatus;
import com.khabardarpan.api.common.ForbiddenException;
import com.khabardarpan.api.common.NotFoundException;
import com.khabardarpan.api.common.PageResponse;
import com.khabardarpan.api.common.Slugs;
import com.khabardarpan.api.media.MediaRepository;
import com.khabardarpan.api.tag.Tag;
import com.khabardarpan.api.tag.TagRepository;
import com.khabardarpan.api.user.User;
import com.khabardarpan.api.user.UserRepository;
import jakarta.persistence.criteria.Predicate;
import java.time.OffsetDateTime;
import java.util.ArrayList;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Locale;
import java.util.Set;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Sort;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * Article rules:
 *  - Reporters write drafts and send them for review (IN_REVIEW). They can only edit their own
 *    stories that aren't published yet, and can't set Live / Breaking / Featured.
 *  - Editors and admins can publish, schedule, edit anyone's story; delete too.
 *  - Every save clears the public caches so the site updates right away.
 */
@Service
@Transactional
public class AdminArticleService {

    private final ArticleRepository articles;
    private final CategoryRepository categories;
    private final UserRepository users;
    private final MediaRepository media;
    private final TagRepository tags;
    private final CacheService cache;
    private final AuditService audit;

    public AdminArticleService(ArticleRepository articles, CategoryRepository categories, UserRepository users,
                               MediaRepository media, TagRepository tags, CacheService cache, AuditService audit) {
        this.articles = articles;
        this.categories = categories;
        this.users = users;
        this.media = media;
        this.tags = tags;
        this.cache = cache;
        this.audit = audit;
    }

    /**
     * status filter: ALL, DRAFT, IN_REVIEW, PUBLISHED (live now), SCHEDULED, ARCHIVED.
     * mine = only the caller's own articles.
     */
    @Transactional(readOnly = true)
    public PageResponse<ArticleRow> list(String q, String status, Long categoryId, boolean mine, CurrentUser me,
                                         int page, int size) {
        OffsetDateTime now = OffsetDateTime.now();
        String filter = status == null ? "ALL" : status.trim().toUpperCase(Locale.ROOT);
        Specification<Article> spec = (root, query, cb) -> {
            List<Predicate> where = new ArrayList<>();
            if (q != null && !q.isBlank()) {
                String like = "%" + q.trim().toLowerCase(Locale.ROOT) + "%";
                where.add(cb.or(cb.like(cb.lower(root.<String>get("title")), like),
                        cb.like(cb.lower(root.<String>get("slug")), like)));
            }
            if (categoryId != null) where.add(cb.equal(root.get("category").get("id"), categoryId));
            if (mine) where.add(cb.equal(root.get("author").get("id"), me.id()));
            switch (filter) {
                case "ALL" -> { }
                case "PUBLISHED" -> {
                    where.add(cb.equal(root.get("status"), ContentStatus.PUBLISHED));
                    where.add(cb.lessThanOrEqualTo(root.<OffsetDateTime>get("publishedAt"), now));
                }
                case "SCHEDULED" -> {
                    where.add(cb.equal(root.get("status"), ContentStatus.PUBLISHED));
                    where.add(cb.greaterThan(root.<OffsetDateTime>get("publishedAt"), now));
                }
                default -> where.add(cb.equal(root.get("status"), parseStatus(filter)));
            }
            return cb.and(where.toArray(Predicate[]::new));
        };
        var result = articles.findAll(spec, PageRequest.of(page, size, Sort.by(Sort.Order.desc("updatedAt"))));
        return PageResponse.from(result, ArticleRow::from);
    }

    @Transactional(readOnly = true)
    public ArticleDetail get(Long id) {
        return ArticleDetail.from(find(id));
    }

    public ArticleDetail create(ArticleRequest req, CurrentUser me) {
        Article a = new Article(req.title().trim(), category(req.categoryId()));
        apply(a, req, me, true);
        a = articles.save(a);
        audit.log(me.id(), "CREATE", "article", a.getId());
        cache.clearPublicCaches();
        return ArticleDetail.from(a);
    }

    public ArticleDetail update(Long id, ArticleRequest req, CurrentUser me) {
        Article a = find(id);
        if (!me.canPublish()) {
            boolean own = a.getAuthor() != null && a.getAuthor().getId().equals(me.id());
            if (!own) throw new ForbiddenException("Reporters can only edit their own stories.");
            if (a.getStatus() == ContentStatus.PUBLISHED) {
                throw new ForbiddenException("Only editors can change a published story.");
            }
        }
        apply(a, req, me, false);
        audit.log(me.id(), a.getStatus() == ContentStatus.PUBLISHED ? "PUBLISH" : "UPDATE", "article", a.getId());
        cache.clearPublicCaches();
        return ArticleDetail.from(a);
    }

    public void delete(Long id, CurrentUser me) {
        if (!me.canPublish()) throw new ForbiddenException("Only editors and admins can delete stories.");
        Article a = find(id);
        articles.delete(a);
        audit.log(me.id(), "DELETE", "article", id);
        cache.clearPublicCaches();
    }

    // ---------- internals ----------

    private void apply(Article a, ArticleRequest req, CurrentUser me, boolean isNew) {
        ContentStatus status = DisplayStatus.toStored(req.status());
        if (!me.canPublish() && status != ContentStatus.DRAFT && status != ContentStatus.IN_REVIEW) {
            throw new ForbiddenException("Reporters cannot publish directly. Choose 'Send for review'.");
        }

        a.setTitle(req.title().trim());
        // Keep an existing web address unless a new slug was typed, so old links keep working.
        boolean keepSlug = !isNew && (req.slug() == null || req.slug().isBlank()) && a.getSlug() != null;
        if (!keepSlug) {
            a.setSlug(uniqueSlug(Slugs.pick(req.slug(), req.title(), "khabar"), isNew ? null : a.getId()));
        }
        a.setSummary(blankToNull(req.summary()));
        a.setBody(req.body() == null ? "" : req.body());
        a.setCategory(category(req.categoryId()));
        a.setFeaturedImage(req.imageId() == null ? null
                : media.findById(req.imageId()).orElseThrow(() -> new BadRequestException("Photo not found.")));
        a.setSeoTitle(blankToNull(req.seoTitle()));
        a.setSeoDescription(blankToNull(req.seoDescription()));
        a.setFocusKeywords(blankToNull(req.focusKeywords()));
        a.setPriority(req.priority() == null ? 0 : Math.max(0, Math.min(10, req.priority())));
        a.setTags(resolveTags(req.tags()));

        // Author: editors may assign anyone; reporters are always the author of their own stories.
        if (me.canPublish() && req.authorId() != null) {
            a.setAuthor(user(req.authorId()));
        } else if (isNew) {
            a.setAuthor(user(me.id()));
        }

        // Flags only editors can change.
        if (me.canPublish()) {
            a.setLive(req.live());
            a.setBreaking(req.breaking());
            a.setFeatured(req.featured());
        }

        // Publish time: a date in the future means "scheduled".
        if (status == ContentStatus.PUBLISHED) {
            if (req.publishedAt() != null) {
                a.setPublishedAt(req.publishedAt());
            } else if (a.getPublishedAt() == null || a.getStatus() != ContentStatus.PUBLISHED) {
                a.setPublishedAt(OffsetDateTime.now());
            }
        } else if (req.publishedAt() != null) {
            a.setPublishedAt(req.publishedAt());
        }
        a.setStatus(status);
    }

    private Set<Tag> resolveTags(List<String> names) {
        Set<Tag> result = new LinkedHashSet<>();
        if (names == null) return result;
        for (String raw : names) {
            if (raw == null || raw.isBlank()) continue;
            String name = raw.trim();
            String slug = name.toLowerCase(Locale.ROOT).replaceAll("\\s+", "-");
            if (slug.length() > 120) slug = slug.substring(0, 120);
            String finalSlug = slug;
            result.add(tags.findBySlug(slug).orElseGet(() -> tags.save(new Tag(finalSlug, name))));
        }
        return result;
    }

    private String uniqueSlug(String base, Long currentId) {
        String slug = base;
        int n = 2;
        while (currentId == null ? articles.existsBySlug(slug) : articles.existsBySlugAndIdNot(slug, currentId)) {
            slug = base + "-" + n++;
        }
        return slug;
    }

    private Article find(Long id) {
        return articles.findById(id).orElseThrow(() -> new NotFoundException("Story not found: " + id));
    }

    private Category category(Long id) {
        return categories.findById(id).orElseThrow(() -> new BadRequestException("Category not found."));
    }

    private User user(Long id) {
        return users.findById(id).orElseThrow(() -> new BadRequestException("Author not found."));
    }

    private static ContentStatus parseStatus(String s) {
        try {
            return ContentStatus.valueOf(s);
        } catch (IllegalArgumentException e) {
            throw new BadRequestException("Unknown status: " + s);
        }
    }

    private static String blankToNull(String s) {
        return s == null || s.isBlank() ? null : s.trim();
    }
}
