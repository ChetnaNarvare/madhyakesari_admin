package com.khabardarpan.api.auth;

import com.khabardarpan.api.user.Role;
import org.springframework.security.oauth2.jwt.Jwt;

/** Who is calling, read from their login token. */
public record CurrentUser(Long id, Role role) {

    public static CurrentUser from(Jwt jwt) {
        return new CurrentUser(Long.valueOf(jwt.getSubject()), Role.valueOf(jwt.getClaimAsString("role")));
    }

    /** Editors and admins can publish, edit anyone's story, and set Live/Breaking/Featured. */
    public boolean canPublish() {
        return role == Role.ADMIN || role == Role.EDITOR;
    }

    public boolean isAdmin() {
        return role == Role.ADMIN;
    }
}
