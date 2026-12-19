package com.khabardarpan.api.video;

import com.khabardarpan.api.common.HttpCache;
import com.khabardarpan.api.common.PageResponse;
import com.khabardarpan.api.config.NewsProperties;
import io.swagger.v3.oas.annotations.Operation;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/videos")
public class VideoController {

    private final VideoService videos;
    private final NewsProperties props;

    public VideoController(VideoService videos, NewsProperties props) {
        this.videos = videos;
        this.props = props;
    }

    @Operation(summary = "Published videos, newest first")
    @GetMapping
    public ResponseEntity<PageResponse<VideoDto>> list(
            @RequestParam(defaultValue = "0") @Min(0) int page,
            @RequestParam(defaultValue = "12") @Min(1) @Max(50) int size) {
        return HttpCache.publicFor(videos.list(page, size), props.publicCacheSeconds());
    }

    @Operation(summary = "One video")
    @GetMapping("/{slug}")
    public ResponseEntity<VideoDto> bySlug(@PathVariable String slug) {
        return HttpCache.publicFor(videos.bySlug(slug), props.publicCacheSeconds());
    }
}
