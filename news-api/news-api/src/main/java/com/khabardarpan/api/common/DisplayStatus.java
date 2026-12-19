package com.khabardarpan.api.common;

import java.time.OffsetDateTime;

/**
 * What the admin panel shows as the status. A PUBLISHED item with a future date is
 * "SCHEDULED": the public site hides it until that time, so no background job is needed.
 */
public final class DisplayStatus {

    private DisplayStatus() {}

    public static String of(ContentStatus status, OffsetDateTime publishedAt) {
        if (status == ContentStatus.PUBLISHED && publishedAt != null && publishedAt.isAfter(OffsetDateTime.now())) {
            return "SCHEDULED";
        }
        return status.name();
    }

    /** "SCHEDULED" from the admin panel is stored as PUBLISHED with a future date. */
    public static ContentStatus toStored(ContentStatus requested) {
        return requested == ContentStatus.SCHEDULED ? ContentStatus.PUBLISHED : requested;
    }
}
