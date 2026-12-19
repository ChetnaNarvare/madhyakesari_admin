package com.khabardarpan.api.article;

import com.khabardarpan.api.common.ContentStatus;
import java.time.OffsetDateTime;
import java.util.Collection;
import java.util.List;
import java.util.Optional;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

/**
 * "Visible" always means: status PUBLISHED and published_at not in the future,
 * so scheduled stories stay hidden until their time.
 */
public interface ArticleRepository extends JpaRepository<Article, Long>, JpaSpecificationExecutor<Article> {

    String VISIBLE = "a.status = com.khabardarpan.api.common.ContentStatus.PUBLISHED and a.publishedAt <= :now";

    @EntityGraph(attributePaths = {"category", "featuredImage"})
    @Query("select a from Article a where " + VISIBLE + " order by a.priority desc, a.publishedAt desc")
    List<Article> findLatest(@Param("now") OffsetDateTime now, Pageable pageable);

    @EntityGraph(attributePaths = {"category", "featuredImage"})
    @Query("select a from Article a where " + VISIBLE + " and a.featured = true order by a.priority desc, a.publishedAt desc")
    List<Article> findFeatured(@Param("now") OffsetDateTime now, Pageable pageable);

    @EntityGraph(attributePaths = {"category", "featuredImage"})
    @Query("select a from Article a where " + VISIBLE + " and a.breaking = true order by a.publishedAt desc")
    List<Article> findBreaking(@Param("now") OffsetDateTime now, Pageable pageable);

    @EntityGraph(attributePaths = {"category", "featuredImage"})
    @Query("select a from Article a where " + VISIBLE + " and a.publishedAt >= :since"
            + " order by a.viewCount desc, a.publishedAt desc")
    List<Article> findTrending(@Param("now") OffsetDateTime now, @Param("since") OffsetDateTime since,
                               Pageable pageable);

    @EntityGraph(attributePaths = {"category", "featuredImage"})
    @Query(value = "select a from Article a where a.category.id in :ids and " + VISIBLE + " order by a.priority desc, a.publishedAt desc",
            countQuery = "select count(a) from Article a where a.category.id in :ids and " + VISIBLE)
    Page<Article> findInCategories(@Param("ids") Collection<Long> ids, @Param("now") OffsetDateTime now,
                                   Pageable pageable);

    @EntityGraph(attributePaths = {"category", "featuredImage"})
    @Query("select a from Article a where a.category.id = :categoryId and a.id <> :excludeId and " + VISIBLE
            + " order by a.publishedAt desc")
    List<Article> findRelated(@Param("categoryId") Long categoryId, @Param("excludeId") Long excludeId,
                              @Param("now") OffsetDateTime now, Pageable pageable);

    @EntityGraph(attributePaths = {"category", "author", "featuredImage", "tags"})
    @Query("select a from Article a where a.slug = :slug and " + VISIBLE)
    Optional<Article> findVisibleBySlug(@Param("slug") String slug, @Param("now") OffsetDateTime now);

    /** Full-text match on title + summary, plus partial-word match on the title for Hindi. */
    @Query(value = """
            select a.* from articles a
            where a.status = 'PUBLISHED' and a.published_at <= now()
              and (a.search_vector @@ plainto_tsquery('simple', :q) or a.title ilike concat('%', :like, '%'))
            order by a.published_at desc
            """,
            countQuery = """
            select count(*) from articles a
            where a.status = 'PUBLISHED' and a.published_at <= now()
              and (a.search_vector @@ plainto_tsquery('simple', :q) or a.title ilike concat('%', :like, '%'))
            """,
            nativeQuery = true)
    Page<Article> search(@Param("q") String q, @Param("like") String like, Pageable pageable);

    @Modifying
    @Query("update Article a set a.viewCount = a.viewCount + 1 where a.slug = :slug and " + VISIBLE)
    int incrementViews(@Param("slug") String slug, @Param("now") OffsetDateTime now);

    // ---------- admin panel ----------

    boolean existsBySlug(String slug);

    boolean existsBySlugAndIdNot(String slug, Long id);

    long countByCategory_Id(Long categoryId);

    long countByAuthor_Id(Long authorId);

    long countByStatus(ContentStatus status);

    long countByStatusAndPublishedAtLessThanEqual(ContentStatus status, OffsetDateTime time);

    long countByStatusAndPublishedAtGreaterThan(ContentStatus status, OffsetDateTime time);

    long countByStatusAndPublishedAtBetween(ContentStatus status, OffsetDateTime from, OffsetDateTime to);

    @Query("select coalesce(sum(a.viewCount), 0) from Article a")
    long sumViews();

    List<Article> findTop5ByStatusOrderByViewCountDesc(ContentStatus status);

    List<Article> findTop5ByOrderByUpdatedAtDesc();
}
