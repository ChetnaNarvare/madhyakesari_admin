package com.khabardarpan.api.home;

import com.khabardarpan.api.common.HttpCache;
import com.khabardarpan.api.config.NewsProperties;
import io.swagger.v3.oas.annotations.Operation;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/home")
public class HomeController {

    private final HomeService home;
    private final NewsProperties props;

    public HomeController(HomeService home, NewsProperties props) {
        this.home = home;
        this.props = props;
    }

    @Operation(summary = "Everything the home page shows, in one call")
    @GetMapping
    public ResponseEntity<HomeResponse> home() {
        return HttpCache.publicFor(home.home(), props.publicCacheSeconds());
    }
}
