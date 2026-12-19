package com.khabardarpan.api.video;

import java.time.OffsetDateTime;
import java.util.Optional;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface VideoRepository extends JpaRepository<Video, Long> {

    String VISIBLE = "v.status = com.khabardarpan.api.common.ContentStatus.PUBLISHED and v.publishedAt <= :now";

    @EntityGraph(attributePaths = {"thumbnail", "category"})
    @Query(value = "select v from Video v where " + VISIBLE + " order by v.publishedAt desc",
            countQuery = "select count(v) from Video v where " + VISIBLE)
    Page<Video> findVisible(@Param("now") OffsetDateTime now, Pageable pageable);

    @EntityGraph(attributePaths = {"thumbnail", "category"})
    @Query("select v from Video v where v.slug = :slug and " + VISIBLE)
    Optional<Video> findVisibleBySlug(@Param("slug") String slug, @Param("now") OffsetDateTime now);

    // ---------- admin panel ----------

    boolean existsBySlug(String slug);

    boolean existsBySlugAndIdNot(String slug, Long id);

    long countByStatus(com.khabardarpan.api.common.ContentStatus status);
}
