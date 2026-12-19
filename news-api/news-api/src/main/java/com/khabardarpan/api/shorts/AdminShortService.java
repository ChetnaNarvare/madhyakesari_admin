package com.khabardarpan.api.shorts;

import com.khabardarpan.api.article.Article;
import com.khabardarpan.api.article.ArticleRepository;
import com.khabardarpan.api.audit.AuditService;
import com.khabardarpan.api.auth.CurrentUser;
import com.khabardarpan.api.common.BadRequestException;
import com.khabardarpan.api.common.CacheService;
import com.khabardarpan.api.common.ContentStatus;
import com.khabardarpan.api.common.DisplayStatus;
import com.khabardarpan.api.common.NotFoundException;
import com.khabardarpan.api.common.YouTubeIds;
import com.khabardarpan.api.shorts.ShortAdminDtos.ShortRequest;
import com.khabardarpan.api.shorts.ShortAdminDtos.ShortRow;
import java.time.OffsetDateTime;
import java.util.List;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@Transactional
public class AdminShortService {

    private final ShortRepository shorts;
    private final ArticleRepository articles;
    private final CacheService cache;
    private final AuditService audit;

    public AdminShortService(ShortRepository shorts, ArticleRepository articles, CacheService cache,
                             AuditService audit) {
        this.shorts = shorts;
        this.articles = articles;
        this.cache = cache;
        this.audit = audit;
    }

    /** In feed order: lowest sortOrder first, then newest. */
    @Transactional(readOnly = true)
    public List<ShortRow> list() {
        return shorts.findAll(Sort.by(Sort.Order.asc("sortOrder"), Sort.Order.desc("id"))).stream()
                .map(ShortRow::from).toList();
    }

    public ShortRow create(ShortRequest req, CurrentUser me) {
        ShortItem s = new ShortItem(req.title().trim());
        apply(s, req);
        s = shorts.save(s);
        audit.log(me.id(), "CREATE", "short", s.getId());
        cache.clearPublicCaches();
        return ShortRow.from(s);
    }

    public ShortRow update(Long id, ShortRequest req, CurrentUser me) {
        ShortItem s = find(id);
        apply(s, req);
        audit.log(me.id(), "UPDATE", "short", id);
        cache.clearPublicCaches();
        return ShortRow.from(s);
    }

    public void delete(Long id, CurrentUser me) {
        shorts.delete(find(id));
        audit.log(me.id(), "DELETE", "short", id);
        cache.clearPublicCaches();
    }

    private void apply(ShortItem s, ShortRequest req) {
        String youtubeId = YouTubeIds.parse(req.youtube());
        Article article = req.articleId() == null ? null
                : articles.findById(req.articleId()).orElseThrow(() -> new BadRequestException("Story not found."));
        if (youtubeId == null && article == null) {
            throw new BadRequestException("Add a YouTube Shorts link or link a story.");
        }
        s.setTitle(req.title().trim());
        s.setYoutubeId(youtubeId);
        s.setArticle(article);
        // A card without a video uses the linked story's photo.
        s.setImage(youtubeId == null && article != null ? article.getFeaturedImage() : null);
        s.setSortOrder(req.sortOrder() == null ? 0 : req.sortOrder());
        s.setExpiresAt(req.expiresAt());

        ContentStatus status = DisplayStatus.toStored(req.status());
        if (status == ContentStatus.PUBLISHED && req.publishedAt() == null && s.getPublishedAt() == null) {
            s.setPublishedAt(OffsetDateTime.now());
        } else if (req.publishedAt() != null) {
            s.setPublishedAt(req.publishedAt());
        }
        s.setStatus(status);
    }

    private ShortItem find(Long id) {
        return shorts.findById(id).orElseThrow(() -> new NotFoundException("Short not found: " + id));
    }
}
