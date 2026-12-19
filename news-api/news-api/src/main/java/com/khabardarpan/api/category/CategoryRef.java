package com.khabardarpan.api.category;

/** The short category label attached to every article card. */
public record CategoryRef(String slug, String nameHi) {

    public static CategoryRef from(Category c) {
        return c == null ? null : new CategoryRef(c.getSlug(), c.getNameHi());
    }
}
