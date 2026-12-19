package com.khabardarpan.api.youtube;

import com.khabardarpan.api.youtube.YouTubeImportService.ImportResult;
import io.swagger.v3.oas.annotations.Operation;
import java.util.Map;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/admin/youtube")
@PreAuthorize("hasAnyRole('ADMIN','EDITOR')")
public class YouTubeImportController {

    private final YouTubeImportService service;

    public YouTubeImportController(YouTubeImportService service) {
        this.service = service;
    }

    @Operation(summary = "Is the YouTube import set up (API key present)?")
    @GetMapping("/status")
    public Map<String, Object> status() {
        return Map.of("configured", service.isConfigured());
    }

    @Operation(summary = "Import every video and short from the YouTube channel that is not on the site yet")
    @PostMapping("/import")
    public ImportResult importAll() {
        return service.importAll();
    }
}
