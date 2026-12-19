package com.khabardarpan.api.media;

/**
 * Where uploaded files go. Today: a folder on this computer (LocalStorageService).
 * For the live site, add an implementation for Cloudflare R2 / S3; nothing else changes,
 * because the database only stores the URL this returns.
 */
public interface StorageService {

    /** Saves bytes at relativePath (e.g. "2026/11/abc-1200.jpg") and returns the public URL. */
    String save(String relativePath, byte[] bytes, String contentType);
}
