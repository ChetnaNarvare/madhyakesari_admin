package com.khabardarpan.api.shorts;

import java.time.OffsetDateTime;
import java.util.List;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface ShortRepository extends JpaRepository<ShortItem, Long> {

    @EntityGraph(attributePaths = {"image", "article"})
    @Query("""
            select s from ShortItem s
            where s.status = com.khabardarpan.api.common.ContentStatus.PUBLISHED
              and s.publishedAt <= :now
              and (s.expiresAt is null or s.expiresAt > :now)
            order by s.sortOrder asc, s.publishedAt desc
            """)
    List<ShortItem> findActive(@Param("now") OffsetDateTime now, Pageable pageable);

    // ---------- admin panel ----------

    long countByStatus(com.khabardarpan.api.common.ContentStatus status);
}
