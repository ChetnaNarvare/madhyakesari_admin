package com.khabardarpan.api.user;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

public final class UserAdminDtos {

    private UserAdminDtos() {}

    /** password: required when adding a user; when editing, leave empty to keep the current one. */
    public record UserRequest(
            @NotBlank(message = "Name is required") @Size(max = 120) String name,
            @NotBlank(message = "Email is required") @Email(message = "Email is not valid") @Size(max = 255) String email,
            @Size(max = 100) String password,
            @NotNull(message = "Choose a role") Role role,
            boolean active) {}

    public record UserRow(Long id, String name, String email, String role, boolean active, long articleCount) {}

    /** For the "assign author" dropdown in the article editor. */
    public record AuthorOption(Long id, String name) {}
}
