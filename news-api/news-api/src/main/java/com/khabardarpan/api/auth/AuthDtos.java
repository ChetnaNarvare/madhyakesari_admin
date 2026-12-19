package com.khabardarpan.api.auth;

import com.khabardarpan.api.user.User;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import java.time.Instant;

/** Request/response shapes for /api/admin/auth. */
public final class AuthDtos {

    private AuthDtos() {}

    public record LoginRequest(@NotBlank @Email String email, @NotBlank String password) {}

    public record UserInfo(Long id, String name, String email, String role) {
        public static UserInfo from(User u) {
            return new UserInfo(u.getId(), u.getName(), u.getEmail(), u.getRole().name());
        }
    }

    public record LoginResponse(String token, Instant expiresAt, UserInfo user) {}
}
