package com.khabardarpan.api.media;

import com.khabardarpan.api.config.NewsProperties;
import java.io.IOException;
import java.io.UncheckedIOException;
import java.nio.file.Files;
import java.nio.file.Path;
import org.springframework.stereotype.Service;

/** Saves uploads in news.storage.local-dir; WebConfig serves that folder at /uploads/. */
@Service
public class LocalStorageService implements StorageService {

    private final Path root;
    private final String baseUrl;

    public LocalStorageService(NewsProperties props) {
        this.root = Path.of(props.storage().localDir()).toAbsolutePath().normalize();
        String base = props.storage().publicBaseUrl();
        this.baseUrl = base.endsWith("/") ? base.substring(0, base.length() - 1) : base;
    }

    @Override
    public String save(String relativePath, byte[] bytes, String contentType) {
        Path target = root.resolve(relativePath).normalize();
        if (!target.startsWith(root)) throw new IllegalArgumentException("Bad upload path");
        try {
            Files.createDirectories(target.getParent());
            Files.write(target, bytes);
        } catch (IOException e) {
            throw new UncheckedIOException("Could not save upload " + target, e);
        }
        return baseUrl + "/uploads/" + relativePath.replace('\\', '/');
    }
}
