package com.khabardarpan.api.common;

import java.text.Normalizer;
import java.util.Locale;
import java.util.regex.Pattern;

/** Web-address names ("slugs") such as "mp-paddy-procurement". */
public final class Slugs {

    public static final Pattern VALID = Pattern.compile("^[a-z0-9]+(?:-[a-z0-9]+)*$");

    private Slugs() {}

    /**
     * Turns text into a slug: "MP Paddy 2026!" -> "mp-paddy-2026".
     * Hindi has no Latin letters, so a Hindi title gives "" (the caller then picks a fallback).
     */
    public static String from(String text) {
        if (text == null) return "";
        String ascii = Normalizer.normalize(text, Normalizer.Form.NFD).replaceAll("\\p{M}", "");
        String slug = ascii.toLowerCase(Locale.ROOT)
                .replaceAll("[^a-z0-9]+", "-")
                .replaceAll("(^-+|-+$)", "");
        return slug.length() > 120 ? slug.substring(0, 120).replaceAll("-+$", "") : slug;
    }

    /** Cleans what the user typed; if nothing usable, builds one from the title, else "prefix-<time>". */
    public static String pick(String typed, String title, String prefix) {
        String s = from(typed);
        if (s.isEmpty()) s = from(title);
        if (s.isEmpty()) s = prefix + "-" + Long.toString(System.currentTimeMillis(), 36);
        return s;
    }
}
