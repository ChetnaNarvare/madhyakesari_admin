package com.khabardarpan.api.home;

import com.khabardarpan.api.article.ArticleService;
import com.khabardarpan.api.article.ArticleSummaryDto;
import com.khabardarpan.api.category.CategoryRef;
import com.khabardarpan.api.category.CategoryService;
import com.khabardarpan.api.shorts.ShortService;
import com.khabardarpan.api.video.VideoService;
import java.util.List;
import org.springframework.cache.annotation.Cacheable;
import org.springframework.stereotype.Service;

@Service
public class HomeService {

    private static final int SECTION_SIZE = 5;

    private final ArticleService articles;
    private final CategoryService categories;
    private final ShortService shorts;
    private final VideoService videos;

    public HomeService(ArticleService articles, CategoryService categories, ShortService shorts, VideoService videos) {
        this.articles = articles;
        this.categories = categories;
        this.shorts = shorts;
        this.videos = videos;
    }

    @Cacheable(cacheNames = "home", key = "'home'")
    public HomeResponse home() {
        ArticleSummaryDto lead = articles.lead();
        List<ArticleSummaryDto> latest = articles.latest(11).stream()
                .filter(a -> lead == null || !a.id().equals(lead.id()))
                .limit(10)
                .toList();

        // One section per nav category, in nav order (sections with no stories are skipped).
        List<HomeResponse.Section> sections = categories.tree().stream()
                .map(c -> new HomeResponse.Section(
                        new CategoryRef(c.slug(), c.nameHi()),
                        articles.byCategory(c.slug(), 0, SECTION_SIZE).items()))
                .filter(s -> !s.articles().isEmpty())
                .toList();

        return new HomeResponse(lead, latest, articles.breaking(6), articles.trending(5),
                shorts.active(20), videos.list(0, 8).items(), sections);
    }
}
