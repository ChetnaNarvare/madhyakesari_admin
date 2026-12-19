package com.khabardarpan.api;

import static org.hamcrest.Matchers.containsString;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.testcontainers.service.connection.ServiceConnection;
import org.springframework.http.MediaType;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;

/** Admin flow against a real PostgreSQL in Docker: login, write, publish, see it publicly. */
@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("dev")
@Testcontainers
class AdminApiIntegrationTest {

    @Container
    @ServiceConnection
    static PostgreSQLContainer<?> postgres = new PostgreSQLContainer<>("postgres:16-alpine");

    @Autowired
    MockMvc mvc;

    @Autowired
    ObjectMapper json;

    private String login(String email, String password) throws Exception {
        String body = mvc.perform(post("/api/admin/auth/login").contentType(MediaType.APPLICATION_JSON)
                        .content("{\"email\":\"" + email + "\",\"password\":\"" + password + "\"}"))
                .andExpect(status().isOk())
                .andReturn().getResponse().getContentAsString();
        return "Bearer " + json.readTree(body).get("token").asText();
    }

    private long categoryId(String slug, String token) throws Exception {
        String body = mvc.perform(get("/api/admin/categories").header("Authorization", token))
                .andReturn().getResponse().getContentAsString();
        for (JsonNode c : json.readTree(body)) {
            if (c.get("slug").asText().equals(slug)) return c.get("id").asLong();
        }
        throw new AssertionError("category not found: " + slug);
    }

    @Test
    void adminEndpointsNeedLogin() throws Exception {
        mvc.perform(get("/api/admin/articles")).andExpect(status().isUnauthorized());
    }

    @Test
    void wrongPasswordIsRejected() throws Exception {
        mvc.perform(post("/api/admin/auth/login").contentType(MediaType.APPLICATION_JSON)
                        .content("{\"email\":\"admin@news.local\",\"password\":\"wrong-password\"}"))
                .andExpect(status().isUnauthorized())
                .andExpect(jsonPath("$.code").value("UNAUTHORIZED"));
    }

    @Test
    void publishedArticleAppearsOnPublicSite() throws Exception {
        String admin = login("admin@news.local", "Admin@12345");
        long sports = categoryId("sports", admin);

        String article = """
                {"title":"टेस्ट खबर","slug":"test-khabar","summary":"सारांश","body":"<p>पहला पैरा</p>",
                 "categoryId":%d,"status":"PUBLISHED","live":false,"breaking":true,"featured":false,
                 "tags":["टेस्ट","क्रिकेट"]}
                """.formatted(sports);
        mvc.perform(post("/api/admin/articles").header("Authorization", admin)
                        .contentType(MediaType.APPLICATION_JSON).content(article))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.slug").value("test-khabar"))
                .andExpect(jsonPath("$.status").value("PUBLISHED"));

        mvc.perform(get("/api/v1/articles/test-khabar"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.title").value("टेस्ट खबर"))
                .andExpect(jsonPath("$.tags.length()").value(2));
    }

    @Test
    void hindiTitleWithoutSlugGetsAGeneratedSlug() throws Exception {
        String admin = login("admin@news.local", "Admin@12345");
        long india = categoryId("india", admin);
        mvc.perform(post("/api/admin/articles").header("Authorization", admin)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"title\":\"सिर्फ़ हिंदी शीर्षक\",\"categoryId\":" + india + ",\"status\":\"DRAFT\"}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.slug").value(containsString("khabar-")));
    }

    @Test
    void reporterCannotPublish() throws Exception {
        String admin = login("admin@news.local", "Admin@12345");
        mvc.perform(post("/api/admin/users").header("Authorization", admin)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"name\":\"रिपोर्टर\",\"email\":\"rep@test.local\",\"password\":\"Reporter@123\","
                                + "\"role\":\"REPORTER\",\"active\":true}"))
                .andExpect(status().isOk());
        String reporter = login("rep@test.local", "Reporter@123");
        long india = categoryId("india", reporter);

        mvc.perform(post("/api/admin/articles").header("Authorization", reporter)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"title\":\"Reporter story\",\"categoryId\":" + india + ",\"status\":\"PUBLISHED\"}"))
                .andExpect(status().isForbidden());

        mvc.perform(get("/api/admin/users").header("Authorization", reporter))
                .andExpect(status().isForbidden());
    }

    @Test
    void videoAcceptsFullYouTubeLink() throws Exception {
        String admin = login("admin@news.local", "Admin@12345");
        mvc.perform(post("/api/admin/videos").header("Authorization", admin)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"title\":\"वीडियो\",\"youtube\":\"https://www.youtube.com/watch?v=0cvFMzMg0Zk\","
                                + "\"status\":\"PUBLISHED\"}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.youtubeId").value("0cvFMzMg0Zk"));
    }

    @Test
    void lastAdminCannotBeDeactivated() throws Exception {
        String admin = login("admin@news.local", "Admin@12345");
        String me = mvc.perform(get("/api/admin/auth/me").header("Authorization", admin))
                .andReturn().getResponse().getContentAsString();
        long id = json.readTree(me).get("id").asLong();
        mvc.perform(put("/api/admin/users/" + id).header("Authorization", admin)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"name\":\"Admin\",\"email\":\"admin@news.local\",\"role\":\"EDITOR\",\"active\":true}"))
                .andExpect(status().isBadRequest());
    }
}
