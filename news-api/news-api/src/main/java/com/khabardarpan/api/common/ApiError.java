package com.khabardarpan.api.common;

import java.time.OffsetDateTime;
import java.util.Map;

/** The one shape every error uses. */
public record ApiError(int status, String code, String message, Map<String, String> fields, OffsetDateTime timestamp) {

    public static ApiError of(int status, String code, String message) {
        return new ApiError(status, code, message, Map.of(), OffsetDateTime.now());
    }

    public static ApiError of(int status, String code, String message, Map<String, String> fields) {
        return new ApiError(status, code, message, fields, OffsetDateTime.now());
    }
}
