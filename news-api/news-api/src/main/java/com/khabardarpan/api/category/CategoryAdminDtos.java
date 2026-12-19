package com.khabardarpan.api.category;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;

public final class CategoryAdminDtos {

    private CategoryAdminDtos() {}

    /** slug: English letters, numbers and hyphens, e.g. "madhya-pradesh". parentId set = a city under a state. */
    public record CategoryRequest(
            @NotBlank(message = "Slug is required")
            @Pattern(regexp = "^[a-z0-9]+(?:-[a-z0-9]+)*$",
                    message = "Slug can only have small English letters, numbers and -, like madhya-pradesh")
            @Size(max = 120) String slug,
            @NotBlank(message = "Hindi name is required") @Size(max = 120) String nameHi,
            @Size(max = 120) String nameEn,
            Long parentId,
            Integer sortOrder,
            boolean showInNav,
            boolean active) {}

    public record CategoryRow(Long id, String slug, String nameHi, String nameEn, Long parentId, String parentName,
                              int sortOrder, boolean showInNav, boolean active, long articleCount) {}
}
