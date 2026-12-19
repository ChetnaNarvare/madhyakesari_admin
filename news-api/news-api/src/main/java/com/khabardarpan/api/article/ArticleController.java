package com.khabardarpan.api.article;

import com.khabardarpan.api.common.HttpCache;
import com.khabardarpan.api.common.PageResponse;
import com.khabardarpan.api.config.NewsProperties;
import io.swagger.v3.oas.annotations.Operation;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import java.util.List;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1")
public class ArticleController {

    private final ArticleService articles;
    private final NewsProperties props;

    public ArticleController(ArticleService articles, NewsProperties props) {
        this.articles = articles;
        this.props = props;
    }

    @Operation(summary = "Latest published articles")
    @GetMapping("/articles/latest")
    public ResponseEntity<List<ArticleSummaryDto>> latest(@RequestParam(defaultValue = "10") @Min(1) @Max(50) int size) {
        return HttpCache.publicFor(articles.latest(size), props.publicCacheSeconds());
    }

    @Operation(summary = "Most-read articles in the trending window")
    @GetMapping("/articles/trending")
    public ResponseEntity<List<ArticleSummaryDto>> trending(@RequestParam(defaultValue = "5") @Min(1) @Max(20) int size) {
        return HttpCache.publicFor(articles.trending(size), props.publicCacheSeconds());
    }

    @Operation(summary = "Full article with author, tags and 3 related stories")
    @GetMapping("/articles/{slug}")
    public ResponseEntity<ArticleDetailDto> bySlug(@PathVariable String slug) {
        return HttpCache.publicFor(articles.bySlug(slug), props.publicCacheSeconds());
    }

    @Operation(summary = "Count one page view (call once when the article page opens)")
    @PostMapping("/articles/{slug}/view")
    public ResponseEntity<Void> view(@PathVariable String slug) {
        articles.recordView(slug);
        return ResponseEntity.noContent().build();
    }

    @Operation(summary = "Breaking-news ticker items")
    @GetMapping("/breaking")
    public ResponseEntity<List<ArticleSummaryDto>> breaking(@RequestParam(defaultValue = "6") @Min(1) @Max(20) int size) {
        return HttpCache.publicFor(articles.breaking(size), props.publicCacheSeconds());
    }

    @Operation(summary = "Search titles and summaries (Hindi or English)")
    @GetMapping("/search")
    public PageResponse<ArticleSummaryDto> search(
            @RequestParam @NotBlank @Size(min = 2, max = 100) String q,
            @RequestParam(defaultValue = "0") @Min(0) int page,
            @RequestParam(defaultValue = "20") @Min(1) @Max(50) int size) {
        return articles.search(q, page, size);
    }
}
