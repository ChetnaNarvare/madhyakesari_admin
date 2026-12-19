package com.khabardarpan.api;

import static org.hamcrest.Matchers.greaterThanOrEqualTo;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.header;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.testcontainers.service.connection.ServiceConnection;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;

/**
 * Runs the real app against a real PostgreSQL in Docker, with the dev demo data loaded.
 * Requires Docker Desktop to be running.
 */
@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("dev")
@Testcontainers
class PublicApiIntegrationTest {

    @Container
    @ServiceConnection
    static PostgreSQLContainer<?> postgres = new PostgreSQLContainer<>("postgres:16-alpine");

    @Autowired
    MockMvc mvc;

    @Test
    void homeHasLeadAndOneSectionPerCategory() throws Exception {
        mvc.perform(get("/api/v1/home"))
                .andExpect(status().isOk())
                .andExpect(header().string("Cache-Control", "max-age=60, public"))
                .andExpect(jsonPath("$.lead.slug").value("india-1"))
                .andExpect(jsonPath("$.lead.live").value(true))
                .andExpect(jsonPath("$.sections.length()").value(10))
                .andExpect(jsonPath("$.shorts.length()").value(10))
                .andExpect(jsonPath("$.videos.length()").value(8));
    }

    @Test
    void categoriesComeWithSubCategories() throws Exception {
        mvc.perform(get("/api/v1/categories"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(10))
                .andExpect(jsonPath("$[1].slug").value("madhya-pradesh"))
                .andExpect(jsonPath("$[1].children.length()").value(5));
    }

    @Test
    void statePageIncludesCityStories() throws Exception {
        // 2 stories filed under मध्य प्रदेश itself + 3 under भोपाल, इंदौर, उज्जैन
        mvc.perform(get("/api/v1/categories/madhya-pradesh/articles"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.totalItems").value(5));
    }

    @Test
    void articleDetailHasAuthorTagsAndRelated() throws Exception {
        mvc.perform(get("/api/v1/articles/india-1"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.author.name").exists())
                .andExpect(jsonPath("$.tags.length()").value(2))
                .andExpect(jsonPath("$.related.length()").value(3));
    }

    @Test
    void unknownArticleIs404WithErrorShape() throws Exception {
        mvc.perform(get("/api/v1/articles/does-not-exist"))
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.code").value("NOT_FOUND"));
    }

    @Test
    void searchFindsHindiWords() throws Exception {
        mvc.perform(get("/api/v1/search").param("q", "इंदौर"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.totalItems").value(greaterThanOrEqualTo(1)));
    }

    @Test
    void pageSizeAboveLimitIsRejected() throws Exception {
        mvc.perform(get("/api/v1/articles/latest").param("size", "500"))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.code").value("VALIDATION_ERROR"));
    }

    @Test
    void viewIsCounted() throws Exception {
        mvc.perform(post("/api/v1/articles/sports-2/view")).andExpect(status().isNoContent());
    }
}
