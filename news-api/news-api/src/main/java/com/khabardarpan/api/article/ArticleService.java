package com.khabardarpan.api.article;

import com.khabardarpan.api.category.Category;
import com.khabardarpan.api.category.CategoryService;
import com.khabardarpan.api.common.NotFoundException;
import com.khabardarpan.api.common.PageResponse;
import com.khabardarpan.api.config.NewsProperties;
import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import java.util.List;
import org.springframework.cache.annotation.Cacheable;
import org.springframework.data.domain.PageRequest;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@Transactional(readOnly = true)
public class ArticleService {

    private final ArticleRepository repo;
    private final CategoryService categories;
    private final NewsProperties props;

    public ArticleService(ArticleRepository repo, CategoryService categories, NewsProperties props) {
        this.repo = repo;
        this.categories = categories;
        this.props = props;
    }

    @Cacheable(cacheNames = "latest", key = "#size")
    public List<ArticleSummaryDto> latest(int size) {
        return summaries(repo.findLatest(now(), PageRequest.of(0, size)));
    }

    @Cacheable(cacheNames = "breaking", key = "#size")
    public List<ArticleSummaryDto> breaking(int size) {
        return summaries(repo.findBreaking(now(), PageRequest.of(0, size)));
    }

    /** Most read within the trending window; falls back to latest when there's too little data. */
    @Cacheable(cacheNames = "trending", key = "#size")
    public List<ArticleSummaryDto> trending(int size) {
        OffsetDateTime now = now();
        List<Article> found = repo.findTrending(now, now.minusHours(props.trendingWindowHours()),
                PageRequest.of(0, size));
        return found.isEmpty() ? latest(size) : summaries(found);
    }

    /** The home page lead: the newest story marked featured, else simply the newest story. */
    public ArticleSummaryDto lead() {
        List<Article> featured = repo.findFeatured(now(), PageRequest.of(0, 1));
        List<Article> pick = featured.isEmpty() ? repo.findLatest(now(), PageRequest.of(0, 1)) : featured;
        return pick.isEmpty() ? null : ArticleSummaryDto.from(pick.get(0));
    }

    @Cacheable(cacheNames = "categoryArticles", key = "#slug + ':' + #page + ':' + #size")
    public PageResponse<ArticleSummaryDto> byCategory(String slug, int page, int size) {
        Category category = categories.requireBySlug(slug);
        return PageResponse.from(
                repo.findInCategories(categories.idsIncludingChildren(category), now(), PageRequest.of(page, size)),
                ArticleSummaryDto::from);
    }

    @Cacheable(cacheNames = "article", key = "#slug")
    public ArticleDetailDto bySlug(String slug) {
        Article a = repo.findVisibleBySlug(slug, now())
                .orElseThrow(() -> new NotFoundException("Article not found: " + slug));
        List<ArticleSummaryDto> related = summaries(
                repo.findRelated(a.getCategory().getId(), a.getId(), now(), PageRequest.of(0, 3)));
        return ArticleDetailDto.from(a, related);
    }

    public PageResponse<ArticleSummaryDto> search(String q, int page, int size) {
        String query = q.trim();
        String like = query.replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_");
        return PageResponse.from(repo.search(query, like, PageRequest.of(page, size)), ArticleSummaryDto::from);
    }

    /** Counts a page view. Not cached; trending picks it up within a minute. */
    @Transactional
    public void recordView(String slug) {
        if (repo.incrementViews(slug, now()) == 0) {
            throw new NotFoundException("Article not found: " + slug);
        }
    }

    private static List<ArticleSummaryDto> summaries(List<Article> articles) {
        return articles.stream().map(ArticleSummaryDto::from).toList();
    }

    private static OffsetDateTime now() {
        return OffsetDateTime.now(ZoneOffset.UTC);
    }
}
