package com.khabardarpan.api.category;

import com.khabardarpan.api.article.ArticleRepository;
import com.khabardarpan.api.audit.AuditService;
import com.khabardarpan.api.auth.CurrentUser;
import com.khabardarpan.api.category.CategoryAdminDtos.CategoryRequest;
import com.khabardarpan.api.category.CategoryAdminDtos.CategoryRow;
import com.khabardarpan.api.common.BadRequestException;
import com.khabardarpan.api.common.CacheService;
import com.khabardarpan.api.common.ConflictException;
import com.khabardarpan.api.common.NotFoundException;
import java.util.List;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@Transactional
public class AdminCategoryService {

    private final CategoryRepository categories;
    private final ArticleRepository articles;
    private final CacheService cache;
    private final AuditService audit;

    public AdminCategoryService(CategoryRepository categories, ArticleRepository articles, CacheService cache,
                                AuditService audit) {
        this.categories = categories;
        this.articles = articles;
        this.cache = cache;
        this.audit = audit;
    }

    /** All categories, including hidden and inactive ones, in menu order. */
    @Transactional(readOnly = true)
    public List<CategoryRow> list() {
        return categories.findAllByOrderBySortOrderAscIdAsc().stream().map(this::row).toList();
    }

    public CategoryRow create(CategoryRequest req, CurrentUser me) {
        if (categories.existsBySlug(req.slug())) throw new ConflictException("This slug already exists: " + req.slug());
        Category c = new Category(req.slug(), req.nameHi().trim());
        apply(c, req);
        c = categories.save(c);
        audit.log(me.id(), "CREATE", "category", c.getId());
        cache.clearPublicCaches();
        return row(c);
    }

    public CategoryRow update(Long id, CategoryRequest req, CurrentUser me) {
        Category c = find(id);
        if (categories.existsBySlugAndIdNot(req.slug(), id)) {
            throw new ConflictException("This slug already exists: " + req.slug());
        }
        apply(c, req);
        audit.log(me.id(), "UPDATE", "category", id);
        cache.clearPublicCaches();
        return row(c);
    }

    /** Only empty categories can be deleted; otherwise hide them (active = false). */
    public void delete(Long id, CurrentUser me) {
        Category c = find(id);
        long count = articles.countByCategory_Id(id);
        if (count > 0) {
            throw new ConflictException("This category has " + count + " stories. Make it Inactive instead of deleting it.");
        }
        if (categories.countByParent_Id(id) > 0) {
            throw new ConflictException("This category has sub-categories. Delete them first.");
        }
        categories.delete(c);
        audit.log(me.id(), "DELETE", "category", id);
        cache.clearPublicCaches();
    }

    private void apply(Category c, CategoryRequest req) {
        c.setSlug(req.slug());
        c.setNameHi(req.nameHi().trim());
        c.setNameEn(req.nameEn() == null || req.nameEn().isBlank() ? null : req.nameEn().trim());
        if (req.parentId() != null) {
            if (req.parentId().equals(c.getId())) throw new BadRequestException("A category cannot be its own sub-category.");
            Category parent = find(req.parentId());
            if (parent.getParent() != null) throw new BadRequestException("A sub-category cannot have its own sub-category.");
            c.setParent(parent);
        } else {
            c.setParent(null);
        }
        c.setSortOrder(req.sortOrder() == null ? 0 : req.sortOrder());
        c.setShowInNav(req.showInNav());
        c.setActive(req.active());
    }

    private CategoryRow row(Category c) {
        Category p = c.getParent();
        return new CategoryRow(c.getId(), c.getSlug(), c.getNameHi(), c.getNameEn(),
                p == null ? null : p.getId(), p == null ? null : p.getNameHi(),
                c.getSortOrder(), c.isShowInNav(), c.isActive(),
                c.getId() == null ? 0 : articles.countByCategory_Id(c.getId()));
    }

    private Category find(Long id) {
        return categories.findById(id).orElseThrow(() -> new NotFoundException("Category not found: " + id));
    }
}
