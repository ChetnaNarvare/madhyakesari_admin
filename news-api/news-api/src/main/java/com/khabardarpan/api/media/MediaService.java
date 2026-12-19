package com.khabardarpan.api.media;

import com.khabardarpan.api.common.BadRequestException;
import java.awt.Color;
import java.awt.Graphics2D;
import java.awt.RenderingHints;
import java.awt.image.BufferedImage;
import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.UncheckedIOException;
import java.time.LocalDate;
import java.util.Locale;
import java.util.Set;
import java.util.UUID;
import javax.imageio.ImageIO;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

/**
 * Photo upload: JPG/PNG are resized to 1200 px (article page) and 300 px (thumbnails) and saved
 * as JPG. Other image types Java can't read (WebP, GIF) are stored as-is without resizing.
 */
@Service
public class MediaService {

    private static final Set<String> ALLOWED = Set.of("image/jpeg", "image/png", "image/webp", "image/gif");
    private static final int LARGE = 1200;
    private static final int THUMB = 300;

    private final StorageService storage;
    private final MediaRepository repo;

    public MediaService(StorageService storage, MediaRepository repo) {
        this.storage = storage;
        this.repo = repo;
    }

    @Transactional
    public MediaDto upload(MultipartFile file, String alt, String credit, Long userId) {
        if (file == null || file.isEmpty()) throw new BadRequestException("No photo selected.");
        String type = file.getContentType() == null ? "" : file.getContentType().toLowerCase(Locale.ROOT);
        if (!ALLOWED.contains(type)) {
            throw new BadRequestException("Upload only JPG, PNG, WebP or GIF photos.");
        }

        byte[] bytes;
        try {
            bytes = file.getBytes();
        } catch (IOException e) {
            throw new UncheckedIOException(e);
        }

        LocalDate today = LocalDate.now();
        String folder = String.format("%d/%02d/", today.getYear(), today.getMonthValue());
        String name = UUID.randomUUID().toString();

        BufferedImage img = read(bytes);
        Media media;
        if (img != null) {
            BufferedImage large = resize(img, LARGE);
            BufferedImage thumb = resize(img, THUMB);
            String url = storage.save(folder + name + "-" + LARGE + ".jpg", jpg(large), "image/jpeg");
            String thumbUrl = storage.save(folder + name + "-" + THUMB + ".jpg", jpg(thumb), "image/jpeg");
            media = new Media(url, thumbUrl, clean(alt), clean(credit), large.getWidth(), large.getHeight(), userId);
        } else {
            String ext = type.substring(type.indexOf('/') + 1);
            String url = storage.save(folder + name + "." + ext, bytes, type);
            media = new Media(url, url, clean(alt), clean(credit), null, null, userId);
        }
        return MediaDto.from(repo.save(media));
    }

    private static BufferedImage read(byte[] bytes) {
        try {
            return ImageIO.read(new ByteArrayInputStream(bytes));
        } catch (IOException e) {
            return null;
        }
    }

    /** Scales down to maxWidth (never up) onto a white background, so PNG transparency becomes white. */
    private static BufferedImage resize(BufferedImage src, int maxWidth) {
        int w = Math.min(src.getWidth(), maxWidth);
        int h = Math.max(1, (int) Math.round(src.getHeight() * (w / (double) src.getWidth())));
        BufferedImage out = new BufferedImage(w, h, BufferedImage.TYPE_INT_RGB);
        Graphics2D g = out.createGraphics();
        try {
            g.setRenderingHint(RenderingHints.KEY_INTERPOLATION, RenderingHints.VALUE_INTERPOLATION_BICUBIC);
            g.setRenderingHint(RenderingHints.KEY_RENDERING, RenderingHints.VALUE_RENDER_QUALITY);
            g.setColor(Color.WHITE);
            g.fillRect(0, 0, w, h);
            g.drawImage(src, 0, 0, w, h, null);
        } finally {
            g.dispose();
        }
        return out;
    }

    private static byte[] jpg(BufferedImage img) {
        try (ByteArrayOutputStream out = new ByteArrayOutputStream()) {
            ImageIO.write(img, "jpg", out);
            return out.toByteArray();
        } catch (IOException e) {
            throw new UncheckedIOException(e);
        }
    }

    private static String clean(String s) {
        return s == null || s.isBlank() ? null : s.trim();
    }
}
