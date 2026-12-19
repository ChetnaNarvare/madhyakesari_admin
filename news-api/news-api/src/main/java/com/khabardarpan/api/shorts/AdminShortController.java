package com.khabardarpan.api.shorts;

import com.khabardarpan.api.auth.CurrentUser;
import com.khabardarpan.api.shorts.ShortAdminDtos.ShortRequest;
import com.khabardarpan.api.shorts.ShortAdminDtos.ShortRow;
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

/** Shorts: editors and admins. */
@RestController
@RequestMapping("/api/admin/shorts")
@PreAuthorize("hasAnyRole('ADMIN','EDITOR')")
public class AdminShortController {

    private final AdminShortService shorts;

    public AdminShortController(AdminShortService shorts) {
        this.shorts = shorts;
    }

    @Operation(summary = "All shorts in feed order")
    @GetMapping
    public List<ShortRow> list() {
        return shorts.list();
    }

    @Operation(summary = "Add a short")
    @PostMapping
    public ShortRow create(@Valid @RequestBody ShortRequest request, @AuthenticationPrincipal Jwt jwt) {
        return shorts.create(request, CurrentUser.from(jwt));
    }

    @Operation(summary = "Edit a short")
    @PutMapping("/{id}")
    public ShortRow update(@PathVariable Long id, @Valid @RequestBody ShortRequest request,
                           @AuthenticationPrincipal Jwt jwt) {
        return shorts.update(id, request, CurrentUser.from(jwt));
    }

    @Operation(summary = "Delete a short")
    @DeleteMapping("/{id}")
    public ResponseEntity<Void> delete(@PathVariable Long id, @AuthenticationPrincipal Jwt jwt) {
        shorts.delete(id, CurrentUser.from(jwt));
        return ResponseEntity.noContent().build();
    }
}
