package com.khabardarpan.api.tag;

public record TagDto(String slug, String name) {

    public static TagDto from(Tag t) {
        return new TagDto(t.getSlug(), t.getName());
    }
}
