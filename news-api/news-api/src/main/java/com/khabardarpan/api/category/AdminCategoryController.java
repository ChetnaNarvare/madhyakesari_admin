package com.khabardarpan.api.category;

import com.khabardarpan.api.auth.CurrentUser;
import com.khabardarpan.api.category.CategoryAdminDtos.CategoryRequest;
import com.khabardarpan.api.category.CategoryAdminDtos.CategoryRow;
import io.swagger.v3.oas.annotations.Operation;
import jakarta.validation.Valid;
import java.util.List;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/admin/categories")
public class AdminCategoryController {

    private final AdminCategoryService categories;

    public AdminCategoryController(AdminCategoryService categories) {
        this.categories = categories;
    }

    @Operation(summary = "All categories (any logged-in user; the article editor needs them)")
    @GetMapping
    public List<CategoryRow> list() {
        return categories.list();
    }

    @Operation(summary = "Create a category (editors and admins)")
    @PreAuthorize("hasAnyRole('ADMIN','EDITOR')")
    @PostMapping
    public CategoryRow create(@Valid @RequestBody CategoryRequest request, @AuthenticationPrincipal Jwt jwt) {
        return categories.create(request, CurrentUser.from(jwt));
    }

    @Operation(summary = "Update a category (editors and admins)")
    @PreAuthorize("hasAnyRole('ADMIN','EDITOR')")
    @PutMapping("/{id}")
    public CategoryRow update(@PathVariable Long id, @Valid @RequestBody CategoryRequest request,
                              @AuthenticationPrincipal Jwt jwt) {
        return categories.update(id, request, CurrentUser.from(jwt));
    }

    @Operation(summary = "Delete an empty category (admins)")
    @PreAuthorize("hasRole('ADMIN')")
    @DeleteMapping("/{id}")
    public ResponseEntity<Void> delete(@PathVariable Long id, @AuthenticationPrincipal Jwt jwt) {
        categories.delete(id, CurrentUser.from(jwt));
        return ResponseEntity.noContent().build();
    }
}
