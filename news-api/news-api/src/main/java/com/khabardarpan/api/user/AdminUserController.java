package com.khabardarpan.api.user;

import com.khabardarpan.api.auth.CurrentUser;
import com.khabardarpan.api.user.UserAdminDtos.AuthorOption;
import com.khabardarpan.api.user.UserAdminDtos.UserRequest;
import com.khabardarpan.api.user.UserAdminDtos.UserRow;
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
@RequestMapping("/api/admin/users")
public class AdminUserController {

    private final AdminUserService users;

    public AdminUserController(AdminUserService users) {
        this.users = users;
    }

    @Operation(summary = "Active staff for the article editor's author dropdown (any logged-in user)")
    @GetMapping("/authors")
    public List<AuthorOption> authors() {
        return users.authors();
    }

    @Operation(summary = "All staff (admins)")
    @PreAuthorize("hasRole('ADMIN')")
    @GetMapping
    public List<UserRow> list() {
        return users.list();
    }

    @Operation(summary = "Add a staff member (admins)")
    @PreAuthorize("hasRole('ADMIN')")
    @PostMapping
    public UserRow create(@Valid @RequestBody UserRequest request, @AuthenticationPrincipal Jwt jwt) {
        return users.create(request, CurrentUser.from(jwt));
    }

    @Operation(summary = "Edit a staff member; empty password keeps the current one (admins)")
    @PreAuthorize("hasRole('ADMIN')")
    @PutMapping("/{id}")
    public UserRow update(@PathVariable Long id, @Valid @RequestBody UserRequest request,
                          @AuthenticationPrincipal Jwt jwt) {
        return users.update(id, request, CurrentUser.from(jwt));
    }

    @Operation(summary = "Delete a staff member with no articles (admins)")
    @PreAuthorize("hasRole('ADMIN')")
    @DeleteMapping("/{id}")
    public ResponseEntity<Void> delete(@PathVariable Long id, @AuthenticationPrincipal Jwt jwt) {
        users.delete(id, CurrentUser.from(jwt));
        return ResponseEntity.noContent().build();
    }
}
