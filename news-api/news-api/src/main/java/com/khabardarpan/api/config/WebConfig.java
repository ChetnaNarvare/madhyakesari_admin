package com.khabardarpan.api.config;

import java.io.IOException;
import java.io.UncheckedIOException;
import java.nio.file.Files;
import java.nio.file.Path;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.context.annotation.Configuration;
import org.springframework.web.servlet.config.annotation.CorsRegistry;
import org.springframework.web.servlet.config.annotation.ResourceHandlerRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

@Configuration
@EnableConfigurationProperties(NewsProperties.class)
public class WebConfig implements WebMvcConfigurer {

    private final NewsProperties props;

    public WebConfig(NewsProperties props) {
        this.props = props;
    }

    /**
     * Only the Flutter sites (public site + admin panel) may call the API from a browser.
     * Spring Security reuses these rules. /uploads needs CORS too: Flutter Web loads images with fetch().
     */
    @Override
    public void addCorsMappings(CorsRegistry registry) {
        String[] origins = props.cors().allowedOriginPatterns().toArray(String[]::new);
        registry.addMapping("/api/**")
                .allowedOriginPatterns(origins)
                .allowedMethods("GET", "POST", "PUT", "DELETE", "OPTIONS")
                .allowedHeaders("*")
                .maxAge(3600);
        registry.addMapping("/uploads/**")
                .allowedOriginPatterns(origins)
                .allowedMethods("GET")
                .maxAge(3600);
    }

    /** Serves uploaded photos from the local uploads folder at /uploads/... */
    @Override
    public void addResourceHandlers(ResourceHandlerRegistry registry) {
        Path dir = Path.of(props.storage().localDir()).toAbsolutePath().normalize();
        try {
            Files.createDirectories(dir);
        } catch (IOException e) {
            throw new UncheckedIOException("Cannot create upload folder " + dir, e);
        }
        String location = dir.toUri().toString();
        if (!location.endsWith("/")) location += "/";
        registry.addResourceHandler("/uploads/**").addResourceLocations(location);
    }
}
