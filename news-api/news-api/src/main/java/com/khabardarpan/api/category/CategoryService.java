package com.khabardarpan.api.category;

import com.khabardarpan.api.common.NotFoundException;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;
import org.springframework.cache.annotation.Cacheable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@Transactional(readOnly = true)
public class CategoryService {

    private final CategoryRepository repo;

    public CategoryService(CategoryRepository repo) {
        this.repo = repo;
    }

    /** Top-level nav categories in display order, each with its sub-categories. */
    @Cacheable(cacheNames = "categories", key = "'tree'")
    public List<CategoryDto> tree() {
        List<Category> all = repo.findByActiveTrueOrderBySortOrderAscIdAsc();
        Map<Long, List<Category>> byParent = all.stream()
                .filter(c -> c.getParent() != null)
                .collect(Collectors.groupingBy(c -> c.getParent().getId(), LinkedHashMap::new, Collectors.toList()));
        return all.stream()
                .filter(c -> c.getParent() == null && c.isShowInNav())
                .map(c -> toDto(c, byParent))
                .toList();
    }

    public Category requireBySlug(String slug) {
        return repo.findBySlugAndActiveTrue(slug)
                .orElseThrow(() -> new NotFoundException("Category not found: " + slug));
    }

    /** A state page also shows its cities' stories: मध्य प्रदेश includes भोपाल, इंदौर... */
    public List<Long> idsIncludingChildren(Category c) {
        List<Long> ids = new ArrayList<>();
        ids.add(c.getId());
        repo.findByParent_IdAndActiveTrue(c.getId()).forEach(child -> ids.add(child.getId()));
        return ids;
    }

    private CategoryDto toDto(Category c, Map<Long, List<Category>> byParent) {
        List<CategoryDto> children = byParent.getOrDefault(c.getId(), List.of()).stream()
                .map(child -> toDto(child, byParent))
                .toList();
        return new CategoryDto(c.getId(), c.getSlug(), c.getNameHi(), c.getNameEn(), children);
    }
}
