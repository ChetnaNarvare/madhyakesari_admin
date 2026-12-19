package com.khabardarpan.api.category;

import java.util.List;

public record CategoryDto(Long id, String slug, String nameHi, String nameEn, List<CategoryDto> children) {}
