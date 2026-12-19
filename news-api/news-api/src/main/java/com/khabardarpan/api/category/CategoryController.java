package com.khabardarpan.api.category;

import com.khabardarpan.api.article.ArticleService;
import com.khabardarpan.api.article.ArticleSummaryDto;
import com.khabardarpan.api.common.HttpCache;
import com.khabardarpan.api.common.PageResponse;
import com.khabardarpan.api.config.NewsProperties;
import io.swagger.v3.oas.annotations.Operation;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import java.util.List;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/categories")
public class CategoryController {

    private final CategoryService categories;
    private final ArticleService articles;
    private final NewsProperties props;

    public CategoryController(CategoryService categories, ArticleService articles, NewsProperties props) {
        this.categories = categories;
        this.articles = articles;
        this.props = props;
    }

    @Operation(summary = "Nav categories with their sub-categories")
    @GetMapping
    public ResponseEntity<List<CategoryDto>> list() {
        return HttpCache.publicFor(categories.tree(), props.publicCacheSeconds());
    }

    @Operation(summary = "Published articles in a category (includes its sub-categories), newest first")
    @GetMapping("/{slug}/articles")
    public ResponseEntity<PageResponse<ArticleSummaryDto>> articles(
            @PathVariable String slug,
            @RequestParam(defaultValue = "0") @Min(0) int page,
            @RequestParam(defaultValue = "20") @Min(1) @Max(50) int size) {
        return HttpCache.publicFor(articles.byCategory(slug, page, size), props.publicCacheSeconds());
    }
}
