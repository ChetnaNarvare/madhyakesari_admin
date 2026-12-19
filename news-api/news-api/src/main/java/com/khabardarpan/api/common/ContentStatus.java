package com.khabardarpan.api.common;

/** Editorial state shared by articles, videos and shorts. Only PUBLISHED is visible publicly. */
public enum ContentStatus {
    DRAFT, IN_REVIEW, SCHEDULED, PUBLISHED, ARCHIVED
}
