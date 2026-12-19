package com.khabardarpan.api.config;

import io.swagger.v3.oas.models.OpenAPI;
import io.swagger.v3.oas.models.info.Info;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration
public class OpenApiConfig {

    @Bean
    public OpenAPI newsOpenApi() {
        return new OpenAPI().info(new Info()
                .title("News API")
                .version("v1")
                .description("Public read API for the Hindi news website. Admin endpoints arrive in Phase 2."));
    }
}
