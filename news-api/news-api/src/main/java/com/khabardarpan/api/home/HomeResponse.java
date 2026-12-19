package com.khabardarpan.api.home;

import com.khabardarpan.api.article.ArticleSummaryDto;
import com.khabardarpan.api.category.CategoryRef;
import com.khabardarpan.api.shorts.ShortDto;
import com.khabardarpan.api.video.VideoDto;
import java.util.List;

/** The whole home page in one response, so the site needs one request instead of fifteen. */
public record HomeResponse(ArticleSummaryDto lead, List<ArticleSummaryDto> latest, List<ArticleSummaryDto> breaking,
                           List<ArticleSummaryDto> trending, List<ShortDto> shorts, List<VideoDto> videos,
                           List<Section> sections) {

    public record Section(CategoryRef category, List<ArticleSummaryDto> articles) {}
}
