package com.khabardarpan.api.user;

public record AuthorDto(String name, String avatarUrl) {

    public static AuthorDto from(User u) {
        return u == null ? null : new AuthorDto(u.getName(), u.getAvatarUrl());
    }
}
