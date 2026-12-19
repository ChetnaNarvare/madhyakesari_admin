package com.khabardarpan.api.shorts;

import com.khabardarpan.api.common.HttpCache;
import com.khabardarpan.api.config.NewsProperties;
import io.swagger.v3.oas.annotations.Operation;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import java.util.List;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/shorts")
public class ShortController {

    private final ShortService shorts;
    private final NewsProperties props;

    public ShortController(ShortService shorts, NewsProperties props) {
        this.shorts = shorts;
        this.props = props;
    }

    @Operation(summary = "Active shorts in feed order")
    @GetMapping
    public ResponseEntity<List<ShortDto>> list(@RequestParam(defaultValue = "20") @Min(1) @Max(50) int size) {
        return HttpCache.publicFor(shorts.active(size), props.publicCacheSeconds());
    }
}
