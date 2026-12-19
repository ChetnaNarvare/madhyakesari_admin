package com.khabardarpan.api.media;

import com.khabardarpan.api.auth.CurrentUser;
import io.swagger.v3.oas.annotations.Operation;
import org.springframework.http.MediaType;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RequestPart;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

@RestController
@RequestMapping("/api/admin/media")
public class MediaController {

    private final MediaService media;

    public MediaController(MediaService media) {
        this.media = media;
    }

    @Operation(summary = "Upload a photo (multipart field 'file'); returns its id and URLs")
    @PostMapping(consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public MediaDto upload(@RequestPart("file") MultipartFile file,
                           @RequestParam(value = "alt", required = false) String alt,
                           @RequestParam(value = "credit", required = false) String credit,
                           @AuthenticationPrincipal Jwt jwt) {
        return media.upload(file, alt, credit, CurrentUser.from(jwt).id());
    }
}
