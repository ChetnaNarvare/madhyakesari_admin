package com.khabardarpan.api.common;

import java.util.regex.Matcher;
import java.util.regex.Pattern;

/** Accepts a bare 11-character YouTube ID or any common YouTube link and returns the ID. */
public final class YouTubeIds {

    private static final Pattern BARE = Pattern.compile("^[\\w-]{11}$");
    private static final Pattern IN_LINK =
            Pattern.compile("(?:v=|youtu\\.be/|embed/|shorts/|live/)([\\w-]{11})");

    private YouTubeIds() {}

    /** Returns null for blank input; throws BadRequestException if it isn't a YouTube link or ID. */
    public static String parse(String value) {
        if (value == null || value.isBlank()) return null;
        String v = value.trim();
        if (BARE.matcher(v).matches()) return v;
        Matcher m = IN_LINK.matcher(v);
        if (m.find()) return m.group(1);
        throw new BadRequestException("Invalid YouTube link. Paste the full video link or the 11-character ID.");
    }
}
