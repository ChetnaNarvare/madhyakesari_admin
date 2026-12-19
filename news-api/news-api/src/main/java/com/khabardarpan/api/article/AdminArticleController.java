package com.khabardarpan.api.article;

import com.khabardarpan.api.article.ArticleAdminDtos.ArticleDetail;
import com.khabardarpan.api.article.ArticleAdminDtos.ArticleRequest;
import com.khabardarpan.api.article.ArticleAdminDtos.ArticleRow;
import com.khabardarpan.api.auth.CurrentUser;
import com.khabardarpan.api.common.PageResponse;
import io.swagger.v3.oas.annotations.Operation;
import jakarta.validation.Valid;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

/** Any logged-in user; the service applies the reporter/editor rules. */
@RestController
@RequestMapping("/api/admin/articles")
public class AdminArticleController {

    private final AdminArticleService articles;

    public AdminArticleController(AdminArticleService articles) {
        this.articles = articles;
    }

    @Operation(summary = "List articles. status = ALL | DRAFT | IN_REVIEW | PUBLISHED | SCHEDULED | ARCHIVED")
    @GetMapping
    public PageResponse<ArticleRow> list(@RequestParam(required = false) String q,
                                         @RequestParam(defaultValue = "ALL") String status,
                                         @RequestParam(required = false) Long categoryId,
                                         @RequestParam(defaultValue = "false") boolean mine,
                                         @RequestParam(defaultValue = "0") int page,
                                         @RequestParam(defaultValue = "20") int size,
                                         @AuthenticationPrincipal Jwt jwt) {
        return articles.list(q, status, categoryId, mine, CurrentUser.from(jwt),
                Math.max(page, 0), Math.min(Math.max(size, 1), 100));
    }

    @Operation(summary = "One article, everything the editor needs")
    @GetMapping("/{id}")
    public ArticleDetail get(@PathVariable Long id) {
        return articles.get(id);
    }

    @Operation(summary = "Create an article")
    @PostMapping
    public ArticleDetail create(@Valid @RequestBody ArticleRequest request, @AuthenticationPrincipal Jwt jwt) {
        return articles.create(request, CurrentUser.from(jwt));
    }

    @Operation(summary = "Save changes to an article")
    @PutMapping("/{id}")
    public ArticleDetail update(@PathVariable Long id, @Valid @RequestBody ArticleRequest request,
                                @AuthenticationPrincipal Jwt jwt) {
        return articles.update(id, request, CurrentUser.from(jwt));
    }

    @Operation(summary = "Delete an article (editors and admins)")
    @DeleteMapping("/{id}")
    public ResponseEntity<Void> delete(@PathVariable Long id, @AuthenticationPrincipal Jwt jwt) {
        articles.delete(id, CurrentUser.from(jwt));
        return ResponseEntity.noContent().build();
    }
}
