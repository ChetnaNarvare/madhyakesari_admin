package com.khabardarpan.api.category;

import java.util.List;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;

public interface CategoryRepository extends JpaRepository<Category, Long> {

    List<Category> findByActiveTrueOrderBySortOrderAscIdAsc();

    Optional<Category> findBySlugAndActiveTrue(String slug);

    List<Category> findByParent_IdAndActiveTrue(Long parentId);

    // ---------- admin panel ----------

    boolean existsBySlug(String slug);

    boolean existsBySlugAndIdNot(String slug, Long id);

    long countByParent_Id(Long parentId);

    List<Category> findAllByOrderBySortOrderAscIdAsc();
}
