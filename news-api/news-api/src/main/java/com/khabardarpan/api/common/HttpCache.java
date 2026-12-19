package com.khabardarpan.api.common;

import java.time.Duration;
import org.springframework.http.CacheControl;
import org.springframework.http.ResponseEntity;

/** Adds "Cache-Control: public, max-age=N" so browsers and the CDN can cache public reads. */
public final class HttpCache {

    private HttpCache() {}

    public static <T> ResponseEntity<T> publicFor(T body, int seconds) {
        return ResponseEntity.ok()
                .cacheControl(CacheControl.maxAge(Duration.ofSeconds(seconds)).cachePublic())
                .body(body);
    }
}
