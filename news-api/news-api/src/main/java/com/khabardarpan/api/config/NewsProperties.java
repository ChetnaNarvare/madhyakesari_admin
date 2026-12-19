package com.khabardarpan.api.config;

import java.util.List;
import org.springframework.boot.context.properties.ConfigurationProperties;

/** Settings under "news." in application.yml. */
@ConfigurationProperties(prefix = "news")
public record NewsProperties(Cors cors, int trendingWindowHours, int publicCacheSeconds,
                             Jwt jwt, Storage storage, BootstrapAdmin bootstrapAdmin) {

    public record Cors(List<String> allowedOriginPatterns) {}

    /** secret signs login tokens (min 32 characters); tokens last expiryHours. */
    public record Jwt(String secret, int expiryHours) {}

    /** Uploaded photos are saved in localDir and served at publicBaseUrl + "/uploads/...". */
    public record Storage(String localDir, String publicBaseUrl) {}

    /** First admin account, created on startup when no active admin exists. */
    public record BootstrapAdmin(String name, String email, String password) {}
}
