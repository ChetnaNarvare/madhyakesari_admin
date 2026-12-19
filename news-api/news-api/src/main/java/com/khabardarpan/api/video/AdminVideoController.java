package com.khabardarpan.api.video;

import com.khabardarpan.api.auth.CurrentUser;
import com.khabardarpan.api.common.PageResponse;
import com.khabardarpan.api.video.VideoAdminDtos.VideoRequest;
import com.khabardarpan.api.video.VideoAdminDtos.VideoRow;
import io.swagger.v3.oas.annotations.Operation;
import jakarta.validation.Valid;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

/** Videos: editors and admins. */
@RestController
@RequestMapping("/api/admin/videos")
@PreAuthorize("hasAnyRole('ADMIN','EDITOR')")
public class AdminVideoController {

    private final AdminVideoService videos;

    public AdminVideoController(AdminVideoService videos) {
        this.videos = videos;
    }

    @Operation(summary = "All videos, newest first")
    @GetMapping
    public PageResponse<VideoRow> list(@RequestParam(defaultValue = "0") int page,
                                       @RequestParam(defaultValue = "50") int size) {
        return videos.list(Math.max(page, 0), Math.min(Math.max(size, 1), 100));
    }

    @Operation(summary = "Add a YouTube video")
    @PostMapping
    public VideoRow create(@Valid @RequestBody VideoRequest request, @AuthenticationPrincipal Jwt jwt) {
        return videos.create(request, CurrentUser.from(jwt));
    }

    @Operation(summary = "Edit a video")
    @PutMapping("/{id}")
    public VideoRow update(@PathVariable Long id, @Valid @RequestBody VideoRequest request,
                           @AuthenticationPrincipal Jwt jwt) {
        return videos.update(id, request, CurrentUser.from(jwt));
    }

    @Operation(summary = "Delete a video")
    @DeleteMapping("/{id}")
    public ResponseEntity<Void> delete(@PathVariable Long id, @AuthenticationPrincipal Jwt jwt) {
        videos.delete(id, CurrentUser.from(jwt));
        return ResponseEntity.noContent().build();
    }
}
